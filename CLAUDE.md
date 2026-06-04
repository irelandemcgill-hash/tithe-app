# Tithe iOS — Claude Code Instructions

> **Read `.planning/FOUNDER-FEEDBACK.md` first** — founder working preferences, corrections, and
> cadence learnings from prior sessions. Honor it alongside the rules below.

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
