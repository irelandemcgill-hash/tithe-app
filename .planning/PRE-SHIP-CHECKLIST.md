# Pre-ship checklist

Run `./scripts/ship-check.sh` first. It must print PASS. This file covers only the
invariants a machine cannot judge. Every line is a yes/no fact — not a bug hunt.

Spec: `SPEC-2026-08-07-launch-readiness.md` §3.

Families 1 (money correctness) and 4 (platform integrity) are absent on purpose — they are
the automated half, and `ship-check.sh` owns them. What follows is what no test can answer.

## Family 2 — App Review gates
- [ ] Every data type collected is declared in the App Store privacy nutrition label,
      and nothing undeclared is collected. **Plaid Transactions-level access must be
      reflected before submission.**
- [ ] Calendar usage string is accurate and the denial path is graceful.
      Key: `NSCalendarsFullAccessUsageDescription` (`Tithe/Info.plist:32`).
- [ ] HealthKit usage strings are accurate and the denial paths are graceful.
      Keys: `NSHealthShareUsageDescription`, `NSHealthUpdateUsageDescription`
      (`Tithe/Info.plist:34,36`).
- [ ] Account deletion removes all member data — run it on a real account and verify.
- [ ] `https://takeyourtithe.com/terms` returns 200 and the App Store metadata link
      resolves. **Extensionless slug** — `/terms.html` is a different, stale surface.
- [ ] `https://takeyourtithe.com/privacy` returns 200 and matches what the build actually
      collects. App Review follows this URL.
- [ ] The live legal pages and the repo copies carry the **same effective date**.
      Webflow is canonical for the public pages; `backend/public/privacy/index.html` and
      `backend/public/terms/index.html` are the drafting source and the Firebase mirror.
      Editing one and not the other is how the stale May-13 policy survived — see
      `.planning/LEGAL-URL-404-FINDING.md` for the sync procedure.

## Family 5 — Feature honesty
- [ ] No screen describes or offers a feature this build cannot deliver.
- [ ] Every method offered in onboarding is actually reachable and functional.
- [ ] Marketing claims match the build. **There is more than one public surface, and they
      do not share a source.** Check each:
  - [ ] `takeyourtithe.com` — the marketing site. Lives in **Webflow** (migration to Canva
        Sites is in flight), *not* in this repo. Nothing in git reaches it.
  - [ ] `backend/public/index.html` — a full marketing page in **this repo**, published by
        Firebase Hosting to `https://tithe-app-192e5.web.app/` **and**
        `https://app.takeyourtithe.com/` (one hosting block in `backend/firebase.json`,
        project `tithe-app-192e5`). A fix to the marketing site will not reach it.
  - [ ] Confirm the stale hand-built static site at `~/Desktop/Tithe/site/` (its own Netlify
        config, its own `privacy.html`) is not serving anything on the domain. Deploy status
        was unverified as of `.planning/WEBSITE-HANDOFF.md` §1.
- [ ] Savings: whatever the surfaces above promise about savings matches whether the path
      is actually enabled in this build.

## Family 3 — Three peers
- [ ] Wherever all three methods appear, order is **Future → Fitness → Philanthropy**.
- [ ] No method's copy frames its consequence as punishment.
- [ ] All three have a delivered-value surface.

## Taste (not correctness — no test can do this)
- [ ] Walk the app in **both** light and dark mode.
- [ ] The exit-decision moment feels deliberate, not punitive.
