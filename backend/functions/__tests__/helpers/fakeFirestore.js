"use strict";

/**
 * Minimal in-memory Firestore fake — exactly the surface index.js touches on
 * the paths under test (initiateDwollaTransfer + module load):
 *
 *   db.doc(path).get() / .set() / .create() / .update() / .delete()
 *   db.collection(path).doc(id?) / .where(f, op, v).limit(n).get()
 *   db.collection(path).where(...).count().get()
 *   db.runTransaction(async (tx) => { tx.get(docRef); tx.set(ref, data); })
 *   db.batch() → .set/.update/.create/.delete, applied on .commit()
 *
 * Documents live in a Map keyed by full doc path ("users/u1/transfers/t1").
 * Queries scan direct children of the collection path. Transaction writes are
 * buffered and applied only if the callback resolves (so a thrown HttpsError
 * inside runTransaction leaves the store untouched, like real Firestore).
 * Batch writes are likewise buffered until commit().
 *
 * FieldValue.delete() removes the key on merge writes and is simply absent
 * from non-merge writes — matching real Firestore (added for the rollupStats
 * retired-field tests).
 *
 * Known simplifications (fine for the tested branches):
 *  - set(..., { merge: true }) merges shallowly (real Firestore deep-merges)
 *  - no orderBy support (index.js's money path deliberately avoids orderBy)
 */

class FakeTimestamp {
  constructor(ms) {
    this._ms = ms;
  }
  toMillis() {
    return this._ms;
  }
  toDate() {
    return new Date(this._ms);
  }
  valueOf() {
    return this._ms;
  }
  isEqual(other) {
    return Boolean(other && typeof other.toMillis === "function" && other.toMillis() === this._ms);
  }
  static fromMillis(ms) {
    return new FakeTimestamp(ms);
  }
  static fromDate(date) {
    return new FakeTimestamp(date.getTime());
  }
  static now() {
    return new FakeTimestamp(Date.now());
  }
}

const FieldValue = {
  serverTimestamp: () => ({ __sentinel: "serverTimestamp" }),
  increment: (operand) => ({ __sentinel: "increment", operand }),
  delete: () => ({ __sentinel: "delete" }),
  arrayUnion: (...elements) => ({ __sentinel: "arrayUnion", elements }),
  arrayRemove: (...elements) => ({ __sentinel: "arrayRemove", elements }),
};

function isSentinel(value, kind) {
  return Boolean(value) && typeof value === "object" && value.__sentinel === kind;
}

function deepClone(value) {
  if (value === null || typeof value !== "object") return value;
  if (value instanceof FakeTimestamp) return value; // immutable — safe to share
  if (Array.isArray(value)) return value.map(deepClone);
  const out = {};
  for (const [key, child] of Object.entries(value)) out[key] = deepClone(child);
  return out;
}

function getFieldPath(data, fieldPath) {
  let cursor = data;
  for (const part of String(fieldPath).split(".")) {
    if (cursor === null || cursor === undefined || typeof cursor !== "object") return undefined;
    cursor = cursor[part];
  }
  return cursor;
}

// Firestore range/equality comparisons on Timestamps compare instants.
function comparable(value) {
  if (value && typeof value.toMillis === "function") return value.toMillis();
  return value;
}

function matchesFilter(data, { field, op, value }) {
  const raw = getFieldPath(data, field);
  const a = comparable(raw);
  const b = comparable(value);
  switch (op) {
    case "==":
      return a === b;
    case "!=":
      return raw !== undefined && a !== b;
    case ">":
      return raw !== undefined && a > b;
    case ">=":
      return raw !== undefined && a >= b;
    case "<":
      return raw !== undefined && a < b;
    case "<=":
      return raw !== undefined && a <= b;
    case "in":
      return Array.isArray(value) && value.map(comparable).includes(a);
    default:
      throw new Error(`FakeFirestore: unsupported query operator "${op}"`);
  }
}

