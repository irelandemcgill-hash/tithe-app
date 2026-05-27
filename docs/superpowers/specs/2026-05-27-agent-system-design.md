# Agent System Design — Tithe iOS

**Date:** 2026-05-27
**Status:** Draft
**Author:** Ireland McGill + Claude

## Purpose

Define a three-tier agent and automation system that enforces design system compliance, brand voice consistency, accessibility standards, and code quality across the Tithe iOS codebase. The system eliminates manual review overhead, prevents cross-session regressions, and provides measurable launch readiness confidence.

## Project Context

- **Codebase:** 139 Swift files (43 screens, 24 services, 15 models, 3 components, 1 design system)
- **Tests:** 30 test files, 241 tests passing
- **Build system:** Xcode, SwiftUI, iOS 17+, iPhone-only portrait
- **Status:** Feature-complete (98%), pre-launch QA and polish phase
- **Brand:** NVA (Non-Verbal Agency) identity — Skye/Rouge/Cream/Espresso palette
- **GSD state:** 15 phases, 47/48 plans complete

## Architecture: Three-Tier Layered System

### Tier 1 — Instant Hooks (zero tokens, every edit)

Lightweight bash/regex checks in project-level `.claude/settings.json`. Run on every `Write` or `Edit` to Swift files. Block violations before they reach a commit. No agent dispatch, no token cost.

#### Hook: Design System Color Guard

- **Trigger:** PostToolUse on `Write|Edit` matching `*/Screens/*.swift`, `*/Views/*.swift`, `*/Components/*.swift`
- **Flags:** `Color(hex:` or `UIColor(red:` — all colors must route through `TitheColors.*`
- **Action:** Warning with suggested token replacement

#### Hook: Design System Font Guard

- **Trigger:** Same file scope as color guard
- **Flags:** `.custom("Cormorant Garamond"` (legacy font, not in bundle), `.custom("font"` (any hardcoded font name)
- **Allows:** `.system(size:` on `Image(systemName:)` for SF Symbol sizing
- **Flags:** `.system(size:` on `Text()` views — should use `TitheTypography.*`
- **Action:** Warning with suggested token replacement

#### Hook: Brand Voice Linter

- **Trigger:** PostToolUse on `Write|Edit` matching `*/Screens/*.swift`
- **Flags:**
  - Em dashes `—` (Unicode U+2014)
  - Exclamation points `!` in string literals
  - Emoji characters in string literals
  - `.bold()` or `.fontWeight(.bold)` or `.fontWeight(.semibold)` (italic is the only emphasis)
  - Motivational cliches: "Let's go", "Start your journey", "You got this", "Get started"
  - Urgency language: "hurry", "limited time", "don't miss", "last chance"
- **Action:** Warning with brand rule reference

#### Hook: Deprecated Token Detector

- **Trigger:** PostToolUse on `Write|Edit` matching `*.swift`
- **Flags:** Usage of any deprecated alias in new code:
  - `courtGreen` (use `skyeDeep`)
  - `forest` (use `skyeMid`)
  - `deepOlive` (use `espressoDeep`)
  - `chartreuse` (use `interactive` or `skye`)
  - `ink` (use `espresso`)
  - `charcoal` (use `espresso` with opacity)
  - `sage` (use `stone`)
  - `parchmentBorder` (use `parchment`)
  - `cognac` (use `rouge`)
- **Action:** Warning with canonical replacement

#### Hook: File Size Guard

- **Trigger:** PreToolUse on `Write` matching `*.swift`
- **Flags:** Files exceeding 800 lines
- **Action:** Block with suggestion to extract

---

### Tier 2 — Session Agents (per-session, strategic moments)

Full agents dispatched at natural workflow inflection points. Token cost justified by catching nuanced issues hooks cannot detect.

#### Session Start

| Agent/Skill | Purpose |
|-------------|---------|
| `gsd:resume-work` | Restore full context, surface checkpoints, route to next action |
| Context continuity check | Diff codebase against HANDOFF.json to catch changes made outside Claude sessions |

#### After Code Changes

