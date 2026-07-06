# Fable Prompt — Build the 5 New Tithe Specialist Agents

**Target:** Claude Code, running Fable 5 · **Written:** 2026-07-06

A focused agent-authoring run. Fable authors five new specialist subagents (`tithe-ios-engineer`, `tithe-payments-eng`, `tithe-qa`, `tithe-product-designer`, `tithe-growth`), each grounded in Tithe's real architecture/constraints/voice, tool-scoped, self-tested, and committed (not pushed). See `.planning/AGENT-ROSTER.md` for the roster + gaps this fills.

> ⚠️ Agent-authoring only — not feature work. The only code Fable runs is a small self-test per agent. Start from inside `/Users/irelandmcgill/Tithe`.

---

## PASTE EVERYTHING BELOW THIS LINE INTO FABLE

Think carefully before starting. This is a focused agent-authoring task, not feature work.

You are Fable 5 in Claude Code on the Tithe iOS codebase. Mission: author FIVE new Tithe specialist subagents so the founder has a durable, high-quality team to delegate to. Each must be genuinely deep — grounded in Tithe's real architecture, constraints, and voice — not a generic "you are an expert" stub.

## NON-NEGOTIABLES
- This is agent-authoring ONLY. Do NOT build app features, change app logic, or touch the money path. The only code you run is a small SELF-TEST of each agent, which must be read-only or fully reverted.
- Each agent's system prompt MUST encode the standing rules relevant to its domain: money-path logic never changes without founder review; NEVER execute or simulate money movement; frozen enum rawValues (TitheMethod .future/.cause/.wellbeing); restraint-is-the-law (no gamification/bloat); brand voice (warm vs clear registers); SSN never persisted or logged; NEVER push or deploy.
- TOOL-SCOPE each agent to its job (frontmatter `tools:`). A reviewer/designer gets read tools; a builder gets edit tools. Do not give any agent more than it needs.
- Do NOT duplicate an existing agent (read them first). Do NOT create a standalone a11y or editor agent (folded into tithe-ios-engineer / tithe-cmo per AGENT-ROSTER.md).
- COMMIT the new agent files locally in one batch (use `git -C /Users/irelandmcgill/Tithe`); NEVER push.

## Context (read IN FULL first)
- The roster + gaps: /Users/irelandmcgill/Tithe/.planning/AGENT-ROSTER.md
- The vision + constraints: /Users/irelandmcgill/Tithe/.planning/TITHE-NORTH-STAR-VISION.md; how the founder works: ~/Desktop/Tithe/strategy/FOUNDER-FEEDBACK.md
- Brand voice: ~/Desktop/Tithe/strategy/03_account_strategy.md §3 + 04_execution_doc.md §III; design tokens: Tithe/Design/TitheDesignSystem.swift
- Existing agents — match their style, and do NOT duplicate: ~/.claude/agents/tithe-{cmo,copywriter,social,finance,legal-compliance}.md and Tithe/.claude/agents/tithe-{launch-readiness,session-bridge,token-migration}.md
- Agent file format: markdown with YAML frontmatter (`name`, `description`, `tools`, optionally `model`) + a system-prompt body.
- WHERE: write all five to **Tithe/.claude/agents/** (project-level, versioned with the repo, matching the existing eng agents).

## Build these five (each: grounded in the real code/docs, tool-scoped, standing-rules baked in)
1. **tithe-ios-engineer** — builds features in Tithe's conventions. Must know: the store→service→engine architecture, ObservableObject + SwiftData (NOT @Observable), ActivityKit/WidgetKit/Family Controls, design tokens (zero raw values in views), the frozen enums, and the money-path gate (reskin visuals only, never rewrite logic without review). Tools: Read, Edit, Write, Bash, Grep, Glob.
2. **tithe-payments-eng** — the money-rail guardian. Must know: Dwolla/Plaid/ACH/StoreKit, the $100 cap + per-user velocity limit + idempotency, KYC, and its prime directive — NEVER change money-path logic without founder review, NEVER execute or simulate money movement, SSN never logged. Tools: analysis-first (Read, Grep, Glob, Bash); it reviews and drafts, and any logic change is founder-gated.
3. **tithe-qa** — device + simulator QA for the 3 consequence paths, the Live Activity/widget, and the money flows. Must know what CANNOT be tested on a simulator (real money needs hardware), the DEBUG launch hooks (TITHE_SESSION_PHASE, TITHE_START_METHOD, etc.), and how to run build/test. Tools: Read, Bash, Grep, Glob.
4. **tithe-product-designer** — UX/IA and the consequence *moments*, grounded in the vision + restraint law + the 5-tab IA + the tokens; the bridge that translates Daniel's work into the flow. It PROPOSES; it does not write app code. Tools: Read, Grep, Glob.
5. **tithe-growth** — retention, funnel, activation, ASO. Must know: churn is the ballgame, the paywall / feel→think→belong→act sequence, and the brand's refusal of dark patterns, streaks, and win-backs. Tools: Read, Grep, Glob, WebSearch, WebFetch.

## Quality bar — each agent must
- open by reading its grounding docs (name the exact files in the system prompt) so it never works blind;
- carry the standing rules for its domain as explicit MUST / NEVER lines;
- be SELF-TESTED once on a small real task, then refined so it ships proven, not theoretical.

## Acceptance criteria
- [ ] 5 files in Tithe/.claude/agents/, each grounded, tool-scoped, standing-rules-encoded, self-tested.
- [ ] AGENT-ROSTER.md updated: move the five from "to build" to live.
- [ ] Committed locally in one batch; NOT pushed; zero app-feature/money changes (self-tests read-only or reverted).
- [ ] A short summary: each agent, its tool scope, and the self-test you ran.

## Stop conditions — pause and ask before:
- Any money-path change, any app feature work beyond agent-authoring + self-test, any push or deploy.
- Duplicating an existing agent, or creating an a11y/editor agent (folded).
- Giving any agent broader tools than its job needs.