// Resolves write sentinels (serverTimestamp / increment / delete) against the
// existing doc, cloning everything else.
function resolveWriteData(data, existing) {
  const out = {};
  for (const [key, value] of Object.entries(data || {})) {
    if (isSentinel(value, "serverTimestamp")) {
      out[key] = FakeTimestamp.now();
    } else if (isSentinel(value, "increment")) {
      const base = existing && typeof existing[key] === "number" ? existing[key] : 0;
      out[key] = base + value.operand;
    } else if (isSentinel(value, "delete")) {
      // ignored (shallow fake) — key simply not written
    } else {
      out[key] = deepClone(value);
    }
  }
  return out;
}

function normalizePath(path) {
  const trimmed = String(path).replace(/^\/+|\/+$/g, "");
  if (!trimmed) throw new Error("FakeFirestore: empty path");
  return trimmed;
}

function grpcError(code, message) {
  const err = new Error(message);
  err.code = code;
  return err;
}

class FakeDocRef {
  constructor(store, path) {
    this._store = store;
    this.path = path;
  }
  get id() {
    return this.path.split("/").pop();
  }
  get parent() {
    const segments = this.path.split("/");
    return new FakeCollectionRef(this._store, segments.slice(0, -1).join("/"));
  }
  collection(name) {
    return new FakeCollectionRef(this._store, `${this.path}/${normalizePath(name)}`);
  }
  _snapshot() {
    return makeDocSnapshot(this, this._store.docs.get(this.path));
  }
  async get() {
    this._store._maybeThrowGetError(this.path);
    return this._snapshot();
  }
  async set(data, options) {
    this._store._maybeThrowWriteError(this.path);
    this._store._applySet(this.path, data, options);
    return { writeTime: FakeTimestamp.now() };
  }
  async create(data) {
    this._store._maybeThrowWriteError(this.path);
    if (this._store.docs.has(this.path)) {
      throw grpcError(6, `6 ALREADY_EXISTS: Document already exists: ${this.path}`);
    }
    this._store._applySet(this.path, data, undefined);
    return { writeTime: FakeTimestamp.now() };
  }
  async update(data) {
    this._store._maybeThrowWriteError(this.path);
    if (!this._store.docs.has(this.path)) {
      throw grpcError(5, `5 NOT_FOUND: No document to update: ${this.path}`);
    }
    this._store._applySet(this.path, data, { merge: true });
    return { writeTime: FakeTimestamp.now() };
  }
  async delete() {
    this._store._maybeThrowWriteError(this.path);
    this._store.docs.delete(this.path);
    return { writeTime: FakeTimestamp.now() };
  }
}

function makeDocSnapshot(ref, storedData) {
  const exists = storedData !== undefined;
  const frozenCopy = exists ? deepClone(storedData) : undefined;
  return {
    id: ref.id,
    ref,
    exists,
    data: () => (exists ? deepClone(frozenCopy) : undefined),
    get: (fieldPath) => (exists ? getFieldPath(frozenCopy, fieldPath) : undefined),
  };
}

class FakeQuery {
  constructor(store, collectionPath, filters, limitCount) {
    this._store = store;
    this._collectionPath = collectionPath;
    this._filters = filters || [];
    this._limit = limitCount === undefined ? Infinity : limitCount;
  }
  where(field, op, value) {
    return new FakeQuery(
      this._store,
      this._collectionPath,
      [...this._filters, { field, op, value }],
      this._limit
    );
  }
  limit(n) {
    return new FakeQuery(this._store, this._collectionPath, this._filters, n);
  }
  _matchingEntries() {
    const prefix = `${this._collectionPath}/`;
    const wantSegments = this._collectionPath.split("/").length + 1;
    const matches = [];
    for (const [path, data] of this._store.docs) {
      if (!path.startsWith(prefix)) continue;
      if (path.split("/").length !== wantSegments) continue; // direct children only
      if (this._filters.every((f) => matchesFilter(data, f))) matches.push([path, data]);
    }
    matches.sort(([a], [b]) => (a < b ? -1 : a > b ? 1 : 0)); // deterministic
    return matches.slice(0, this._limit);
  }
  async get() {
    this._store._maybeThrowGetError(this._collectionPath);
    const docs = this._matchingEntries().map(([path, data]) =>
      makeDocSnapshot(new FakeDocRef(this._store, path), data)
    );
    return {
      empty: docs.length === 0,
      size: docs.length,
      docs,
      forEach: (cb) => docs.forEach(cb),
    };
  }
  count() {
    return {
      get: async () => {
        this._store._maybeThrowGetError(this._collectionPath);
        const count = this._matchingEntries().length;
        return { data: () => ({ count }) };
      },
    };
  }
}

