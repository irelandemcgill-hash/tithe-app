#!/usr/bin/env python3
"""Mechanical copy-register extractor for the Tithe redesign code.

Read-only over the repo. Emits JSON rows (one per string literal that survives the
exclusion filters) with file:line, constant path, enclosing context, doc-comment
citation, prototype hit, shipped counterpart, law check.
"""
import json, os, re, sys, glob, html, random, csv

REPO = os.path.expanduser("~/Tithe")
DROP = os.path.join(REPO, "scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app")
SRC_DIRS = ["Tithe/Screens/Redesign", "Tithe/Components/Redesign"]
OUT = sys.argv[1] if len(sys.argv) > 1 else "copy-rows.json"

# ---------------------------------------------------------------- comment strip
def strip_comments(text):
    """Return text with comments blanked (same length, newlines kept)."""
    out = []
    i, n = 0, len(text)
    in_str = False; in_ml = False; esc = False; interp_depth = 0; block = 0
    while i < n:
        c = text[i]
        if block:
            if text.startswith("/*", i): block += 1; out.append("  "); i += 2; continue
            if text.startswith("*/", i): block -= 1; out.append("  "); i += 2; continue
            out.append("\n" if c == "\n" else " "); i += 1; continue
        if in_str:
            out.append(c)
            if esc: esc = False
            elif c == "\\":
                esc = True
                if text[i+1:i+2] == "(":
                    interp_depth += 1; out.append("("); i += 2; esc = False; continue
            elif interp_depth and c == ")": interp_depth -= 1
            elif interp_depth and c == "(": interp_depth += 1
            elif c == '"' and not interp_depth: in_str = False
            elif c == "\n" and not interp_depth: in_str = False  # unterminated; bail
            i += 1; continue
        if text.startswith("//", i):
            j = text.find("\n", i)
            if j == -1: j = n
            out.append(" " * (j - i)); i = j; continue
        if text.startswith("/*", i):
            block = 1; out.append("  "); i += 2; continue
        if c == '"':
            in_str = True
        out.append(c); i += 1
    return "".join(out)

# ---------------------------------------------------------------- literal scan
def unescape(s):
    def repl(m):
        e = m.group(1)
        if e.startswith("u{"):
            return chr(int(e[2:-1], 16))
        return {"n": "\n", "t": "\t", '"': '"', "\\": "\\", "'": "'", "0": "\0", "r": "\r"}.get(e, e)
    return re.sub(r"\\(u\{[0-9A-Fa-f]+\}|.)", repl, s)

def find_literals(code):
    """Yield (start, end, raw) for string literals in comment-stripped code."""
    i, n = 0, len(code)
    while i < n:
        if code[i] == '"':
            if code.startswith('"""', i):
                j = code.find('"""', i + 3)
                if j == -1: break
                yield i, j + 3, code[i+3:j]; i = j + 3; continue
            j = i + 1; depth = 0; esc = False; buf = []
            while j < n:
                c = code[j]
                if esc:
                    if c == "(":
                        depth += 1; buf.append("\\(")
                    else:
                        buf.append("\\" + c)
                    esc = False; j += 1; continue
                if c == "\\": esc = True; j += 1; continue
                if depth:
                    if c == "(": depth += 1
                    elif c == ")": depth -= 1
                    buf.append(c); j += 1; continue
                if c == '"': break
                if c == "\n": break
                buf.append(c); j += 1
            yield i, j + 1, "".join(buf); i = j + 1; continue
        i += 1

# ---------------------------------------------------------------- context
DECL_RE = re.compile(r"^\s*(?:(?:private|fileprivate|internal|public)\s+)?(?:static\s+)?(?:final\s+)?(enum|struct|class|extension|func|let|var)\s+([A-Za-z_][A-Za-z0-9_]*)")

