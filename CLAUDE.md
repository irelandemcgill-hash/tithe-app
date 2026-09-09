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

## Design System Rules

- ALL colors must use `TitheColors.*` tokens. Never use `Color(hex:)` in Screens/, Views/, Components/.
- ALL fonts must use `TitheTypography.*` tokens. Never use `.custom("fontName"` directly.
- `.system(size:)` is allowed ONLY for SF Symbol sizing on `Image(systemName:)`.
- Never use deprecated aliases: courtGreen, forest, deepOlive, chartreuse, ink, charcoal, sage, parchmentBorder, cognac. See TitheDesignSystem.swift for canonical replacements.

## Brand Voice Rules

- No em dashes. No exclamation points. No emoji in user-facing text.
- No bold or semibold emphasis. Italic is the only emphasis style. Hierarchy via size, spacing, opacity.
- No motivational cliches ("Let's go", "Start your journey", "You got this").
- No urgency language ("hurry", "limited time", "don't miss").
- Ownership language over product language ("Set your rate" not "Choose an amount").
- Headers are lowercase quiet convictions, not headlines.
- No feature benefit bullets on any surface.

## Animation Rules

- Screen transitions: dissolve only. Never slide, push, or swipe. ~400ms ease-in-out.
- Text fade-ins: opacity only. No movement, no scale.
- No loading spinners (transitions absorb wait states).
- No confetti, celebration animations, or gamification.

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
