# App logic audit — walkthrough + money-path trace

**2026-07-30.** Run directly (no subagents — the spend limit killed both earlier attempts). Build succeeded from the current working tree; walkthrough on a clean simulator.

**Answer to "the logic is completely messed up": two things compound.** Your demo build shows *fabricated dashboard data*, and the savings break flow *describes money movement that no longer exists*. Together, a Future-path demo asserts sessions you never ran and a transfer that will never happen.

---

## P0-1 · The DEBUG dashboard is hardcoded fiction

`Tithe/Screens/DashboardView.swift:516-548`

The entire dashboard module is `#if DEBUG` static content:

> "Ten hours back. **$225 moved toward you.**"
> "Shield holding — **14 apps locked**"
> "Deep Work Mornings · until 11:00 · $25.00/session"
> "**Five of seven windows held this week. One redirect on Thursday.**"
> "**$225 redirected** · to savings"
> "Every redirect this month landed in your own account. October closed at $180, so you are $45 ahead."

None of it derives from real state. It asserts sessions, money, a live shield, and a prior month's total that never existed.

**Release is correctly guarded** — `guard sessionStore.totalSessions > 0 else { return nil }`, then everything computes from `sessionStore`. So this never ships.

**But every build you demo shows invented numbers.** If a YC partner asks to see the app in an interview, this is what they see. Worth fixing before that happens, not after.

**Fix options:** gate the mock behind a distinct env flag (`TITHE_DEMO_DATA=1`) so DEBUG defaults to real state; or seed the DEBUG store with real session records so numbers are genuine-but-synthetic. The second is better for demos.

---

## P0-2 · The break flow describes an auto-transfer that no longer exists

This is the same class of false claim already corrected on the website — the app was never updated.

| Where | What the member is told |
|---|---|
| `ExitConfirmView.swift:49` | "**Settles to your linked account in 1 to 3 business days.** You'll get a confirmation when it does." |
| `ExitConfirmView.swift:53` | "**Your tithe is on its way.** You'll get a confirmation when it settles." |
| `ConsequenceConfirmationView.swift:140` | "**the transfer is in motion.**" |
| `TitheDesignSystem.swift:265` | "**$10 moves to your savings.**" |
| `Screen9B_LinkAccounts` (linkAccounts) | "Choose where your **money redirects** when focus breaks." |

Under the ratified self-transfer architecture (`FUTURE-PATH-SELF-TRANSFER.md`) **the member moves their own money and Tithe initiates nothing.** Nothing settles in 1–3 business days. Nothing is in motion. There is no transfer.

**Severity:** demo-breaking now; **compliance exposure** the moment savings activates. This is exactly the wording flagged as "not merely off-voice, factually false" in `DESIGN-DEVIATIONS-FOR-DESIGNER.md` §B1.

**Fix:** rewrite to member-as-actor, matching the corrected website copy. Founder/counsel should ratify the final strings — these are money claims, not microcopy.

---

## P0-3 · The demo build routes savings into the retired Dwolla mock

`SavingsConsequenceService.swift:53` — DEBUG forces `.mock`. `mockTransfer()` sleeps 1 second, sets `.completed`, returns success.

So a demo break on Future: fake 1-second delay → "the transfer is in motion" → "settles in 1 to 3 business days" → ledger shows it as done. **A complete, convincing simulation of a mechanic the company retired in July.**

Compounded by the **uncommitted `LaunchConfigService` change** that force-enables savings in DEBUG — so this path is now the *default* demo experience rather than a hidden one.

---

## P1-1 · The self-transfer UI does not exist

Grepped the codebase for the flow described in `FUTURE-PATH-SELF-TRANSFER.md` (open bank → member transfers → attests → Plaid verifies): **zero implementation.** No attest screen, no bank deep-link, no verification surface.

Savings cannot function as designed even if the kill switch were flipped. This is the single largest gap between the architecture of record and the code.

---

## P1-2 · `linkAccounts` does not link accounts

Screen 14 (`linkAccounts`) renders "WHERE DOES YOUR TITHE GO?" with a Savings / Investments radio pair and a Continue button. **No Plaid Link step appears on it.** Either the linking happens after Continue (unverified — could not complete the flow without live Plaid), or a member finishes onboarding on the Future path with no account connected.

Also: heavy dead space between the two options and the CTA — roughly half the screen.

---

## P2-1 · `Screen9A_KYCCollection` is dead code that still collects SSN

Now orphaned — `.kycCollection` is returned by no route (verified in the current tree; this was fixed in **uncommitted** work during this session). But the file still exists and still contains fields for **legal address, DOB, and SSN last-4**.

`DECISIONS-2026-07-07.md` records KYC/SSN as removed from the member path as a data-minimisation win. Leaving the collection UI in the binary undercuts that claim if anyone inspects it. The file's own comment says deletion is "pending the Aug 1 App Review cleanup" — do it before submission.

---

## Corrections to my earlier claims

Two things I told the founder earlier were wrong, both from reading a tree that was changing underneath me:

1. **"Onboarding still routes savings through KYC"** — **false as of now.** `nextScreen(after:)` sends `.future` → `.linkAccounts`. Fixed in uncommitted work after my first read.
2. **"`investments` is a half-wired fourth destination"** — **false.** It is a `DestinationType` (savings account vs investment account) selectable inside the `.future` path at `Screen9B_LinkAccounts.swift:155`. Working as designed.

---

## Working-tree warning

**16 modified files, uncommitted**, most of which this session did not touch: `ActiveSessionView`, `DashboardView`, `Screen13_Paywall`, `Screen5B_HowItWorks`, `SessionSetupView`, `ExitConfirmView`, `FitnessExitDecisionView`, `CopyBank`, `TitheLogger`, `OnboardingState`, `TitheApp`, plus `project.pbxproj`.

Parallel editing is why two of my findings went stale mid-audit. **Recommend committing the current state before Aug 1** so the submission build is a known quantity — right now there is no commit that represents what would ship.

Also uncommitted and **should not ride a TestFlight build as-is**: the `LaunchConfigService` DEBUG savings force-enable.

---

## Suggested order before Aug 1

| Priority | Item | Gate |
|---|---|---|
| 1 | Rewrite the break-flow money copy to member-as-actor (P0-2) | founder + counsel |
| 2 | Delete `Screen9A_KYCCollection` (P2-1) | safe |
| 3 | Gate the DEBUG dashboard mock behind its own flag (P0-1) | safe |
| 4 | Commit the working tree | founder |
| 5 | Self-transfer UI (P1-1) | post-submission; savings stays dark |