def build_index(code):
    """Return list of (line_no, decl_kind, name, brace_depth_at_open) and a per-line
    brace depth map so we can compute the enclosing chain for any position."""
    lines = code.split("\n")
    depth = 0; stack = []; per_line_chain = []
    for ln, line in enumerate(lines, 1):
        m = DECL_RE.match(line)
        opens = line.count("{"); closes = line.count("}")
        # chain BEFORE this line's braces apply (for the statement itself)
        per_line_chain.append([s[1] for s in stack])
        if re.match(r"^\s*#Preview", line) and opens > closes:
            stack.append((depth, "#Preview", "preview")); depth += opens - closes; continue
        if m and m.group(1) in ("enum", "struct", "class", "extension", "func") and opens > closes:
            stack.append((depth, m.group(2), m.group(1)))
            depth += opens - closes
            continue
        depth += opens - closes
        while stack and depth <= stack[-1][0]:
            stack.pop()
    return lines, per_line_chain

STMT_NAME_RE = re.compile(r"(?:static\s+)?(?:let|var|func)\s+([A-Za-z_][A-Za-z0-9_]*)")

def statement_start(lines, ln):
    """Walk up from ln (1-based) to the start of the statement (a line that begins a
    `static let/func`, `case`, `.init(`, or the previous blank/brace line)."""
    k = ln
    while k > 1:
        prev = lines[k-2]
        cur = lines[k-1]
        if re.match(r"^\s*(static\s+)?(let|var|func|case)\b", cur): break
        if prev.strip() == "" or prev.rstrip().endswith("{") or prev.rstrip().endswith("}") or re.match(r"^\s*(static\s+)?(let|var|func|case)\b.*[=:{]\s*$", prev) is None and not prev.rstrip().endswith(",") and not prev.rstrip().endswith("(") and not prev.rstrip().endswith("[") and not prev.rstrip().endswith("=") and not prev.rstrip().endswith("?") and not prev.rstrip().endswith(":"):
            break
        k -= 1
    return k

def doc_comment_above(orig_lines, k):
    """Collect /// lines immediately above line k (1-based) in the ORIGINAL text."""
    docs = []
    j = k - 1
    while j >= 1 and orig_lines[j-1].strip().startswith("///"):
        docs.append(orig_lines[j-1].strip()[3:].strip()); j -= 1
    docs.reverse()
    return " ".join(docs)

CITE_RE = re.compile(r"`([^`]*?(?:\.dc\.html|\.md)?:\d+(?:-\d+)?)`|(\d\d-[a-z\-]+\.md)\s*§?([A-Za-z0-9_]*)|§([A-Za-z0-9_]+)")

def citations(doc):
    return sorted(set(m.group(0).strip("`") for m in CITE_RE.finditer(doc)))

# ---------------------------------------------------------------- exclusions
EXCLUDE_CTX = [
    r"Image\(", r"systemName:", r"named:", r"Font\.custom\(", r"\.custom\(", r"Face\.", r"UIFont\(",
    r"photoAsset", r"assetName", r"asset:", r"Bundle", r"URL\(", r"url:", r"accessibilityIdentifier",
    r"print\(", r"assert", r"precondition", r"fatalError", r"Logger", r"os_log", r"Notification\.Name",
    r"UserDefaults", r"forKey:", r"identifier:", r"\.json", r"\.png", r"NSLocalizedString",
    r"#if", r"DateFormatter", r"dateFormat", r"formatted\(", r"\.format\(", r"Locale\(", r"TimeZone\(",
    r"Color\(hex", r"hex:", r"TitheColors\.", r"AnyTransition", r"\.tag\(", r"kind:\s*\"", r"TitheLog", r"\.error\(", r"\.info\(", r"\.debug\(", r"\.warning\(", r"\.notice\(",
    r"rawValue", r"CodingKeys", r"case\s+[a-z][A-Za-z0-9_]*\s*=\s*\"", r"\.gif", r"scratchpad", r"DerivedData",
    r"ProcessInfo", r"environment\[", r"CommandLine", r"launchArguments", r"XCT",
]
EXCLUDE_CTX_RE = re.compile("|".join(EXCLUDE_CTX))

