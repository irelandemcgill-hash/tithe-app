#!/usr/bin/env python3
"""Turn copy-rows.json into copy-register.csv / .md plus the hand-verification sample."""
import json, csv, re, random, os, collections, sys

rows = json.load(open("copy-rows.json"))
OUTDIR = sys.argv[1] if len(sys.argv) > 1 else "."

# Manual annotations by (basename, line, value) — every entry was read by hand this session.
# status override, prototype source override, note.
OV = {}
def ov(base, line, value, status=None, proto=None, note=None, shipped=None):
    OV[(base, line, value)] = dict(status=status, proto=proto, note=note, shipped=shipped)

# --- templates the prototype composes at runtime (code holds a Swift format string) -------
ov("RedesignHomeMapping.swift", 231, "%d apps", "derived", "Tithe Commit Flow.dc.html:525", "count + ' apps' in the markup's soon line")
ov("RedesignHomeMapping.swift", 232, "You start reclaiming in %@ %@.", "derived", "Tithe Commit Flow.dc.html:522", "markup literal 'You start reclaiming in 20 minutes.'; the mapping generalises the number and noun")
ov("RedesignHomeMapping.swift", 233, "%@ %@ will be shielded until %@.", "derived", "Tithe Commit Flow.dc.html:525", "markup '14 apps will be shielded until ' + end + ':00.'")
ov("RedesignHomeMapping.swift", 234, "%@ came back to you.", "derived", "Tithe Commit Flow.dc.html:523", "markup '38 minutes came back to you.'")
ov("RedesignHomeMapping.swift", 235, "moved to Future \u2014 pending", "final", "Tithe Commit Flow.dc.html:531", "markup 'moved to ' + path + ' \u2014 pending'; the em dash is the frame's own and FD-32 ruled the homeReclaimed variant stands as drawn")
ov("RedesignHomeMapping.swift", 236, "On its way to %@.", "derived", "Tithe Commit Flow.dc.html:585", "markup 'On its way to ' + pd.dest + '.'")
ov("RedesignHomeMapping.swift", 237, "Today %@", "derived", "Tithe Commit Flow.dc.html:285", "attested-on row: 'Today ' + time in the markup")
ov("RedesignSessionLoopMapping.swift", 25, "%@. Reclaim them.", "derived", "Tithe Commit Flow.dc.html", "node draws 'Two hours. Reclaim them.'; hour words beyond two are P-1")
ov("RedesignSessionLoopMapping.swift", 26, "%@ to %@", "derived", None, "time-range join; the markup draws a literal range")
ov("RedesignSessionLoopMapping.swift", 27, "%d apps", "derived", None, "count noun, plural")
ov("RedesignSessionLoopMapping.swift", 28, "%d app", "derived", None, "count noun, singular; the node never draws one app")
ov("RedesignSessionLoopMapping.swift", 34, "Redirecting to %@", "derived", "Tithe Commit Flow.dc.html", "node 'Redirecting to Future'")
ov("RedesignSessionLoopMapping.swift", 37, "To %@, given by you.", "derived", None, "philanthropy exit line names the charity; node draws a literal charity")
ov("RedesignSessionLoopMapping.swift", 41, "%d days remaining", "derived", "Tithe Tabs.dc.html", "node '2 days remaining'")
ov("RedesignSessionLoopMapping.swift", 43, "%d day remaining", "proposed (P-3)", None, "P-3: the one-day form the node never draws (Session-loop packet)")
ov("RedesignSessionLoopMapping.swift", 45, "%@ to %@.", "derived", None, "conseqConfirm headline; node '$25 to American Red Cross.'; the Future form is P-4")
ov("RedesignSessionLoopMapping.swift", 49, "Afternoon", "proposed (P-2)", None, "P-2: session name from the clock; the markup's only literal is 'Evening'")
for ln, w in [(55, "One hour"), (55, "Three hours"), (55, "Four hours"), (55, "Five hours"), (56, "Six hours"), (56, "Seven hours"), (56, "Eight hours"), (56, "Nine hours"), (56, "Ten hours"), (57, "Eleven hours"), (57, "Twelve hours")]:
    ov("RedesignSessionLoopMapping.swift", ln, w, "proposed (P-1)", None, "P-1: spelled-out hours beyond the node's 'Two hours.' (Session-loop packet item 8)")