class FakeCollectionRef extends FakeQuery {
  constructor(store, path) {
    super(store, path, [], undefined);
    this.path = path;
  }
  get id() {
    return this.path.split("/").pop();
  }
  /** The parent DOCUMENT ref, or null for a root collection — mirrors the
   *  real SDK so `itemDoc.ref.parent.parent` (the webhook's user lookup)
   *  works against the fake. */
  get parent() {
    const segments = this.path.split("/");
    if (segments.length < 2) return null;
    return new FakeDocRef(this._store, segments.slice(0, -1).join("/"));
  }
  doc(id) {
    const docId = id === undefined ? `auto-id-${this._store._nextAutoId()}` : normalizePath(id);
    return new FakeDocRef(this._store, `${this.path}/${docId}`);
  }
  async add(data) {
    const ref = this.doc();
    await ref.set(data);
    return ref;
  }
}

class FakeCollectionGroupQuery extends FakeQuery {
  /** Matches documents in ANY collection named `groupId`, at any depth —
   *  the real collectionGroup semantics the plaidWebhook lookup relies on. */
  _matchingEntries() {
    const matches = [];
    for (const [path, data] of this._store.docs) {
      const segments = path.split("/");
      if (segments.length < 2) continue;
      if (segments[segments.length - 2] !== this._collectionPath) continue;
      if (this._filters.every((f) => matchesFilter(data, f))) matches.push([path, data]);
    }
    matches.sort(([a], [b]) => (a < b ? -1 : a > b ? 1 : 0));
    return matches.slice(0, this._limit);
  }
  where(field, op, value) {
    const q = new FakeCollectionGroupQuery(this._store, this._collectionPath,
      [...this._filters, { field, op, value }], this._limit);
    return q;
  }
  limit(n) {
    return Object.assign(
      new FakeCollectionGroupQuery(this._store, this._collectionPath, this._filters, n));
  }
}

class FakeFirestore {
  constructor() {
    this.docs = new Map();
    this._getErrors = new Map();
    this._writeErrors = new Map();
    this._autoIdCounter = 0;
  }
  collectionGroup(groupId) {
    return new FakeCollectionGroupQuery(this, normalizePath(groupId), [], undefined);
  }
  doc(path) {
    const normalized = normalizePath(path);
    if (normalized.split("/").length % 2 !== 0) {
      throw new Error(`FakeFirestore: doc path must have an even number of segments: ${path}`);
    }
    return new FakeDocRef(this, normalized);
  }
  collection(path) {
    const normalized = normalizePath(path);
    if (normalized.split("/").length % 2 !== 1) {
      throw new Error(`FakeFirestore: collection path must have an odd number of segments: ${path}`);
    }
    return new FakeCollectionRef(this, normalized);
  }
  async runTransaction(updateFunction) {
    const bufferedWrites = [];
    const tx = {
      get: async (refOrQuery) => {
        if (refOrQuery instanceof FakeDocRef) {
          this._maybeThrowGetError(refOrQuery.path);
          return refOrQuery._snapshot();
        }
        return refOrQuery.get();
      },
      set: (ref, data, options) => {
        bufferedWrites.push(() => this._applySet(ref.path, data, options));
        return tx;
      },
      create: (ref, data) => {
        bufferedWrites.push(() => {
          if (this.docs.has(ref.path)) {
            throw grpcError(6, `6 ALREADY_EXISTS: Document already exists: ${ref.path}`);
          }
          this._applySet(ref.path, data, undefined);
        });
        return tx;
      },
      update: (ref, data) => {
        bufferedWrites.push(() => {
          if (!this.docs.has(ref.path)) {
            throw grpcError(5, `5 NOT_FOUND: No document to update: ${ref.path}`);
          }
          this._applySet(ref.path, data, { merge: true });
        });
        return tx;
      },
      delete: (ref) => {
        bufferedWrites.push(() => this.docs.delete(ref.path));
        return tx;
      },
    };
    const result = await updateFunction(tx);
    for (const applyWrite of bufferedWrites) applyWrite();
    return result;
  }