def is_excluded_value(v):
    s = v.strip()
    if s == "": return "empty"
    if re.fullmatch(r"[\s\W_]*", s): return "symbol-only"
    if re.fullmatch(r"#[0-9A-Fa-f]{3,8}", s): return "hex"
    if re.fullmatch(r"[0-9.,:%$+\- ]+", s) and not re.search(r"\d\s*(days?|hours?|min|steps?|habits?)", s): return "numeric"
    if re.fullmatch(r"[a-z][A-Za-z0-9_]*", s): return "identifier"
    if re.fullmatch(r"[A-Za-z0-9_\-]+\.(png|jpg|json|css|html)", s): return "file"
    if re.fullmatch(r"[A-Za-z0-9]+-default", s): return "asset"
    if re.fullmatch(r"[a-z0-9]+(\.[a-z0-9]+)+", s): return "sfsymbol"
    if re.fullmatch(r"[A-Z][A-Za-z]+(Ground|Fork|Beat\d)[A-Za-z0-9-]*", s): return "asset"
    if re.fullmatch(r"(EEEE|MMMM|MMM|d|dd|HH|H|h|mm|a|yyyy|E|,| |:)+", s) and " " not in s.strip(): return "dateformat"
    if re.fullmatch(r"(EEEE|MMMM|MMM|d|dd|HH|H|h|mm|a|yyyy|E|j|J|,|\s|:|'[^']*')+", s) and any(t in s for t in ("MMM", "EEE", "yyyy", "HH", "mm", "jm", "d")) and not re.search(r"[a-z]{4,}", s.replace("MMMM", "").replace("EEEE", "")): return "dateformat"
    if re.fullmatch(r"%[@d]", s): return "placeholder-only"
    if re.fullmatch(r"[A-Z][A-Za-z]+(\.[A-Za-z]+)+", s): return "typename"
    return None

# ---------------------------------------------------------------- law
BANNED = {
    "failure": r"\bfail(?:ure|ed|ing|s)?\b",
    "winning/losing": r"\b(?:win|wins|winning|won|lose|loses|losing|lost|loss)\b",
    "punishment": r"\bpunish(?:ment|ed|es|ing)?\b",
    "fines": r"\bfine[sd]\b",
    "streaks": r"\bstreaks?\b",
    "discipline": r"\bdisciplin(?:e|ed|es|ing)\b",
    "guilt": r"\bguilt(?:y)?\b",
    "owed": r"\bowed?\b",
    "window (retired)": r"\bwindows?\b",
    "user (use Member)": r"\busers?\b",
    "held (use Reclaimed)": r"\bheld\b",
    "Giving (path name)": r"\bGiving\b",
    "your body": r"\byour body\b",
    "greater purpose": r"\bgreater purpose\b",
}
def law_check(v):
    hits = []
    t = v.replace("\n", " ")
    for name, rx in BANNED.items():
        if re.search(rx, t, re.I): hits.append(name)
    if "\u2014" in t: hits.append("em dash")
    if "!" in t: hits.append("exclamation")
    if "\u00b7" in t: hits.append("middle dot")
    if re.search(r"[\U0001F300-\U0001FAFF\u2600-\u27BF]", t): hits.append("emoji")
    return hits

# ---------------------------------------------------------------- lookups
def load_prototypes():
    files = sorted(f for f in glob.glob(os.path.join(DROP, "*.dc.html")) if not f.endswith(".bak"))
    protos = []
    for f in files:
        with open(f, encoding="utf-8") as fh:
            protos.append((os.path.basename(f), fh.read().split("\n")))
    return protos

