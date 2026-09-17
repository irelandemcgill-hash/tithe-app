# Build-29 hardware QA findings (2026-09-17 · 2.0 (29) · device: Ireland's iPhone)

Runsheet: `QA-RUNSHEET-BUILD29.md` · artifact https://claude.ai/artifact/UYUwJbv7FM2dtktLoBCyUH

## Pre-pass (not a leg)

- **Device signing took the morning** (no Apple ID in Xcode, missing WWDR G3 intermediate, keychain reset, a damaged signing key). Fixed; recorded in agent memory.
- **First launch opened on the old trial-ended paywall.** Not a bug: Xcode installed over July's app, so July's signed-in, past-onboarding, lapsed-sandbox state carried over and Gate 3 (`TitheApp.swift:512`) paywalled correctly. Resolved by deleting the app and reinstalling. Side observation: the lapsed-member paywall is still the legacy `PaywallView`; it has no redesign draw.

## F-1 · FOUNDER TO-DO — the attention audit's questions and answers need rewriting (FD-89)

Founder, on device, 2026-09-17: "this question and answers need to be better. either we can change them here or please note this as a to-do for me separately" — then "same for this" on the next two screens. Four screens, one flow (onboarding, so outside the three-question copy test; this is a quality call, not a law violation).

| # | screen | now | what is weak (controller's read, for the rewrite) |
|---|---|---|---|
| 1 | `auditPlatforms` | "Which of these takes the most?" / "All that apply." · Instagram, TikTok, X, YouTube, Reddit | **No "Other apps" option** (founder's first note). Engineering fact: the service model `AuditPlatform` (`AuditQuestionBank.swift:8-35`) already supports Snapchat, Facebook, Shopping and **"Other apps" with its own question set** (`:131`); the redesign screen's own enum `RedesignAuditPlatform` (`AuditContentBlocks.swift:377`) pins five, from `screens/02-onboarding.md`. Adding the option is small once the list is decided; it moves a spec-pinned order, a pin (`AuditScreensPinTests.swift:78`) and the `auditPlatforms` fixture. |
| 2 | `auditRatings` | "What did it give back?" · per app: Worth it / Not sure / Not worth it | "It" is ambiguous (the app, or the time spent in it). The same three-pill verdict repeats identically for every app picked, so five apps is fifteen identical buttons. "Not sure" is an easy exit that yields no signal. *Not yet traced:* what each rating drives downstream (`RedesignAuditFlowModel.rate(_:)`, `:74`); the rewrite should know that first. |
| 3 | `auditCommitments` | "What do you want back?" / "All that apply." · My mornings, Evenings at home, Focus at work, Time with people | Mixes times of day (mornings, evenings) with pursuits (focus, people), so the choices are not parallel. No way to name something else. |
| 4 | the "Noted." reflection | "Noted." / "You want your mornings back. Nothing is set yet. You set your own Tithe." | *Not yet checked:* what it says when several answers are picked on screen 3 (the device run picked one). Three short sentences doing three jobs. |

**Next step when you're ready:** decide the intent of each screen (what the answer is FOR), then the words. The lane implements from there in one short plan; the "Other apps" option alone can land sooner on your word, since its label already exists in shipped code.

## F-2 · FOUNDER TO-DO — redesign the app-selection screen (FD-90)

Founder, on device, 2026-09-17: "make a note for me to redesign this screen." Screen: `appSelection`, before the picker opens ("What gets shielded." / "These apps close while you reclaim. You choose them from your own phone, in the next step." / footnote "Apple shows the list. Tithe only ever sees a count." / "Choose apps").

Observations to carry into the redesign (controller's read, not a brief):
- **Most of the screen is empty.** The copy sits at the top and the footnote and pill at the bottom, with roughly 60% of the height blank between them. It is the moment a member decides what Tithe takes from them, and nothing on screen shows it.
- **It is a two-state screen** (plan 1a): after the picker returns, the `.set` state draws the chosen count. The redesign should be done for both states together.
- **Two lines repeat on the Apple picker sheet**, "What gets shielded." and the footnote, so the member reads both twice in one sitting (`cross-surface-duplicates.md`).
- The copy pass flagged the sub-line's second sentence as narrating the pill beneath it. Onboarding is exempt from that test by your ruling, so this is input, not a finding.
