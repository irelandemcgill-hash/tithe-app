"use strict";

/**
 * firebase-functions/v2/https mock.
 *
 * onCall returns a function object with `.run(request)` — mirroring the real
 * v2 CallableFunction contract — so tests invoke the exported callable
 * in-process with `{ data, auth, rawRequest }` and the UNMODIFIED handler in
 * index.js executes.
 *
 * HttpsError is a real Error subclass defined HERE so that `instanceof
 * HttpsError` checks inside index.js (e.g. the velocity-limit re-throw) and
 * assertions in tests resolve against the same class identity.
 */
class HttpsError extends Error {
  constructor(code, message, details) {
    super(message);
    this.name = "HttpsError";
    this.code = code;
    this.details = details;
  }
}

function split(optsOrHandler, maybeHandler) {
  return typeof optsOrHandler === "function"
    ? { opts: {}, handler: optsOrHandler }
    : { opts: optsOrHandler || {}, handler: maybeHandler };
}

function onCall(optsOrHandler, maybeHandler) {
  const { opts, handler } = split(optsOrHandler, maybeHandler);
  const fn = (request) => handler(request);
  fn.run = (request) => handler(request); // matches CallableFunction.run in v2
  fn.__opts = opts;
  fn.__handler = handler;
  return fn;
}

function onRequest(optsOrHandler, maybeHandler) {
  const { opts, handler } = split(optsOrHandler, maybeHandler);
  const fn = (req, res) => handler(req, res);
  fn.__opts = opts;
  fn.__handler = handler;
  return fn;
}

module.exports = { onCall, onRequest, HttpsError };