def variants(v):
    t = re.sub(r"\s+", " ", v.replace("\n", " ")).strip()
    out = [t, html.escape(t, quote=False), t.replace("'", "&#39;"), t.replace("&", "&amp;").replace("'", "&#39;")]
    out.append(t.replace("\u2019", "'")); out.append(t.replace("'", "\u2019"))
    out.append(html.escape(t.replace("\u2019", "'"), quote=False))
    js = "".join(c if ord(c) < 128 else "\\u%04x" % ord(c) for c in t)
    out.append(js); out.append(js.replace("'", "\\'")); out.append(t.replace("'", "\\'"))
    out.append(t.replace("\u2014", "&mdash;")); out.append(t.replace("\u2019", "&rsquo;"))
    return list(dict.fromkeys(out))

def find_in_prototypes(protos, v, preferred=()):
    vs = variants(v)
    rxs = [re.compile(r"(?<![A-Za-z0-9])" + re.escape(var) + r"(?![A-Za-z0-9])") for var in vs if var]
    # pass 1: the string as a whole quoted token or a whole element text (>v<) — the node's own literal
    qrx = [re.compile(r"(?:['\"`]" + re.escape(var) + r"['\"`]|>" + re.escape(var) + r"<|\?\? '" + re.escape(var) + r"')") for var in vs if var]
    order = [p for p in protos if p[0] in preferred] + [p for p in protos if p[0] not in preferred and not p[0].startswith("Flow - ")] + [p for p in protos if p[0].startswith("Flow - ")]
    for name, lines in order:
        for ln, line in enumerate(lines, 1):
            for k, rx in enumerate(qrx):
                if rx.search(line):
                    return f"{name}:{ln}", ("exact" if k == 0 else ("html-escaped" if k in (1, 2, 3, 6) else "apostrophe-variant"))
    for name, lines in order:
        for ln, line in enumerate(lines, 1):
            for k, rx in enumerate(rxs):
                if rx.search(line):
                    return f"{name}:{ln}", ("exact" if k == 0 else ("html-escaped" if k in (1, 2, 3, 6) else "apostrophe-variant"))
    return None, None

def pattern_in_prototypes(protos, raw, val):
    """Format strings (%@ %d) and interpolations (\\(...)) -> regex with .+? and search."""
    t = re.sub(r"\s+", " ", val.replace("\n", " ")).strip()
    t = re.sub(r"\\\((?:[^()]|\([^()]*\))*\)", "\x00", t)   # interpolation -> marker
    t = re.sub(r"%(?:\d+\$)?[@dsf]", "\x00", t)
    parts = [re.escape(p) for p in t.split("\x00")]
    lit = sum(len(p) for p in t.split("\x00"))
    if lit < 8: return None, None
    rx = re.compile(".{0,40}?".join(parts))
    for name, lines in protos:
        for ln, line in enumerate(lines, 1):
            if rx.search(line) or rx.search(html.unescape(line)):
                return f"{name}:{ln}", "pattern"
    return None, None

def partial_in_prototypes(protos, val):
    words = re.sub(r"\s+", " ", val.replace("\n", " ")).strip().split(" ")
    if len(words) < 4: return None, None
    best = None
    for w in range(min(6, len(words)), 3, -1):
        for i in range(0, len(words) - w + 1):
            frag = " ".join(words[i:i+w])
            if len(frag) < 16: continue
            for name, lines in protos:
                for ln, line in enumerate(lines, 1):
                    if frag in line or frag in html.unescape(line):
                        return f"{name}:{ln}", f"partial: {frag!r}"
    return None, None

def shipped_files():
    out = []
    for root, dirs, files in os.walk(os.path.join(REPO, "Tithe")):
        rel = os.path.relpath(root, REPO)
        if rel.startswith("Tithe/Screens/Redesign") or rel.startswith("Tithe/Components/Redesign") or rel.startswith("Tithe/Debug"):
            continue
        for f in files:
            if f.endswith(".swift"):
                p = os.path.join(root, f)
                with open(p, encoding="utf-8", errors="replace") as fh:
                    out.append((os.path.relpath(p, REPO), fh.read().split("\n")))
    return out

