# Tithe — Agent Roster

*Living reference for the Tithe specialist agents. Last updated 2026-07-06.*

Agents are **delegatable specialists** — you hand them a task via the Agent tool (`subagent_type`). They're only as good as the docs they read, so the **Content resources** column is your maintenance list: keep those current and every agent gets smarter automatically.

---

## Live — content & business team (`~/.claude/agents/`, available everywhere)

| Agent | What it does | Content resources it reads *(keep current)* |
|---|---|---|
| **tithe-cmo** | CMO — essays, strategy, brand voice, the 12-month plan | `~/Desktop/Tithe/strategy/` → `01_first_90_days`, `02_creative_brief`, `03_account_strategy`, `04_execution_doc` |
| **tithe-copywriter** | Short-form + product copy: UI strings, email, App Store, microcopy | `03` / `04` (voice) + `CopyBank.swift` |
| **tithe-social** | Instagram — grid, captions, cadence | `02_creative_brief`, `03`, `04` |
| **tithe-finance** | Pricing, unit economics, runway, fundraising (advisory only) | `04_execution_doc`, `.planning/DWOLLA-PRODUCTION-CHECKLIST.md` |
| **tithe-legal-compliance** | KYC/ACH, App Store policy, privacy/ToS prep (not a lawyer) | `.planning/DWOLLA-PRODUCTION-CHECKLIST.md` + Apple guidelines, Dwolla/Nacha |

## Live — engineering / ops auditors (`Tithe/.claude/agents/`, versioned with the repo)

| Agent | What it does | Reads from |
|---|---|---|
| **tithe-launch-readiness** | Go/no-go score: design-system compliance, a11y, tap targets | the codebase |
| **tithe-session-bridge** | Detects changes made outside Claude sessions | `.planning/HANDOFF.json` + git |
| **tithe-token-migration** | Flags hardcoded colors/fonts that should use tokens | codebase + `TitheDesignSystem.swift` |

## Live — specialist team (`Tithe/.claude/agents/`, added 2026-07-06, self-tested)

The builders/guardians that complete the eng+product side:

| Agent | What it does | Tool scope | Content resources it reads *(keep current)* |
|---|---|---|---|
| **tithe-ios-engineer** | Builds features in the house architecture (store→service→engine, tokens, CopyBank); owns accessibility as part of done; money surfaces visuals-only | Read, Edit, Write, Bash, Grep, Glob | `FOUNDER-FEEDBACK.md`, vision §3–5/§9, `TitheDesignSystem.swift`, `CopyBank.swift` |
| **tithe-payments-eng** | Money-rail guardian — reviews/traces/drafts with file:line evidence; every logic change FOUNDER-GATE; never executes money movement | Read, Grep, Glob, Bash *(analysis-only — no edit tools by design)* | `backend/functions/index.js`, `firestore.rules`, `PAYMENTS-NOTES.md`, `PRODUCTION-CUTOVER.md`, `DWOLLA-PRODUCTION-CHECKLIST.md`, `COUNSEL-HANDOFF.md` |
| **tithe-qa** | Sim + device QA: the 3 consequence paths, Live Activity/widget, DEBUG launch hooks; reports what the sim CANNOT prove | Read, Bash, Grep, Glob | `DEVICE_TEST_CHECKLIST.md`, the DEBUG hooks in code (re-greps before relying) |
| **tithe-product-designer** | UX/IA + the six signature moments; the bridge to Daniel (locked vs designer's-call vs founder); proposes only, writes no code | Read, Grep, Glob | vision §3/§4/§9, `06_brand_identity_spec`, `02_creative_brief`, voice §3/§III, `CopyBank.swift`, `TitheDesignSystem.swift`, `RedesignRootTabView.swift`, `research/CONSUMER-BEHAVIOR.md` |
| **tithe-growth** | Retention/activation/funnel/ASO inside brand law — growth by refusal; three deciding metrics; provenance-labeled evidence | Read, Grep, Glob, WebSearch, WebFetch | vision §7, all three `research/` docs, `04_execution_doc`, `01_first_90_days`, `02_creative_brief` |

**Deliberately not built:** a standalone **a11y** agent (`tithe-launch-readiness` audits it; `tithe-ios-engineer` owns the fixes) or a standalone **editor** (`tithe-cmo` owns essays). Honest overlap, not worth the duplication.

---

## Content-resources maintenance list
Update these and the content team stays sharp:
- `~/Desktop/Tithe/strategy/` — `01_first_90_days`, `02_creative_brief`, `03_account_strategy`, `04_execution_doc`, `06_brand_identity_spec`
- `Tithe/Tithe/Utilities/CopyBank.swift` — product copy
- `Tithe/.planning/DWOLLA-PRODUCTION-CHECKLIST.md` — finance / legal

## Agents vs skills (don't confuse them)
- **Agents** (this doc) = delegatable specialists you hand a task to.
- **tithe skills** (`voice-builder`, `newsletter-voice`, `post-writer`, `content-matrix`, `reels-scripting`, `hook-generator`, `niche-research`, `gemini-carousel`) = invokable content-generation **tools** that run in the main session.

## How to maintain this roster
- **Add an agent:** drop `<name>.md` in `~/.claude/agents/` (everywhere) or `Tithe/.claude/agents/` (versioned). Frontmatter (`name`, `description`, `tools`, `model`) + a system prompt grounded in the resources above.
- **Update an agent:** edit its file. Update this table when the team changes.