ov("RedesignScheduleRowMapping.swift", 99, "Sat\u2013Sun", "proposed (FD-28)", None, "FD-28 sub-item: the weekends coverage label; the frame draws only 'Mon\u2013Fri' and 'Daily'")
ov("RedesignPaywallFlow.swift", 52, "something interrupted", "divergent (shipped alert title carried; no node)", None, "shipped Screen13_Paywall.swift:126 alert title reused; FD-30 says an inline draw is a screen change", "Tithe/Screens/Screen13_Paywall.swift:126")
ov("RedesignPaywallFlow.swift", 53, "OK", "divergent (shipped alert button; no node)", None, "system alert dismiss; FD-30")
ov("ClarityScreen.swift", 639, "2 of 5 today", "proposed (P-11)", None, "P-11: the habits card count grammar, fixture literal; RedesignClarityMapping.habitsCount generalises it")
ov("HabitsScreens.swift", 1039, "60 left", "derived", "Tithe Habits.dc.html:493", "markup (60 - text.length) + ' left' with an empty field")
ov("CelebrationScreen.swift", 77, "You start reclaiming tomorrow at \\(hour).", "derived", "Tithe Prototype.dc.html:1299", "node literal 'You start reclaiming tomorrow at 7.'; the hour is live")
ov("CommitFlowSessionScreens.swift", 559, None, "derived", "Tithe Commit Flow.dc.html:584", "markup composes fmtDur(dur*60*52) + ' a year is a language begun\u2026'; words byte-identical after the figure")
ov("ConsequenceScreens.swift", 114, "of \\(target)", "derived", "Tithe Prototype.dc.html", "'of ' + target in the markup")
ov("ConsequenceScreens.swift", 131, None, "derived", "Tithe Prototype.dc.html:1433", "markup group(target-1100) + ' ' + unit + ' was not delivered. It stays on the record.'")
ov("ConsequenceScreens.swift", 208, "\\(target) delivered.", "derived", "Tithe Prototype.dc.html:1423", "markup group(target) + ' ' + unit + ' delivered.'")
ov("SessionExitScreens.swift", 236, "\\(duration) reclaimed.", "derived", "Tithe Commit Flow.dc.html", "this.fmt(s.durationMin) + ' reclaimed.'")
ov("SessionSetupScreen.swift", 343, "End early and $25 redirects to your Future.", "derived", "SetTermsADark.dc.html:566", "template `End early and ${bigValue} redirects to your ${path}.` instantiated with the fixture; FD-34 keeps the shipped builder for this node")
ov("RedesignFulfillFlow.swift", 66, "Checking for your transfer", "derived (VoiceOver)", None, "shipped LedgerView.swift:740 accessibility label carried onto the redesign fulfill CTA (plan 6 final review)", "Tithe/Screens/LedgerView.swift:740")
ov("TitheHoldButton.swift", 47, "Double tap to confirm.", "derived (VoiceOver)", None, "accessibility hint; FD-18 immediate confirm on the assistive path")
ov("TitheHoldButton.swift", 49, "Double tap to commit.", "derived (VoiceOver)", None, "accessibility hint for slide-to-commit")
ov("PermissionsScreen.swift", 608, "930 steps recorded.\nThe feed opens at 1,500.", "final", "Tithe Permissions.dc.html:100", "two markup lines joined with an embedded break; both halves byte-identical")
ov("RedesignScheduleMapping.swift", 175, "Calendar", "proposed (P-13)", None, "P-13: the live board renders 'Calendar' where the node reads 'Google Calendar' (ScheduleScreen.swift:394); ruling T3, never routed")
ov("RedesignClarityMapping.swift", 113, "redirected this week", "final", None, None)
ov("RedesignClarityMapping.swift", 114, "reclaimed all time", "final", None, None)
ov("ScheduleScreen.swift", 394, "Google Calendar", "final", None, "node literal; the live mapping substitutes 'Calendar' (P-13)")
ov("HabitsScreens.swift", 1121, "The shield lifts in 10 minutes either way.", "final", "Tithe Habits.dc.html:212", "FD-5 line (07-DECISIONS.md \u00a75). Seed \u00a75 C4 said it is NOT in the markup: no longer true, the prototype source was edited for FD-5 (backup Tithe Habits.dc.html.pre-fd5.bak lacks it). The code comment at HabitsScreens.swift:1115-1120 is stale, and reference/habHold.png now shows the line (viewed 2026-09-14), so phase9b-report.md:37 and plan 8 G17's 'stale reference' are history too")
ov("ObligationScreens.swift", 123, None, "final", "Tithe Prototype.dc.html:1465", "markup 'The 7 days passed. The transfer hasn\\u2019t moved.' on one line; the code embeds two breaks at the reference's wrap points, words byte-identical")
ov("HomeIdleScreen.swift", 226, "And what it\u2019s worth.", "final", "Tithe Commit Flow.dc.html:524", "markup 'And what it\\u2019s worth.' (JS escape); curly apostrophe verbatim")
ov("RedesignObligationMapping.swift", 139, None, "proposed (P-5)", "Tithe Prototype.dc.html", "P-5 (plan 6 report :281): 'Carried N days' eyebrow with the singular '1 day'; the node's literal is 'Carried 10 days' (ObligationScreens.swift:226)")
ov("RedesignClarityMapping.swift", 146, None, "proposed (P-12)", None, "P-12 'Taken 12 July' from the audit's completedAt")
ov("RedesignClarityMapping.swift", 152, None, "proposed (P-11)", None, "P-11 generalised count grammar")
ov("RedesignScheduleMapping.swift", 210, None, "proposed (P-10)", None, "P-10 'Wednesday 12': full weekday name and day number")
ov("ObligationScreens.swift", 451, "Amount", "final", "Tithe Prototype.dc.html:1480", "hand-corrected: the mechanical hit was the screen-index sheet (:481); the node literal is the fulfill not-linked row")
for n in range(10, 17):
    ov("ScheduleScreen.swift", 437 + (n - 10) // 2, str(n), "final", "Tithe Tabs.dc.html:1043-1044", f"hand-corrected: the day strip's `num: {n}` is an unquoted numeric prop; the mechanical hit was elsewhere")
ov("SessionSetupScreen.swift", 341, "2h 30m", "derived", "SetTermsADark.dc.html:429", "hand-corrected: the node computes the duration from `mins: 150`; the literal '2h 30m' is the fixture's rendering")
ov("RedesignObligationMapping.swift", 83, "Opened ", "proposed (P-8)", "Tithe Prototype.dc.html:1491", "P-8 (plan 6 report :284): 'Opened N hours ago' under 24h, else 'MMM d'; the node's literal is 'Opened 2 hours ago'")
for ln, w in [(238, "minute"), (239, "minutes"), (240, "hour"), (241, "hours"), (242, "app"), (243, "apps")]:
    ov("RedesignHomeMapping.swift", ln, w, "derived", "Tithe Commit Flow.dc.html:522-525", "hand-corrected: count nouns the mapping pluralises; the markup composes the same words")
ov("RedesignObligationMapping.swift", 61, "Completed", "proposed (P-7)", None, "P-7 (plan 6 report :283): Fitness ledger words Settled / Completed / Carried from the shipped outcomeLabel; the ledger node draws Pending / Verified / Settled / On your word / Lapsed only (Tithe Prototype.dc.html:1491-1495)")
ov("RedesignObligationMapping.swift", 62, "Carried", "proposed (P-7)", "Tithe Tabs.dc.html", "P-7; the word itself is the design vocabulary (design-law.md:8)")
ov("RedesignObligationMapping.swift", 65, "Outstanding", "proposed (P-6)", None, "P-6 (plan 6 report :282): ledger status for a money record inside its window, unclaimed; the node's outstanding rows read 'Pending'")
ov("RedesignObligationMapping.swift", 71, "Closed", "proposed (plan 6 fallback 1)", "Tithe Prototype.dc.html:1432", "plan 6 report :285: ledgerStatus for .notAnObligation; the word exists in the markup as the carry window's 'Closed'")
ov("RedesignObligationMapping.swift", 115, "Checking", "proposed (plan 6 fallback 2)", None, "hand-corrected: the mechanical hit was 'Chase Checking' in the link node; this is the fulfill From-row fallback taken from the shipped CopyBank.Obligation.putInstruction naming", "Tithe/Utilities/CopyBank.swift")
ov("RedesignObligationMapping.swift", 69, "Lapsed", "final", "Tithe Prototype.dc.html:1495", "hand-corrected: the mechanical hit was the screen-index sheet (:533); the ledger row literal is :1495. FD-1 ruled 'Lapsed' member-facing")
ov("ObligationScreens.swift", 592, "Lapsed", "final", "Tithe Prototype.dc.html:1495", "hand-corrected as above")
ov("RedesignSessionLoopMapping.swift", 55, "Two hours", "final", "Tithe Commit Flow.dc.html", "the node's own 'Two hours. Reclaim them.'; the other eleven hour words are P-1")
ov("ScheduleScreen.swift", 537, "%02d", "derived", None, "minute zero-padding format")
ov("RedesignScheduleRowMapping.swift", 100, "\u2013", "derived", None, "en dash joining a time range")
ov("SessionSetupScreen.swift", 328, "$10", "final", None, "range label on the router-only node; FD-34 records that '$10' to '$500' contradicts the $200 cap (OnboardingStore TitheAmountPolicy)")
ov("SessionSetupScreen.swift", 329, "$500", "divergent (node range label; contradicts the shipped $200 cap, FD-34)", None, "FD-34: the router-only SessionSetupScreen's range labels ('$10' to '$500') contradict CL-9's $200 cap; the lane keeps the shipped builder for this node")

def key(r):
    return (os.path.basename(r["file"]), r["line"], r["value"])

def pitem(doc):
    m = re.search(r"\bP-(\d+)\b", doc)
    return f"P-{m.group(1)}" if m else None

out = []
dropped = collections.Counter()
for r in rows:
    base = os.path.basename(r["file"])
    if r["class"] == "preview":
        dropped["preview (#Preview / PreviewProvider only)"] += 1; continue
    if r["excluded_reason"] in ("identifier", "asset", "sfsymbol", "empty", "symbol-only", "hex", "file", "typename"):
        # identifiers inside Copy enums that ARE rendered words (single lowercase nouns) stay
        if r["excluded_reason"] == "identifier" and r["class"] in ("copy",) and re.fullmatch(r"[a-z]+", r["value"]):
            pass
        elif r["excluded_reason"] == "symbol-only" and r["value"] == "\u2013":
            pass
        else:
            dropped[f"excluded: {r['excluded_reason']}"] += 1; continue
    if r["excluded_reason"] == "numeric" and r["class"] not in ("copy", "fixture"):
        dropped["excluded: numeric"] += 1; continue
    o = OV.get(key(r)) or OV.get((base, r["line"], None))
    status = None; proto = r["proto"]; note = ""; shipped = r["shipped"]
    if o:
        status = o["status"]; proto = o["proto"] or proto; note = o["note"] or ""; shipped = o["shipped"] or shipped
    if status is None:
        p = pitem(r["doc"])
        if p:
            status = f"proposed ({p})"
        elif r["class"] == "a11y":
            status = "derived (VoiceOver)"
        elif r["proto_how"] == "exact" or r["proto_how"] == "html-escaped":
            status = "final"
        elif r["proto_how"] == "pattern":
            status = "derived"; note = "format string; markup composes the same words at runtime"
        elif r["interp"] or r["class"] == "derived":
            status = "derived"
        else:
            status = "divergent (not found in prototype markup; see notes)"
    how = r["proto_how"] or ""
    if r["proto_how"] and r["proto_how"].startswith("partial"):
        note = (note + "; " if note else "") + r["proto_how"]
    lawhits = list(r["law"])
    v_noint = re.sub(r"\\\((?:[^()]|\([^()]*\))*\)", "", r["value"])
    if "exclamation" in lawhits and "!" not in v_noint: lawhits.remove("exclamation")
    if "winning/losing" in lawhits and re.search(r"\blost\b", v_noint, re.I) and not re.search(r"\b(win|wins|winning|won|lose|loses|losing|loss)\b", v_noint, re.I):
        lawhits[lawhits.index("winning/losing")] = "'lost' (winning/losing family; prototype-final, decision D-item)"
    if "streaks" in lawhits and re.search(r"\bNo streaks\b", v_noint):
        lawhits[lawhits.index("streaks")] = "'streaks' named to negate it (banned word in prototype-final copy, decision D-item)"
    law = "pass" if not lawhits else "; ".join(lawhits)
    # law nuance: the em dash on the ruled homeReclaimed line
    if law != "pass" and "em dash" in law and "FD-32" in note:
        law = "em dash (ruled exception FD-32)"
    cites = ", ".join(r["cites"]) if r["cites"] else ""
    if cites and proto and cites not in note:
        note = (note + "; " if note else "") + f"doc cites {cites}"
    elif cites and not proto:
        note = (note + "; " if note else "") + f"doc cites {cites}"
    out.append({
        "string": r["value"].replace("\n", "\\n"),
        "redesign file:line": f"{r['file']}:{r['line']}",
        "Copy constant": r["constant"] or "",
        "prototype source": proto or "none",
        "shipped counterpart": shipped or "none",
        "status": status,
        "law check": law,
        "notes": note,
        "_class": r["class"],
    })

# de-dupe identical (file,line,string) rows
seen = set(); uniq = []
for o in out:
    k = (o["redesign file:line"], o["string"])
    if k in seen: continue
    seen.add(k); uniq.append(o)
out = uniq

cols = ["string", "redesign file:line", "Copy constant", "prototype source", "shipped counterpart", "status", "law check", "notes"]
with open(os.path.join(OUTDIR, "copy-register.csv"), "w", newline="") as fh:
    w = csv.DictWriter(fh, fieldnames=cols, extrasaction="ignore"); w.writeheader()
    for o in out: w.writerow(o)

by_status = collections.Counter(o["status"].split(" (")[0] for o in out)
by_status_full = collections.Counter(o["status"] for o in out)
law_fail = [o for o in out if o["law check"] != "pass"]

# hand-verification sample: 10% of 'final' rows, seeded
finals = [o for o in out if o["status"] == "final"]
random.seed(20260914)
sample = random.sample(finals, max(1, round(len(finals) * 0.10)))
json.dump(sample, open(os.path.join(OUTDIR, "sample.json"), "w"), indent=1, ensure_ascii=False)

def md_escape(s):
    return s.replace("|", "\\|").replace("\n", "\\n")

with open(os.path.join(OUTDIR, "copy-register.md"), "w") as fh:
    fh.write("# Copy register — redesign member-facing strings\n\n")
    fh.write("Generated 2026-09-14 by `extract_copy.py` + `build_register.py` (method.md §1) over `Tithe/Screens/Redesign/**` and `Tithe/Components/Redesign/**` at HEAD `6d39ab9`, branch `redesign-2026-09`. Read-only. The CSV beside this file is the same data.\n\n")
    fh.write("## Counts\n\n")
    fh.write(f"Rows: **{len(out)}**\n\n| status | rows |\n|---|---|\n")
    for k, v in sorted(by_status_full.items(), key=lambda kv: (-kv[1], kv[0])):
        fh.write(f"| {k} | {v} |\n")
    fh.write(f"\nLaw-check failures: **{len(law_fail)}** (listed in §Law first, then in the table).\n\n")
    fh.write("Dropped before the table (not member-facing): " + "; ".join(f"{k} {v}" for k, v in dropped.items()) + ". See method.md for the rules.\n\n")
    fh.write("### Status key\n\n- `final` = byte-identical to a line of the prototype markup (the cited `file:line`).\n- `proposed (P-n / FD-n)` = a string the lane introduced and routed (or should have routed) to the founder; not in the markup.\n- `derived` = built from a rule (a count, a format string, a template the markup also composes at runtime, or a VoiceOver label with no visual node).\n- `divergent` = differs from the markup, or has no markup source and no P-item; how, in the notes.\n\n")
    fh.write("## Law check failures\n\n| string | file:line | rule | notes |\n|---|---|---|---|\n")
    for o in law_fail:
        fh.write(f"| {md_escape(o['string'])} | `{o['redesign file:line']}` | {o['law check']} | {md_escape(o['notes'])} |\n")
    fh.write("\n## The register\n\n| string | redesign file:line | Copy constant | prototype source | shipped counterpart | status | law check | notes |\n|---|---|---|---|---|---|---|---|\n")
    for o in sorted(out, key=lambda o: (o["redesign file:line"].rsplit(":", 1)[0], int(o["redesign file:line"].rsplit(":", 1)[1]))):
        fh.write("| " + " | ".join(md_escape(str(o[c])) if c != "redesign file:line" else f"`{o[c]}`" for c in cols) + " |\n")

print(len(out), "register rows;", dict(by_status), "; law fails", len(law_fail), "; sample", len(sample), "of", len(finals), "finals")
print("dropped:", dict(dropped))
