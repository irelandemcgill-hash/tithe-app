# Tithe iOS — Claude Code Instructions

> **Read `.planning/FOUNDER-FEEDBACK.md` first** — founder working preferences, corrections, and
> cadence learnings from prior sessions. Honor it alongside the rules below.
>
> **`.planning/STATUS.md` is the single source of truth for project state** — current build,
> deploy state, launch gates, and what's next. Read it to answer "where are we." The GSD phase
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

### Session Start
- Run `gsd:resume-work` to restore context.

### After Code Changes
- Dispatch `swift-reviewer` after meaningful edit batches.
- Dispatch `a11y-architect` after any screen file edit.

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
- Design system compliance sweep: `anthropic-skills:ckmdesign-system` + `anthropic-skills:ckmui-styling`
- Brand voice audit: `anthropic-skills:ckmbrand`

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