| Agent | Purpose | Scope |
|-------|---------|-------|
| `swift-reviewer` | SwiftUI idioms, ARC memory, protocol design, concurrency patterns | After every meaningful edit batch |
| `a11y-architect` | VoiceOver labels, Dynamic Type, contrast, trait combinations, reading order | After any screen file edit |

#### Before Commit

| Agent/Skill | Purpose | Scope |
|-------------|---------|-------|
| `code-reviewer` (via `/requesting-code-review`) | Cross-cutting quality: error handling, naming, separation of concerns | Every commit |
| `silent-failure-hunter` | Swallowed errors, bad fallbacks, missing error propagation | On service/model file changes |

#### Before Design Decisions

| Skill | Purpose |
|-------|---------|
| `anthropic-skills:ckmbrand` | Validate proposed UI/copy changes against brand rules before they land |

#### On Failure

| Agent | Purpose | Trigger |
|-------|---------|---------|
| `swift-build-resolver` | Xcode build errors, SPM issues, signing problems | Build failure |
| `systematic-debugging` skill | Scientific method debugging with hypothesis tracking | Hard bugs |

#### Session End

| Skill | Purpose |
|-------|---------|
| `gsd:pause-work` | Write HANDOFF.json + .continue-here.md for next session |

---

### Tier 3 — Campaign Agents (periodic, full-scope)

Comprehensive sweeps on a defined schedule. Provide launch readiness confidence.

#### Weekly

| Campaign | Agents/Skills | Output |
|----------|--------------|--------|
| Design system compliance sweep | `anthropic-skills:ckmdesign-system` + `anthropic-skills:ckmui-styling` | Per-file report: hardcoded values, token drift, spacing inconsistencies |
| Brand voice audit | `anthropic-skills:ckmbrand` | All user-facing copy reviewed against voice rules |

#### Monthly

| Campaign | Agents | Output |
|----------|--------|--------|
| Full accessibility audit | `a11y-architect` (sweep all 43 screens) | WCAG 2.2 compliance report — missing labels, contrast failures, Dynamic Type breakage |
| Dead code cleanup | `refactor-cleaner` | Unused imports, orphaned files, deprecated alias usage |
| Test coverage analysis | `tdd-guide` + `pr-test-analyzer` | Coverage gaps, test quality, missing edge cases |

#### Pre-Release

| Campaign | Agents | Output |
|----------|--------|--------|
| Security review | `security-reviewer` | Keychain, StoreKit, ScreenTime API, Cloud Function auth |
| Silent failure hunt | `silent-failure-hunter` | All 24 services scanned for swallowed errors |
| Performance audit | `performance-optimizer` | SwiftUI render profiling, animation jank, memory leak candidates |
| Launch readiness score | Custom: `tithe-launch-readiness` | Aggregated dashboard: design system %, a11y %, test coverage %, brand voice %, security % |

---

## Gap Analysis — Custom Agents to Build

### Tier 1: Custom Hooks (bash scripts)

| Name | Purpose | Status |
|------|---------|--------|
| `tithe-design-linter` | PostToolUse hook enforcing design system token usage | To build |
| `tithe-voice-linter` | PostToolUse hook enforcing brand voice rules | To build |

### Tier 2: Custom Session Agent

| Name | Purpose | Status |
|------|---------|--------|
| `tithe-session-bridge` | On session start, diffs codebase against HANDOFF.json for external changes | To build |

### Tier 3: Custom Campaign Agents

| Name | Purpose | Status |
|------|---------|--------|
| `tithe-launch-readiness` | Orchestrates campaign agents, scores each dimension 0-100%, produces go/no-go report | To build |
| `tithe-token-migration` | Tracks remaining hardcoded values, reports progress toward 100% compliance | To build |

---

## Cadence Summary

| Frequency | What Runs |
|-----------|-----------|
| Every edit | Tier 1 hooks: design system guard, brand voice guard, deprecated token detector, file size guard |
| Every session start | `gsd:resume-work`, context continuity check |
| After meaningful changes | `swift-reviewer`, `a11y-architect` (on screen files) |
| Before design decisions | `anthropic-skills:ckmbrand` |
| Before every commit | `code-reviewer` (via `/requesting-code-review`), `silent-failure-hunter` (on service files) |
| Every session end | `gsd:pause-work` |
| Weekly | Design system compliance sweep, brand voice audit |
| Monthly | Full a11y audit, dead code cleanup, test coverage analysis |
| Pre-release | All campaign agents + launch readiness score |
| On-demand | `swift-build-resolver`, `systematic-debugging`, `security-reviewer`, `architect` |