  batch() {
    const bufferedWrites = [];
    const batchApi = {
      set: (ref, data, options) => {
        bufferedWrites.push(() => this._applySet(ref.path, data, options));
        return batchApi;
      },
      update: (ref, data) => {
        bufferedWrites.push(() => {
          if (!this.docs.has(ref.path)) {
            throw grpcError(5, `5 NOT_FOUND: No document to update: ${ref.path}`);
          }
          this._applySet(ref.path, data, { merge: true });
        });
        return batchApi;
      },
      create: (ref, data) => {
        bufferedWrites.push(() => {
          if (this.docs.has(ref.path)) {
            throw grpcError(6, `6 ALREADY_EXISTS: Document already exists: ${ref.path}`);
          }
          this._applySet(ref.path, data, undefined);
        });
        return batchApi;
      },
      delete: (ref) => {
        bufferedWrites.push(() => this.docs.delete(ref.path));
        return batchApi;
      },
      commit: async () => {
        for (const applyWrite of bufferedWrites) applyWrite();
        return [];
      },
    };
    return batchApi;
  }

  _applySet(path, data, options) {
    const existing = this.docs.get(path);
    const resolved = resolveWriteData(data, existing);
    const merging = options && (options.merge || options.mergeFields) && existing !== undefined;
    const next = merging ? { ...deepClone(existing), ...resolved } : resolved;
    if (merging) {
      // FieldValue.delete() removes the key from the merged result (real
      // Firestore semantics). Non-merge writes simply never carry the key.
      for (const [key, value] of Object.entries(data || {})) {
        if (isSentinel(value, "delete")) delete next[key];
      }
    }
    this.docs.set(path, next);
  }
  _maybeThrowGetError(path) {
    if (this._getErrors.has(path)) {
      const err = this._getErrors.get(path);
      this._getErrors.delete(path); // fire once
      throw err;
    }
  }
  _maybeThrowWriteError(path) {
    if (this._writeErrors.has(path)) {
      const err = this._writeErrors.get(path);
      this._writeErrors.delete(path); // fire once
      throw err;
    }
  }
  _nextAutoId() {
    this._autoIdCounter += 1;
    return this._autoIdCounter;
  }

  // ── test-only helpers ──────────────────────────────────────────────
  __reset() {
    this.docs.clear();
    this._getErrors.clear();
    this._writeErrors.clear();
    this._autoIdCounter = 0;
  }
  __setDoc(path, data) {
    this.docs.set(normalizePath(path), deepClone(data));
  }
  __getDoc(path) {
    const data = this.docs.get(normalizePath(path));
    return data === undefined ? undefined : deepClone(data);
  }
  __hasDoc(path) {
    return this.docs.has(normalizePath(path));
  }
  __listDocs(collectionPathPrefix) {
    const prefix = `${normalizePath(collectionPathPrefix)}/`;
    const out = [];
    for (const [path] of this.docs) {
      if (path.startsWith(prefix)) out.push(path);
    }
    return out.sort();
  }
  /** Next .get() on this exact doc/collection path throws `error` (fires once). */
  __failNextGet(path, error) {
    this._getErrors.set(normalizePath(path), error);
  }
  /** Next .set()/.create()/.update()/.delete() on this exact doc path throws
   *  `error` (fires once) — for testing write-ordering (partial-failure)
   *  behavior. Mirrors __failNextGet. */
  __failNextWrite(path, error) {
    this._writeErrors.set(normalizePath(path), error);
  }
}

module.exports = { FakeFirestore, FakeTimestamp, FieldValue };
