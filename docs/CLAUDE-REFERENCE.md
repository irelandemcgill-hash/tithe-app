# Tithe iOS — Claude Code Instructions

> ## 🔴 READ `/TITHE.md` BEFORE ANSWERING ANY QUESTION ABOUT WHAT THE APP DOES
>
> `/TITHE.md` is the **canonical definition of the product**, derived from the shipping code
> with file:line citations. It outranks every planning doc, task title, agent charter, and
> prior session summary in this repo. Where it disagrees with the code, the code wins and
> `/TITHE.md` is the bug — fix it, visibly and dated.
>
> **Sourcing rule (non-negotiable):** any claim about what the app does cites a `file:line`
> under `Tithe/` or `backend/`. **Never a task title, a planning doc, or a session summary.**
> This rule exists because those exact sources produced shipped-copy claims that were only
> code comments, and a "3-strike subscription termination" that was asserted from a task
> title and forwarded to counsel as fact (see tasks #54, #110).
>
> `.planning/` is working material and history. `.planning/archive/` is superseded — never
> cite it at all.

> **Read `.planning/FOUNDER-FEEDBACK.md` first** — founder working preferences, corrections, and
> cadence learnings from prior sessions. Honor it alongside the rules below.
>
> **`.planning/STATUS.md` is the single source of truth for project state** — current build,
> deploy state, launch gates, and what's next. Read it to answer "where are we." Its sibling
> **`.planning/.continue-here.md`** (hidden dotfile) is the per-session agent handoff — lane,
> task N of M, pause point. STATUS.md says where the *launch* is; `.continue-here.md` says where
> the *work* is paused. Read both at session start, update both at session end. **Never write a
> new status/overview doc — edit STATUS.md in place.** The GSD phase
> tracker (`phases/`, `ROADMAP.md`, `STATE.md`) is **retired as the working model** (kept
> reconciled so `/gsd:progress` reads true, but not the model — don't resume plan/execute on it).

## Engineering Method (REQUIRED)

> Full method: **`.planning/ENGINEERING-METHOD.md`** — read it at session start. The non-negotiables:

- **Code is truth; documents are claims.** Verify every checklist / spec / note (including your own) against the shipping code. On a doc-vs-code conflict, the code wins and the document is corrected *visibly* (dated correction, never a silent edit). Never settle a fact by majority vote among documents.
- **Enumerate every call site (`grep`) before trusting a scope claim**, and **trace flows across layers** (UI → onboarding/gating → iOS service → backend callable → external rail) — contradictions live at the seams, invisible if you audit one layer.
- **Run / build / test to verify — reading lies by omission.** Execute anything executable; leave a test as a tripwire so the finding can't silently regress.
- **Label every claim by verification status:** *verified-in-code* (cite file:line) · *asserted-by-others* (quarantine as their number) · *not-yet-checked* (say so out loud). Guards against confidence laundering.
- **Money-path is a HARD GATE.** Dwolla / Plaid / StoreKit / settlement / consequence-execution logic is NEVER changed autonomously — findings are staged as proposals; the founder converts them with an explicit approval. The agent never deploys, and never executes or simulates money movement.
- **Multi-session governance** (method doc §Multi-session governance): one writer per branch — second sessions use their own branch/worktree; no "founder-approved" language in commits without a quotable grant; schema migrations / money-path / deploys / copy holds hard-stop even under blanket grants; handoffs generated from `git status` and stamped with the as-of hash; every deploy stamps `backend/functions/DEPLOYED.md`; archives carry their commit hash; one founder overview per day.

## Project Overview

SwiftUI iOS app. iPhone-only, portrait, iOS 17+. Feature-complete, pre-launch QA phase.
Design system: TitheDesignSystem.swift (TitheColors, TitheTypography, TitheAnimation, TitheHaptics, plus radius/spacing/opacity tokens). Brand: NVA identity.

> Superseded 2026-09-02 by the redesign rules below; the prior block described the
> pre-redesign visual language — see register §M.

## Design System Rules (redesign, Sept 2026)

- Canonical layer: `Tithe/Design/TitheDesignSystem.swift`. `TitheColors.*` and
  `TitheTypography.*` only — never `Color(hex:)` or `.custom("…")` in Screens/, Views/,
  Components/. `.system(size:)` only for `Image(systemName:)`.
- `AppDesignSystem.swift` and `FocusHome.swift` are FROZEN. Do not add to them, do not
  reference them in new code. Their values were folded into `TitheColors` (see
  `_claude_code/02-TOKENS.md`).
- `.planning/audit-intake/DESIGN-TOKENS-CHEATSHEET.md` is STALE (it names Figtree + Inter).
  The type system is Neue Haas Grotesk Display Pro: `NeueHaasDisplay-Bold`,
  `NeueHaasDisplay-Mediu`, `NeueHaasDisplay-Roman`, plus `FuturaCyrillicBook` for
  tracked-caps micro labels only.
- Screens compose the primitives in `Tithe/Components/Redesign/` (TithePillButton,
  TitheFactCell, TitheHeroFigure, TitheMicroLabel, TitheGroundScreen, TitheStatementScreen,
  TitheDecisionScreen, TitheHoldButton, TitheTermsSheet). Do not hand-roll a button, a cell,
  or a sheet.
- No drop shadows anywhere. Elevation is surface tone, hairlines, spacing. Single sanctioned
  exception: the Shield panel.

> Superseded 2026-09-02 by the redesign rules below; the prior block described the
> pre-redesign visual language — see register §M.

## Brand Voice Rules (redesign, Sept 2026)

- Binding law: `design_handoff_tithe_app/design-law.md`. Read it before touching any string. *(2026-09-18: the founder replaced the law with a fourteen-section text, "Canonical working draft, last updated September 18, 2026". A tracked copy now lives at `.planning/design/design-law.md`; the prior text is `.planning/design/design-law-2026-08-superseded.md`. The new law moves screen-level and component-level rules out to specifications and tokens (its §14), so the rules in this file that the old law also carried (no middle dots, capsule buttons, no shadows, type and palette) stand here as the implementation specification. Where this file and the new law differ in vocabulary, see FD-115 before writing a string. The token document was replaced the same day (tracked copy `.planning/design/02-TOKENS.md`, prior text `.planning/design/02-TOKENS-2026-09-02-superseded.md`); it names tokens the code does not have yet, so until the migration plan runs, write code against the names that exist in `TitheDesignSystem.swift` and see FD-116.)*
- Member-facing copy is FINAL once it is in the copy register
  (`.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv`) with status `final`. The
  prototype is the register's first source, not its only one. A string the prototype does not
  carry is proposed with a P-number, in the register, before it reaches a live surface, and is
  final when the founder marks it so. Engineers and agents never write a member-facing string
  outside that path. Rewriting, shortening or regenerating a final string remains a founder
  decision. *(Amended 2026-09-15 under FD-67; the prior rule read "Copy in the prototypes is FINAL
  and founder-reviewed. Reproduce it verbatim.")*
- Vocabulary: Member (not user), Tithe (the value attached to attention, never the time
  period), Shielded, Reclaimed, Carried, Settled. "Window" is retired from member-facing
  copy — rewrite around time / start reclaiming / N left to reclaim / end early / reclaimed.
- Paths are always ordered Future → Fitness → Philanthropy, and are equal peers.
- Banned: failure, winning/losing, punishment, fines, streaks, discipline, guilt, "owed".
- **The three-question test (founder law, 2026-09-16, verbatim):** "Every piece of copy should
  pass one of three tests: Does this tell me where I am? Does this tell me what my current state
  is? Does this explain something I could not reasonably infer from the interface? If not, cut
  it." A line that only defines a concept the member already holds, or repeats a policy a previous
  screen already stated, fails. This test gates NEW copy at the proposal stage; existing `final`
  register strings it fails are raised as founder decisions, never cut by an engineer or an agent.
- **What the test does not reach (founder ruling, 2026-09-16, verbatim):** "onboarding, first
  touchpoints, and core brand language/slogans should not be critiqued under this rule." The test
  judges whether a line earns its place as information. Onboarding and the first screens exist to
  build a premise the member does not yet hold, and a slogan's job is to be repeated, so neither is
  measured by it. **The exemption is from CRITIQUE, not from truth.** A line inside an exempt
  surface that states something the code does not do is still a defect, and is raised as one (the
  Health footnote, D-5, sits in onboarding and is a false disclosure the founder already ruled
  against under D8).
- Voice law: acknowledge the act, never judge the person. "7,000 of 10,000 steps delivered."
  Never cheer, never scold. Completion is not celebrated over carrying.
- No em dashes in UI copy, no exclamation points, no emoji.
- **Bold IS the redesign's headline weight** (this reverses the old "no bold or semibold"
  rule): headlines and hero figures are NeueHaasDisplay-Bold with negative tracking. Italic
  is not used. Hierarchy is type size and weight first, then spacing.
- No middle-dot separators, and no punctuation-dense metadata strings. Separate concepts with
  layout.

> Superseded 2026-09-02 by the redesign rules below; the prior block described the
> pre-redesign visual language — see register §M.

## Animation Rules (redesign, Sept 2026)

- Durations 140–420ms, ease-out. No springs, no bounces, no infinite loops.
- Screen transitions: fade, or fade plus a short (≤10pt) upward rise. Never slide or push.
- Hold-to-confirm gestures run 900ms with a progress fill (step-away and destructive actions).
- The countdown on an active session ticks per second from persisted `startedAt`.
- No confetti, no celebration animation, no gamification. Completion is stated, not performed.
- Respect Reduce Motion: wrap imperative animation in `TitheAnimation.motion(_:reduceMotion:)`.

## Visual verification is a hard gate (redesign, Sept 2026)

The design linter proves token usage. It cannot prove the screen looks right, and the founder
judges pictures. So:

- Every rebuilt screen has a reference PNG (`_claude_code/reference/<nodeId>.png`, 402×874pt).
- A screen is DONE only when its simulator screenshot diffs against that reference under the
  threshold in `_claude_code/05-VISUAL-VERIFICATION.md` (< 1.0% differing pixels; < 2.0% for
  screens with photography). Record the number in the report.
- Never report a screen complete on the strength of a passing build, a passing lint, or your
  own description of the layout. Attach the diff number and the screenshot.
- If a reference PNG is missing, generate it with `_claude_code/tools/capture-references.mjs`
  before building the screen. Never build a screen you have not looked at.

## Do NOT — the specific mistakes that keep happening

1. Do not design from `DESIGN-TOKENS-CHEATSHEET.md` (Figtree/Inter — stale).
2. Do not pull values from `AppDesignSystem.swift` or `FocusHome.swift`. Frozen.
3. Do not use uppercase tracked labels on pill CTAs. CTA labels are sentence case,
   NeueHaasDisplay-Bold 17pt, tracking 0.02em, 58pt tall, fully rounded.
4. Do not square a button. Every button is a Capsule.
5. Do not add a drop shadow to gain separation. Change the surface tone.
6. Do not put a prominent CTA on an active-session screen. It is deliberately calm.
7. Do not celebrate. No confetti, no "Great job", no green success color, no red failure color.
   Acknowledgement is not celebration: every act is acknowledged at once and quietly (a mark
   lands, the type settles, a haptic confirms); silence after an act is a defect. *(Amended
   2026-09-15 under FD-67.)*
8. Do not fill an empty module with zeros or a placeholder. Empty modules disappear; Home gets
   shorter with less to show.
9. Do not merge the empty state and the unreadable state. They are different screens with
   different copy.
10. Do not flatten the type hierarchy to system sizes. Hero figures are 60–76pt; a screen with
    every line at 17pt is wrong even if it is on-token.
11. Do not reorder the paths. Future → Fitness → Philanthropy.
12. Do not show dollars for a Fitness obligation. Native units only (steps, calories, minutes,
    workouts).
13. Do not rewrite copy to fit a layout. Change the layout.
14. Do not skip the reference PNG.

## Agent Cadence — Tier 2 (Per-Session)

> The team's roles, one-goal statement, and handoff routes live in **`.planning/AGENT-ROSTER.md`** — who reports to whom, which channel (report, shared agent memory, `.planning/` doc), and the two dispatch rules (background + named; borrowed numbers stay labeled).

### Session Start
- Run `gsd:resume-work` to restore context.
- Dispatch `tithe-session-bridge` in the background at the same time — it diffs git state against `.planning/HANDOFF.json` to catch outside-session changes. Read its report before making claims about project state.

### After Code Changes
- Dispatch `swift-reviewer` after meaningful edit batches.
- Dispatch `a11y-architect` after any screen file edit.
- Dispatch `tithe-qa` in the background after a flow-affecting edit batch — keep working while it builds and drives the sim; read its report before commit. Ask it to consult its agent memory first (sim quirks, launch hooks, baselines live there).

### Before Commit
- Run `/requesting-code-review` for cross-cutting quality review.
- Dispatch `silent-failure-hunter` when service or model files changed.

### Before Design Decisions
- Invoke `anthropic-skills:ckmbrand` to validate UI/copy changes against brand rules.

### On Build Failure
- Use `swift-build-resolver` for Xcode build errors.
- Use `systematic-debugging` skill for hard bugs.

### Session End
- Run `gsd:pause-work` to write handoff files.

## Agent Cadence — Tier 3 (Campaigns)

### Weekly
- Run the `/tithe-audit` workflow — tokens, brand voice, accessibility, and silent failures scanned in parallel with every finding verified against code before it reaches the report. Replaces the separate ckm skill sweeps as the default; use `anthropic-skills:ckmdesign-system` / `ckmbrand` for deep dives on what the audit surfaces.
- Run `tithe-token-migration` for the compliance trend (it keeps score history in agent memory).

### Monthly
- Full accessibility audit: `a11y-architect` (all screens)
- Dead code cleanup: `refactor-cleaner`
- Test coverage analysis: `tdd-guide` + `pr-test-analyzer`

### Pre-Release
- Security review: `security-reviewer`
- Silent failure hunt: `silent-failure-hunter` (all services)
- Performance audit: `performance-optimizer`
- Launch readiness score: `tithe-launch-readiness` agent

### On-Demand
- `architect` — major feature additions
- `security-reviewer` — auth/payment changes
- `code-simplifier` — files exceeding 400 lines

## Agent Memory

`tithe-qa`, `tithe-launch-readiness`, and `tithe-token-migration` keep persistent memory under `.claude/agent-memory/` (project scope, committed). Ask them to consult memory before work and save learnings after. Treat memory files as institutional knowledge: review diffs to them like code.

## Intelligence Briefs

Canonical location: `tithe-intelligence-briefs/` with dated filenames (`YYYY-MM-DD-brief.md`). Updated 2026-09-02 per founder instruction — all briefs now save here. `.planning/intelligence/` is the prior location; do not write new briefs there.

## Parallel Work Rules

- Subagents run in the background by default — dispatch verification (`tithe-qa`, reviewers) early and keep working; collect reports before commit.
- Worktrees branch from the current `HEAD` (`worktree.baseRef: "head"` in settings), so isolated subagents see in-progress branch work, consistent with the one-writer-per-branch governance rule.
- Batch edits across many files (e.g. token migrations) go to a worktree-isolated subagent, not inline edits racing the main session.

## Publishing to takeyourtithe.com — STAGE ONLY (founder rule, 2026-07-30)

**Never publish the Webflow site without explicit founder consent for that specific publish.**
Stage every change (page copy, elements, assets, custom code) and hand the founder the
publish step. Blanket approval to "fix the site" is NOT approval to publish.

Why this rule exists — two publishes, two unforeseen side effects:
1. A publish took a staged **site-wide password-protection** setting live. Every page on
   takeyourtithe.com returned **HTTP 401** — while that domain was linked from the
   already-submitted YC application. The setting was not created by the publish, but the
   publish is what made it public. **Check Site settings → password protection before any
   publish**, since the Data API does not expose that flag.
2. Disabling that protection had no effect until a **further publish** — Webflow applies
   the setting at publish time, not at save time. Expect the same lag on any settings change.

Also learned the same night:
- Webflow **strips CSS comments** during minification. Verifying injected CSS by grepping
  for your own comment gives a false negative. Verify by **computed style on the rendered
  page**, never by searching the served HTML for a comment.
- The site is a **Webflow template** with pinned scroll-scrub sections driven by embedded
  `<script>` blocks and absolutely-positioned children. CSS overrides cannot safely un-jack
  it; treat motion changes as surgery, not a toggle.
- The Browser preview pane has returned **flat-blue screenshots that did not match the DOM**.
  Confirm layout claims by probing the live DOM (`elementFromPoint`, geometry, computed
  styles) before concluding a page is broken.

## Website work routes to the `tithe-website` agent (2026-07-30)

The website moved OFF Webflow to **Canva Sites** (founder decision, 2026-07-30). All website
work — Canva build, domain/DNS, site copy, imagery, `/join` waitlist, Webflow wind-down —
goes to the **`tithe-website`** agent so this main session stays on iOS app engineering and
UI/UX. Context: `.planning/WEBSITE-HANDOFF.md`.

**Do not do website work inline here.** If app work implies a site change (a legal URL moving,
say), surface it to the founder and route it.

⚠️ **Apex-only constraint:** `takeyourtithe.com/privacy` and `/terms` are linked from the app
(`LegalConsentView`, `PrivacyPolicyView`, `TermsOfServiceView`) and followed by App Review — the
new site must serve those exact slugs. Everything else (`/oauth` Plaid redirect, `/invite/{token}`,
apple-app-site-association) lives on **`app.takeyourtithe.com`**, a separate host, and is NOT
affected by a marketing-site migration.

## Skill routing

When the user's request matches an available skill, invoke it via the Skill tool. When in doubt, invoke the skill.

Key routing rules:
- Product ideas/brainstorming → invoke /office-hours
- Strategy/scope → invoke /plan-ceo-review
- Architecture → invoke /plan-eng-review
- Design system/plan review → invoke /design-consultation or /plan-design-review
- Full review pipeline → invoke /autoplan
- Bugs/errors → invoke /investigate
- QA/testing site behavior → invoke /qa or /qa-only
- Code review/diff check → invoke /review
- Visual polish → invoke /design-review
- Ship/deploy/PR → invoke /ship or /land-and-deploy
- Save progress → invoke /context-save
- Resume context → invoke /context-restore
- Author a backlog-ready spec/issue → invoke /spec

## Plan-first (founder standing rule, 2026-08-13)

**Every change gets a written plan before any code — updates and tweaks
included, not just features.** Invoke `/writing-plans`, save to
`.planning/plans/YYYY-MM-DD-<name>.md`, then execute with
`/subagent-driven-development`. The plan carries real code in every step, exact
file paths, the tests, and the mutants; "No Placeholders" is enforced.

Scope calibration — the rule is plan-first, not ceremony-first:
- **A one-line copy fix or constant change** still gets a plan, but it is a
  short one: the file, the old→new string, the pin that holds it, the mutant.
  Write it in the register entry or a small plan file, then execute.
- **Anything touching money, the session engine, consequences, or member data**
  gets a full plan with reconnaissance first (read the real symbols; never plan
  against assumed APIs — the Terms plan found three conflicts that way).
- **A founder ruling is not a plan.** Record the ruling in
  `.planning/SPEC-DELTA-REGISTER-2026-08-11.md`, then plan the work it implies.

**Gap Audit preface (founder standing rule, 2026-09-09).** Every plan opens with the
Gap Audit from `.planning/plans/_GAP-AUDIT-TEMPLATE.md`, filled in for the end-to-end flow the
plan touches: (1) the Gap Audit Checklist (happy-path gaps, error states, branch recovery paths),
(2) an interaction sequence diagram and a state machine for every async or multi-step gap, with
the recommended UX decision, (3) a state matrix, component hierarchy with tokens, and interaction
rules for every missing screen or state. Every claim cites code or a prototype node; diagrams are
mermaid and rendered; the audit is delivered to the founder with the plan before execution.

Plans live in `.planning/plans/`. The design program's plan
(`2026-08-12-design-implementation.md`) also carries the house verification
standard every lane inherits — gate lock, lane-private DerivedData, mutation
verification, floor arithmetic. Read it before writing a new plan.


<!-- Appended 2026-09-27 on the founder's instruction ("append the contents of CLAUDE.md.handoff to the repo's root CLAUDE.md"), verbatim from design_handoff_tithe_launch/CLAUDE.md.handoff. -->

# Tithe design handoff

Read this before touching any UI in this repo.

## What this folder is
`design_handoff_tithe_launch/` is the binding design specification for the Tithe iOS app at launch. It was produced screen by screen against this codebase's Screen Atlas (build 28). Every screen carries the atlas ID of the code path it replaces or adds.

## Reading order
1. `README.md`: overview, 139-screen inventory, design tokens, state model, known duplicates.
2. `Playbook.md`: the rules every screen follows (surface grammar, opacity floors, type scale, photography, copy).
3. `Design Rules.md`: vocabulary and composition law. Copy is governed; do not paraphrase.
4. `Findings.md`: behaviour items and open decisions per tree. Items under "Confirmed facts" are settled. Everything else needs an owner before it ships.
5. `screenshots/<board>/<atlas-id>.png`: one 2x PNG per screen. Look at the screenshot for the atlas ID you are implementing before writing code.
6. `boards/*.dc.html`: the live design boards. Open in a browser for pan and zoom, exact copy, and red-dot notes explaining changes from current code. `boards/atlas/` is what the code did before this spec; reference only.

## How to implement a screen
- Find its atlas ID in `README.md` → Screen inventory.
- Open `screenshots/<board>/<id>.png` and the matching board frame.
- Copy text verbatim from the board. Sizes, colours, opacities and spacing come from `README.md` → Design tokens.
- Apply the Playbook's surface grammar: glass blue only when the member acts; solid surface when Tithe reports; quiet tone to step away; type only for reflection; red accent only for the shield and its schedule.
- Check `Findings.md` for that tree before wiring behaviour; the drawn state may depend on a decision listed there.
- Reuse existing SwiftUI components where they exist; extend them to match rather than adding parallel ones.

## Non-negotiables
- Dark-only. No light theme.
- No hairlines, drop shadows, or middle-dot separators.
- One display number per screen. Nothing below 55% opacity on the dark ground.
- No zero-value destinations, invented averages, or cached values shown as live.
- Unreadable is never drawn as empty.
- Banned words: window, session (except as grammatical fallback), owed, unlock, streak, discipline, failure, punishment.

## Pricing
$9.99 monthly, $79.99 yearly. Yearly is the default selection on the paywall.
