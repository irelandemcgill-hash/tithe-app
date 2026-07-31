# Archive — 2026-07-31 consolidation

37 documents moved here. **Nothing was deleted.** Full history is in git.

## Why

`.planning/` had grown to 80 root-level documents, three of which read like a definition
of the product. With no marker for which one was true, any question about what the app
does had three answers. That ambiguity produced real errors — including a description of a
subscription-termination mechanic the app has never had, which reached the counsel handoff.

The fix was to name one canonical source ([`/TITHE.md`](../../../TITHE.md), derived from
the shipping code with file citations) and move superseded material out of the way.

## What is in here

| Group | Files | Superseded by |
|---|---|---|
| Founding docs (Mar–Apr) | `PROJECT.md`, `REQUIREMENTS.md`, `MILESTONES.md`, `V1_NEW_FEATURES_PLAN.md` | `/TITHE.md` |
| Competing north star | `NORTH-STAR-SYNTHESIS.md` | `/TITHE.md`; ambition lives in `TITHE-NORTH-STAR-VISION.md` |
| Fable agent-run briefs | `FABLE-*.md` (5) | one-off session artifacts, run completed |
| Design feedback rounds | `DESIGNER-FEEDBACK-UX-PASS-1/2.md`, `UX-FLOW-REVIEW-PASS-1.md`, `PHASE-2-DESIGN-ENABLEMENT.md` | applied; `TITHE-UI-STANDARDS.md` is current |
| Superseded audits | `WEEKLY-AUDIT-2026-07-20.md`, `SHIP-READINESS-REVIEW.md`, `DOUBLE-DIAMOND-AUDIT.md`, `PAYWALL-KYC-SWIFT-REVIEW.md` | `LAUNCH-READINESS-AUDIT-2026-07-31.md` |
| Superseded money-path work | `PROPOSALS-MONEY-PATH-2026-07-20.md` | `LOGIC-AUDIT-2026-07-30.md` |
| Webflow-era website work | `WEBSITE-AUDIT.md`, `SITE-AND-LOGIC-TRIAGE.md`, `ROADMAP-SITE-AND-LOGIC.md` | Canva pivot — `WEBSITE-BUILD-SPEC.md`, `WEBSITE-HANDOFF.md` |
| YC application (submitted) | `YC-APPLICATION-DRAFT.md`, `YC-MASTER-NARRATIVE.md`, `YC-FOUNDER-ANSWERS.md`, `YC-SUBMIT-PACKET.md`, `YC-AND-LISTING-PLAN.md` | submitted 2026-07-31; `YC-PRODUCT-FOUNDATION.md` stays live as the code-derived product reference |
| Legal tracker | `LEGAL-READINESS.md` | `COUNSEL-HANDOFF.md` + Legal L1–L7 tasks |
| Session/QA one-offs | `SESSION-REPORT-2026-07-06.md`, `UNTRACKED-TRIAGE-2026-07-07.md`, `DEMO-BRIEF-2026-07-21.md`, `DEVICE-QA-RUNBOOK.md`, `COPYBANK-EXPORT-2026-07-08.md`, `NEW-SURFACES-NOTES.md`, `WATCH-IMPLEMENTATION-BRIEF.md`, `QUIZ-AUDIT-AGENT-ONBOARDING.md`, `VOICE-V2-TODO.md` | point-in-time; `DEVICE_TEST_CHECKLIST.md` is the live QA doc |

## What was deliberately NOT archived

Anything referenced by `CLAUDE.md`, an agent charter, or code — and anything gating an open
task. Archiving those would have broken live configuration. That is why 43 documents remain
in `.planning/` rather than the handful a pure cleanup would leave.

## Rule

**Do not cite anything in this directory as a statement of what the app does.** It is
history. For current behaviour the source is `/TITHE.md`, and under it, the code.