---

## Existing Agent Inventory (Tithe-Relevant)

### Active — Use Every Session

| Agent | Role |
|-------|------|
| `swift-reviewer` | Swift/SwiftUI idioms, ARC, concurrency |
| `code-reviewer` | Cross-cutting quality |
| `a11y-architect` | Accessibility compliance |
| `silent-failure-hunter` | Error propagation |
| `swift-build-resolver` | Build failure resolution |

### Situational — Use When Triggered

| Agent | Trigger |
|-------|---------|
| `architect` | Major feature additions, module boundary decisions |
| `security-reviewer` | Auth/payment changes, pre-release |
| `performance-optimizer` | Slow-screen reports, pre-release |
| `refactor-cleaner` | Monthly cleanup, pre-release |
| `tdd-guide` | New features, bug fixes |
| `planner` | Complex feature planning |
| `code-simplifier` | Files exceeding 400 lines |
| `comment-analyzer` | Pre-release documentation pass |
| `type-design-analyzer` | Model refactors |
| `pr-test-analyzer` | Pre-merge review |
| `gsd-verifier` | End of each phase |
| `gsd-executor` | Multi-step phase execution |
| `gsd-integration-checker` | Post-integration work |

### Skills — Active

| Skill | Cadence |
|-------|---------|
| `gsd:resume-work` | Every session start |
| `gsd:pause-work` | Every session end |
| `gsd:progress` | Session start, check-ins |
| `requesting-code-review` | Before every commit |
| `verification-before-completion` | Before every task close |
| `brainstorming` | Before new features |
| `writing-plans` | Before complex features |
| `executing-plans` | During active development |
| `systematic-debugging` | On hard bugs |
| `test-driven-development` | Every feature/fix |
| `anthropic-skills:ckmbrand` | Weekly, before design decisions |
| `anthropic-skills:ckmdesign-system` | Weekly sweeps |
| `anthropic-skills:ckmui-styling` | Weekly sweeps |
| `anthropic-skills:ui-ux-pro-max` | Pre-launch UX review |

---

## Follow-Up Work

1. **Brand deep-dive:** Flesh out full brand language nuance beyond current rules. Feed richer rule set into hook keyword lists and Tier 3 brand audit criteria.
2. **Build Tier 1 hooks:** Implement the four PostToolUse hooks in Tithe project `.claude/settings.json`.
3. **Build custom agents:** `tithe-launch-readiness`, `tithe-token-migration`, `tithe-session-bridge`.
4. **Migrate remaining hardcoded values:** 8 `.custom("font"` calls, 20+ `.system(size:` calls across Screens/ still need token migration.
5. **Create project CLAUDE.md:** Tithe has no project-level CLAUDE.md — agent cadence rules and brand guardrails should live there.

---

## Brand Rules Reference (to be expanded)

Current enforceable rules from NVA brand identity:

### Copy
- No em dashes
- No exclamation points
- No emoji
- No motivational cliches ("Let's go", "Start your journey")
- No urgency language ("hurry", "limited time")
- No feature benefit bullets on any surface
- Ownership language over product language
- Declaration language over instruction language
- Headers are lowercase quiet convictions, not headlines

### Typography
- Italic is the only emphasis. No bold. No underline.
- Hierarchy via size, spacing, opacity — never weight.

### Animation
- Dissolve only. Never slide, push, or swipe.
- Duration ~400ms ease-in-out
- Text fade-ins: opacity only — no movement, no scale

### Design
- No filled pill/card buttons (CTAs are text links or slide gestures)
- No icon sets or illustrated UI states
- No loading spinners (transitions absorb wait states)
- No countdown timers or urgency indicators
- No confetti, celebration animations, or gamification
- No onboarding tooltips or coach marks

*Note: This section captures currently documented rules. A deeper brand language audit is planned as follow-up to surface additional nuance.*
