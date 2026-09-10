# Founder open decisions — living register (2026-09-01)

> Controller-maintained. Every item cited by a code comment or report as "founder-queued" MUST
> appear here (Tabs T8's review caught an unsupported cross-reference; this file makes such
> claims verifiable). Resolve items by founder word; move resolved items to the bottom, dated.

## Open

| ID | Decision | Where it binds |
|---|---|---|
| FD-1 | Ledger vocabulary: "Lapsed" (All-Flows node) vs "Unresolved" (K.12 direction) | Tabs Task 10 pins |
| FD-2 | linkComplete: functional two-account screen vs node's one-account mock | Onboarding re-gate disclosure |
| FD-3 | fitnessExit escape hatch ("Continue session") — node doesn't draw it; kept pending | FitnessExitDecisionView (dated comment at site) |
| FD-4 | Veto window: paywall rebuild + "Set your Tithe." amount headline (§L.1 interpretation) | One-string swaps if vetoed |
| FD-5 | Habits shield-hold ceiling: 10 / 5 / 0 minutes | Habits Phase 2 gate (R-H1) |
| FD-6 | J.1 charity re-route: the VALUE is design-answered (the member's set Tithe amount, per obDebtSettle); the money-path ROUTING approval remains founder-gated at the Task 5 proposal | Tabs Task 5 |
| FD-7 | Sub-line typography tension: nodes draw 19px (Neue-Haas-flavored) sub-lines on sessionComplete / conseqConfirm / conseqCompleted / obLapsed; shipped uses the CL-2 one-dark-type-scale body17. Node wins or scale rule wins? | SessionCompleteView, ConsequenceStandingView, LapsedObligationView sub-lines (currently body17 per precedent) |
| FD-8 | Community "a member" firstName fallback copy | ShareMomentSheet (functional placeholder) |

| FD-10 | Permissions counsel reconciliation: OLD RULINGS STAND (D8 code-true Health copy, D6/D15 reminders register, D11 ground). Prototype source to be corrected to the register's settled strings; reference regenerated. | Phase 2 permissions screen (pinned both ways until reconciled) |
| FD-11 | Diff thresholds CALIBRATED: photo/statement ≤4.5%, text/utility ≤2.5%, band-by-band attribution mandatory for anything over 1.0%. | compare.mjs + every phase report from Phase 3 onward |
| FD-12 | linkConsent CTA string: the drop's frame reads "Link financial account"; the counsel-locked shipped CopyBank.WitnessConsent CTA reads "Link savings or brokerage account." Rendered frame-verbatim in the redesign screen, pinned both directions. Which is current? (counsel-adjacent) | Phase 3 linkConsent + CopyBank.WitnessConsent |
| FD-13 | charityPicker reference shows a full-color CTA on an unselected screen, contradicting the section's own written "CTA stays inert" rule; build follows the written rule (8.95% diff dominated by this). Regenerate/correct the reference, or is the colored CTA intended? | Phase 3 charityPicker |
| FD-9 | Schedule permission takeover scope: review-verified facts (task-12-review.md) — calendar access powers ONLY session auto-start (CalendarService.fetchUpcomingEvents → triggerIfAllowed); the Schedule tab's own board/agenda/Rules never read EventKit. J.3's full-screen takeover therefore blocks a fully working board for the prior-grant-then-revoke population. Keep the takeover as designed, or scope it to the auto-start feature it actually protects? | Tabs Task 12 (shipped as J.3 specified; one-condition change if rescoped) |

## Resolved (dated)

| FD-23 | Fitness single-unit model (2026-09-10): founder chose **option 1, adopt the proposal**. `739344a` (OB-2 single-unit fitness goal plus the legacy goal-config migration in `ConsequenceRecord.swift`) cherry-picked onto `ui-ux-audit-polish` by the founder's word; three conflicts resolved at conversion (the source lane's onboarding-redesign copy block is not carried, only `CopyBank.FitnessConfig`; the pinning tests move from the retired `OnboardingRedesignCopyTests.swift` into `FitnessConfigCopyTests.swift`; project registrations rebuilt). Gate 2 money proposals: both ruled. |
| FD-22 | Fitness debt lifecycle (2026-09-10): founder ruled **2 / 7 / 14**. Earn-back 48 hours from the most recent break; carried from day 3; alert and settle deck (Carry it forward / Give instead) at day **7** (supersedes the Day-10 threshold); hard ceiling day **14**, at which an unsettled debt is marked **Lapsed** (kept in history, removed from active Home), never deleted. Second break: keep the larger obligation, never reset the original clock, reopen 48 hours for the new obligation only. Never stack debts. Amendment to the M2 proposal: `.planning/proposals/2026-09-10-fitness-debt-lifecycle-amendment.md` Reading A confirmed and patch cut 2026-09-10; R10 (delivery detection: a carried debt closes as settled once the HealthKit total since the most recent break covers the remaining gap) ruled yes the same day and cut as `2026-09-10-fitness-debt-r10-delivery.patch`; R11 (the 48-hour window starts at the break instant, not the following midnight) ruled the same day and folded into that patch. |
| FD-17 | Integration approach (2026-09-07): founder chose **C, mainline-first** — port the old lanes' non-visual + mixed work onto `ui-ux-audit-polish` in three reviewed merges (habits/schema behind `isBindingSchemaLive`; Firestore rules + emulator suite, no deploy; Day-10 engine half, with the SessionService/FitnessExit hunks staged as a money-path proposal), then re-cut the redesign onto the updated mainline and wire section by section behind a build-config flag (Release OFF); one removal commit at the end. Spec: redesign branch `.planning/redesign/2026-09-07-integration-design.md`. |
| FD-18 | VoiceOver confirm dwell (2026-09-07): founder chose **option 1** — the assistive-path accessibility action confirms immediately (`confirmWithoutHold()`); the 900ms dwell protects the sighted gesture only. Pinned as behaviour; revisit with VoiceOver user feedback. |
| FD-16 | Photo-tier list (2026-09-07): founder ruled "re-tier the four" — `shieldConfirm`, `conseqConfirm`, `commitPaths`, `commitReview` move to the photo tier (≤4.5%) in `photo-screens.json`; visual example `scratchpad/redesign-phase0-evidence/photo-tier-question.png`. Applied after the whole-branch fix round lands so its before/after table is not muddled. |
| FD-15 | "Reference Screens (standalone).html" (founder, 2026-09-03): a hand-authored re-drawing of homeEmpty/homeFailure/homeUnreadable/obPending diverging from the canonical .dc.html in 20 rows (Medium CTAs, 56pt CTAs, footnote dropped, 145pt headline air, blue pending eyebrow, glass cells, 0.06em tab tracking). Founder ruled 2026-09-03: **prototype stays authoritative; the file is an artifact; nothing changes.** FD-14 (Bold CTAs) unaffected. Sheet: redesign worktree `.superpowers/sdd/2026-09-02-redesign-phase0/standalone-reference-screens-review.md`. |
| FD-14 | CTA font authoring bug: founder evaluated the crops (2026-09-03) — "bottom is right": Neue Haas Bold 17 per 02-TOKENS. The prototype's Futura-at-700 CTA inline style is corrected in prototype source and ALL references regenerated. |
| ID | Resolution (2026-09-02, redesign handoff + 07-DECISIONS) |
|---|---|
| FD-21 | includeEntireCategory (2026-09-08): founder ruled **true**. Every FamilyActivitySelection the redesign app-selection node creates or edits is constructed with `includeEntireCategory: true` (a category pick covers apps installed later). Scope: the redesign onboarding seam; the four shipped picker sites (AuditDetailView, SessionSetupView, SetupFlowView, ScheduleEditorView) keep their current construction until their own redesign plans and are listed as a follow-up in register §P. |
| FD-20 | appSelection new strings (2026-09-08): founder approved verbatim the strings on the canvas https://claude.ai/code/artifact/08f71215-fffd-4a0b-b745-b2df58fb47ee: "Choose apps"; "Apps"; "Categories"; "Chosen one by one in the picker."; "Every app in the category, including ones you install later."; "Apple shows the list. Tithe only ever sees a count."; "Edit selection"; and the state-1 sub extension "You choose them from your own phone, in the next step." Headline, sub and "N selected" footnote stay the spec's. |
| FD-19 | appSelection design (2026-09-08): founder chose **option B, two-state**: one screen; before the picker a statement with "Choose apps" (no checkable list, because nothing tapped there can pre-fill Apple's picker); the CTA presents the iOS FamilyActivityPicker with Tithe header/footer copy; after the picker the screen shows only token counts (apps, categories) as record cells, "Continue", and a quiet "Edit selection" that reopens the picker pre-populated. Mock: the canvas above (artboards 1, 2, 2b). Plan: redesign worktree `.planning/plans/2026-09-08-redesign-appselection-two-state.md`. |
| FD-1 | "Lapsed" IS member-facing (07-obligation renders it, deliberately untinted). "Unresolved" retired. |
| FD-2 | linkComplete = ONE account + the self-transfer agreement row (03-branches §linkComplete). Two-account screen retired at rebuild. |
| FD-3 | No extra escape hatch on fitnessExit — "Keep reclaiming" IS the return route (06-session-loop). |
| FD-4 | Paywall CTA "Start the trial" confirmed; amount headline "Set your Tithe." stands (02-onboarding). |
| FD-5 | Habits hold BOUNDED at 10 minutes, lifts on its own, no obligation at ceiling; final copy in 07-DECISIONS §5. |
| FD-7 | Sub-lines 19pt Roman per the token table; paywall footnote = the compliance string in 07-DECISIONS §7. |
| FD-8 | "A member" fallback confirmed; sentence-cased at line start, lower mid-sentence. |
| FD-9 | Schedule takeover stands as drawn (design authority); rescope facts remain on file. |