def find_shipped(ship, v):
    t = v.replace("\n", " ").strip()
    if len(t) < 4: return None
    cands = [t, t.replace("\u2019", "'"), t.replace("'", "\u2019")]
    # also the raw swift escaped form for embedded breaks
    for path, lines in ship:
        for ln, line in enumerate(lines, 1):
            if line.lstrip().startswith("//"): continue
            for c in cands:
                if c in line and '"' in line:
                    return f"{path}:{ln}"
    return None

# ---------------------------------------------------------------- main
def main():
    protos = load_prototypes()
    ship = shipped_files()
    rows = []
    for d in SRC_DIRS:
        for path in sorted(glob.glob(os.path.join(REPO, d, "**/*.swift"), recursive=True)):
            rel = os.path.relpath(path, REPO)
            with open(path, encoding="utf-8") as fh:
                orig = fh.read()
            code = strip_comments(orig)
            preferred = tuple(dict.fromkeys(re.findall(r"((?:Tithe [A-Za-z ]+|SetTermsA(?:Dark)?|Flow - [A-Za-z ]+)\.dc\.html)", orig)))
            lines, chain = build_index(code)
            orig_lines = orig.split("\n")
            for start, end, raw in find_literals(code):
                ln = code.count("\n", 0, start) + 1
                line_text = lines[ln-1]
                val = unescape(raw)
                if "\\(" in raw:
                    kind_interp = True
                else:
                    kind_interp = False
                excl = is_excluded_value(val)
                ctx_excl = bool(EXCLUDE_CTX_RE.search(line_text))
                enclosing = chain[ln-1]
                k = statement_start(lines, ln)
                stmt = " ".join(l.strip() for l in lines[k-1:ln])
                m = STMT_NAME_RE.search(lines[k-1])
                const = m.group(1) if m else None
                doc = doc_comment_above(orig_lines, k)
                in_copy = "Copy" in enclosing
                in_fixture = any("Fixture" in e for e in enclosing)
                in_preview = any("Preview" in e for e in enclosing) or "#Preview" in stmt
                a11y = bool(re.search(r"accessibility(Label|Hint|Value)\(", line_text))
                inline = bool(re.search(r"\b(Text|Button|Label|TextField|SecureField)\(\s*\"", line_text))
                if in_copy or in_fixture:
                    klass = "copy" if in_copy else "fixture"
                elif a11y:
                    klass = "a11y"
                elif inline:
                    klass = "inline"
                elif kind_interp or re.search(r"->\s*String", stmt) or (const and re.search(r"func\s", lines[k-1])):
                    klass = "derived"
                else:
                    klass = "other"
                if in_preview: klass = "preview"
                if excl or ctx_excl:
                    if not (in_copy or in_fixture):
                        continue
                    # inside Copy/Fixture keep but record the exclusion reason
                if klass == "other" and not in_copy and not in_fixture:
                    # keep 'other' only if it looks like prose (has a space and a letter)
                    if not (re.search(r"[A-Za-z]", val) and (" " in val or len(val) > 12 or (val[:1].isupper() and len(val) >= 4))):
                        continue
                proto, how = find_in_prototypes(protos, val, preferred) if not kind_interp else (None, None)
                if not proto and (kind_interp or "%" in val):
                    proto, how = pattern_in_prototypes(protos, raw, val)
                if not proto and not kind_interp and not excl:
                    proto, how = partial_in_prototypes(protos, val)
                shipped = find_shipped(ship, val) if not kind_interp else None
                rows.append({
                    "file": rel, "line": ln, "value": val, "raw": raw,
                    "constant": ".".join(enclosing + ([const] if const else [])),
                    "class": klass, "enclosing": ".".join(enclosing), "stmt": stmt[:200],
                    "doc": doc[:400], "cites": citations(doc), "proto": proto, "proto_how": how,
                    "shipped": shipped, "law": law_check(val), "interp": kind_interp,
                    "excluded_reason": excl or ("ctx" if ctx_excl else None),
                })
    with open(OUT, "w") as fh:
        json.dump(rows, fh, indent=1, ensure_ascii=False)
    print(len(rows), "rows")

if __name__ == "__main__":
    main()
