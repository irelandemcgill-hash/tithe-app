# TITHE — Claude Code Engineering Operating System
**Implementation plan and engineering handoff**  
**Date:** October 11, 2026  
**Status:** Proposed architecture — discovery and implementation require repository verification  
**Primary audience:** Claude Code lead orchestrator, iOS engineers, reviewers, founder

> **North Star:** Product decisions persist. Plans reflect reality. Agents work within scope. Nothing is considered complete without evidence.

## 0. Instructions to Claude Code: read this first

You are being asked to **audit, propose, and incrementally implement a safer engineering workflow**, not to autonomously refactor Tithe. Treat this document as an **implementation brief, not evidence that anything described already exists**.

**Your first response must:**
1. Identify the actual repository root, launch lane, active branches/worktrees, installed Claude Code version, and present agent/plugin/hook/tooling configuration. Do not assume historical names or paths are accurate.
2. Inventory existing decision logs, plans, specs, design sources, tests, and release procedures without modifying them.
3. Produce a concise **Current State & Gap Report** with concrete file paths and command output for claims.
4. Identify contradictions, missing evidence, and changes that require founder approval.
5. Propose a phased implementation diff and the first smallest prototype, then stop for approval before making any consequential modifications.

**Do not:** silently rewrite product decisions, merge branches, delete worktrees, expand product scope, alter financial/Screen Time behavior, enable features, migrate schema, or claim QA passed without running it.

Use multiple-choice decision cards for founder questions. If facts can be established by repository inspection or tooling, investigate rather than asking. Ask only for decisions that genuinely need founder authority.

---

## 1. Executive outcome

Replace fragmented conversational engineering with a **durable, auditable, multi-agent operating system**:
- One authoritative set of **locked decisions, product contract, active plan, task ledger, source registry, and design references**.
- One **lead orchestrator** that validates context and coordinates specialized agents.
- **Independent review** of implementation, functional behavior, visual fidelity, and release safety.
- A version-controlled **Tithe Control Center plugin** that uses Claude Code Mods for visibility and interactions, with skills/hooks/CI for the actual workflow and enforceable gates.
- Founder input collected through **compact, multiple-choice approval cards** and stored as durable approval artifacts.
- Minimal task-scoped edits, verified against acceptance criteria, with evidence attached before closure.

### What success means
A brand-new Claude session can: locate current authority; identify the active task and its branch; restate relevant decisions accurately; show conflicts instead of guessing; make a scoped change; capture the actual UI; run relevant tests; obtain independent sign-off; and leave the plan current for the next session.

## 2. Observed problems to solve, in priority order

| Priority | Failure mode | System response |
|---|---|---|
| 1 | Locked decisions lost at compaction, session restart, interruptions, or in subagents | Canonical decision register, task context packet, conflict detection, approval-only supersession |
| 2 | Plan does not reflect changing work | Transactional task state updates, checkpoints, reconciliation on session start/end |
| 3 | Old and competing sources steer work | Source registry with authority, freshness, archival and conflict policy |
| 4 | Compiling UI differs from approved frames | Deterministic simulator screenshots + Figma comparison + human/agent design review |
| 5 | Shared component edits regress other screens | Dependency manifest, affected-screen screenshot matrix, design tokens, targeted tests |
| 6 | Unrequested edits and abstractions | Explicit allowed scope, diff guard, exceptions only by approval |
| 7 | Repeated error loops / wrong-timed questions | Retry budgets, structured escalation, multiple-choice decision cards, durable checkpoints |

**Shared root cause of 1–3:** no maintained single source of truth consumed by every session and reviewer.

## 3. Authority, provenance, and conflict policy

### Authority hierarchy
1. Current **explicitly approved founder rulings**, with IDs, timestamps, and provenance.
2. The current approved **product contract**, launch scope, and safety invariants.
3. Approved **technical specifications and version-pinned design frames**.
4. Current **task plans** (authority to do work, not to change product policy).
5. Code, tests, and runtime evidence (evidence of *actual* behavior; not permission to redefine *desired* behavior).
6. Draft proposals and working notes.
7. Archived documents, abandoned TODOs, historic chats and obsolete prompts.

A newer chat instruction **does not automatically supersede** a locked decision. A contradiction generates a decision card: **Maintain / Supersede with specified new decision / Request brief / Defer**. Until resolved, keep the relevant behavior unchanged.

### Required decision record schema
Each ruling must include: `id`, `title`, `domain`, `decision_text`, `status` (`proposed|approved|deferred|superseded|rejected`), `approved_by`, `approved_at`, `provenance`, `scope`, `implementation_status`, `supersedes`, `dependencies`, and `evidence_links`. Source-of-truth updates should be transactional and git-reviewed. Approval identity must be recorded from an explicit founder action, not inferred from an agent-generated statement.

### Required uncertainty labels
Every externally facing engineering claim is marked **VERIFIED**, **INFERRED**, **PROPOSED**, or **UNKNOWN**. Code paths, tool output, design versions, tests and screenshots must be cited. No invented line numbers, nonexistent tests, fake screenshots, or unsupported claims of completion.

### Initial migration rule
Inventory existing approvals first. Import each with provenance. If conflicting or ambiguous, mark **pending reconciliation**; do not auto-select the newest wording or assume prior assistant recommendations are founder approvals. Preserve historical originals and note which source was superseded.

## 4. Canonical repository structure (proposed; adapt after audit)

```text
CLAUDE.md                         # concise boot instructions + authoritative file pointers
.claude/
  agents/
    orchestrator.md
    context-guardian.md
    ios-implementer.md
    design-qa.md
    code-reviewer.md
    test-engineer.md
    release-manager.md
  skills/
    start-task/SKILL.md
    reconcile-plan/SKILL.md
    request-approval/SKILL.md
    review-screen/SKILL.md
    close-task/SKILL.md
  hooks/                          # deterministic guards, backed by CI
  plugins/tithe-control-center/  # or a separate versioned plugin repo
    .claude-plugin/plugin.json
    hooks/hooks.json
    hooks/register.js
    tests/
docs/operating-system/
  product-contract.md
  decisions.yaml
  source-registry.yaml
  release-scope.yaml
  active-plan.yaml
  task-ledger.yaml
  screen-manifest.yaml
  design-tokens.md
  approvals/pending/
  approvals/resolved/
  evidence/TASK-ID/
  archives/
tests/visual-baselines/
tests/regression/
```

**Keep `CLAUDE.md` short.** Its job is bootstrap, precedence rules, mandatory preflight, and pointers. Do not duplicate entire policy documents into multiple always-loaded prompts.

### File ownership
- **Founder-approved decisions:** founder approval required to change semantics.
- **Task ledger/active plan:** orchestrator updates state as work transitions; changes are validated.
- **Source registry:** Context Guardian proposes updates; owner reviews any authority changes.
- **Screen manifest and design tokens:** Design QA/design owner validates references and baseline changes.
- **Test evidence:** produced by actual tools; reviewers sign off.
- **Archive:** old records remain searchable but cannot silently become active authority.

## 5. Specialized agent architecture

| Agent | Duties | Permissions / boundaries | Completion output |
|---|---|---|---|
| **Lead Orchestrator** | Preflight, task slicing, context packets, dependencies, assign reviewers, reconcile ledger, founder questions | No autonomous founder rulings or release; no unreviewed implementation sign-off | Current task and next actions; up-to-date plan |
| **Context Guardian** | Read authority and provenance; detect stale docs, contradictions, missing relevant rulings | Default read-only; cannot modify locked decisions | Context validation and conflicts |
| **iOS Implementer** | Minimal scoped Swift/UI/backend integration work; add tests | Explicit authorized paths; cannot approve its own work | Diff, commands run, implementation report |
| **Design QA** | Retrieve approved frame IDs; capture actual simulator states; compare hierarchy/tokens/pixels and accessibility | Read-only evaluation; cannot quietly update baselines | Image comparison and discrepancies |
| **Code Reviewer** | Review diffs, security, shared components, concurrency, identity, Screen Time and Money impacts | Independently reviews implementation; not same agent as implementer | Findings and severity, approval/reject |
| **Test Engineer** | Unit/integration/feature tests, permission and restart cases, regression matrix | Tests must be executed to claim passing | Logs, coverage, repro steps |
| **Release Manager** | Release-scope reconciliation, flags, App Store metadata, reviewer flows, merge readiness | No merge/release without required checks and founder approval | Release-candidate gate report |

Not all agents run on every task. Typical UI task: Context Guardian → Implementer → Design QA + Reviewer/Test Engineer → Orchestrator. High-risk finance/shield task: explicit founder specification → Implementer → independent specialist reviews + device tests → founder release approval.

**Isolation:** Only one owner writes to a given task area at a time; concurrent subagents use independent worktrees or read-only review. Subagents must get the same **task context packet**: decision IDs, task ID, branch, allowed paths, acceptance tests, approved design ref, prohibited changes, evidence policy, and plan version. They cannot assume parent chat context was transferred accurately.

## 6. Standard task state machine

`PROPOSED → READY → IN_PROGRESS → IN_REVIEW → VERIFIED → DONE`

Side states: `BLOCKED`, `PAUSED`, `CANCELED`, `DEFERRED`, `REOPENED`.

**Transitions require evidence:**
- `READY`: source checked; decisions known; exact scope and acceptance criteria approved.
- `IN_PROGRESS`: owner and branch/worktree recorded.
- `IN_REVIEW`: diff available, relevant tests attempted, screenshots where UI touched.
- `VERIFIED`: independent reviews and required tests complete.
- `DONE`: ledger + active plan reconciled; evidence linked; merge status accurately recorded.

On interruption, checkpoint current work and update status before switching tasks. Session startup compares git status, branch, last task version, and ledger, and flags disagreement. Never treat a stale plan item as current merely because it appears in old instructions.

## 7. Founder approval protocol — mandatory UX

**Every question requiring founder judgment must appear as an independently readable, consistently formatted artifact**, plus an interactive multiple-choice interface when the environment supports it.

**Card minimum fields:**
- Decision ID + short title
- One-sentence question
- What changes / why it matters
- Affected screens, modules, and release risk
- 2–4 mutually exclusive options labeled A/B/C/D
- **Recommended** option and concise tradeoff
- `Brief me`, `Hold`, or `Defer` if appropriate
- Explicit question whether choosing this approves implementation, policy only, or further investigation
- Relevant source paths, tests, and evidence

**Interaction rules:**
- Use single-select for exclusive choices, checkboxes only for independent choices.
- Never rely on free-text answers for a multiple-choice decision; include optional `Other` with a short free-text field when necessary.
- Bundle only genuinely related decisions; never combine unrelated approvals.
- If an answer exists in approved records, do not ask again.
- Record explicit selected answer, approver, time, and provenance before status becomes `approved`.
- `Brief me` means no implementation approval; provide a one-page referenced brief.
- Use Markdown files as a universal fallback when Mods UI does not render.

**Example:** `M-024: When are standing Money terms reconfirmed? A Every session / B When terms change (recommended, subject to required authorization) / C Existing launch behavior / D Brief me`. The actual result must not be registered until founder chooses.

## 8. Tithe Control Center: plugin and Mods architecture

### Important design decision
Mods are **an interface and event-extension layer**, **not the source of truth**. Durable files and tests remain correct when Mods are disabled, unsupported, or unavailable. Anthropic documentation: https://code.claude.com/docs/en/plugins/mods/overview

### Planned modules (build in order)

**M1 — Decision Guardian (first).** Surface relevant locks, warn on contradictions, require explicit supersession artifact. Implement deterministic validation outside the model; Mod displays conflicts. Fail safe without modifying policy.

**M2 — Live Plan Manager (first).** Compact visible status for branch, task, agent, blockers, pending approvals, verification. Durable ledger update on task transition. In UI-less sessions, provide text output and commands.

**M3 — Founder Decision Desk (next).** Interactive multiple-choice cards; write signed-off decision artifact only after valid explicit selection; preserve a human-readable Markdown copy. No accidental auto-approval.

**M4 — Visual QA Gate (next).** Show pending/passed/failed visual states and open generated screenshot/diff artifacts. Simulator/Figma/test tools do actual validation.

**M5 — Scope & Regression Guard.** Compare tracked diff to task manifest; flag unexpected paths and affected shared-component screens; enforce check in CI.

**M6 — Session Health Monitor.** Detect repeated attempts, runaway tool use, missing task-state updates; request checkpoint/blocker report instead of looping.

### Implementation safeguards
- Verify installed Claude Code version and supported Mod APIs; terminal Mods require a compatible version (documentation currently lists v2.1.287+).
- Inspect active plugins before adding duplicate functionality (`/diff` and other built-ins may already help).
- Review each Mod's event handlers, tool approvals, permissions and secret access; use `claude plugin validate` before running, and a dedicated test session (`claude --plugin-dir ...`) where supported.
- Avoid Mods that automatically approve, rewrite sensitive user prompts, or bypass policy hooks.
- Mods are not sandboxed; protect secrets and production credentials; review and pin third-party dependencies.
- Establish disable/rollback procedure; CI checks must work without Mods.
- UI panels may not render in VS Code chat, headless, or cloud contexts; tool guards and plain text fallback must still work.

## 9. Visual QA system — no compile-only sign-offs

### Required screen manifest fields
`screen_id`, `flow`, `design_frame_url_or_id`, `design_revision`, `device_profile`, `fixture_state`, `affected_components`, `theme`, `dynamic_type`, `accessibility_states`, `snapshot_test_ids`, `qa_owner`.

### For every UI change
1. Resolve approved Figma frame **and exact revision**; record source.
2. Capture deterministic simulator screenshot(s) from actual implemented build on specified device/OS and fixture state.
3. Diff actual vs approved frame; automated pixel diff highlights changes, never replaces visual judgment.
4. Design QA reviews layout, spacing, typography, hierarchy, colors, crop, accessibility, interaction and all relevant loading/empty/error states.
5. For shared components, expand test matrix to every dependent screen; do not automatically accept new visual baselines.
6. File annotated failures with severity and screenshot evidence; fix and rerun.
7. Mark visual QA complete only after independent reviewer signs off.

**Hard gate:** compiling, running previews, or viewing only SwiftUI source is insufficient. If actual screenshot capture cannot run, status is **UNVERIFIED** and the blocker must be reported—not silently waived.

## 10. Scope, quality and safety invariants

### Scope controls
Every task specifies allowed and forbidden paths, behavioral scope, and expected diff. Unexpected edits trigger review. Refactoring, abstractions, token changes, and new dependencies require separate justification/approval. Do not rewrite existing correct behavior for style alone.

### Engineering review
Use automated lint/static analysis, relevant tests, impacted-module review, and **independent reviewer**. Require additional review for Screen Time permissions, shield lifecycle, concurrent scheduled sessions, financial commitment tracking, Plaid verification, Every.org callbacks, HealthKit, subscriptions, sign-in/out and account switching.

### Financial and enforcement invariants to check (not claims of implementation)
- Tithe does **not** initiate, transmit, or hold a bank transfer under the intended self-transfer model.
- Never represent an unverified transfer as completed.
- Avoid duplicate obligations, settlements or consequences on relaunch or foreground.
- Preserve active protections appropriately across extensions, schedule transitions, termination, and recovery, without trapping members without essential communications or recovery access.
- Never treat a kill switch as blanket permission to erase existing obligations or to lock out recovery.
- High-risk behavior, schema changes, and feature enablement require explicit founder authorization and engineering validation.

## 11. CI, hooks, review gates

| Trigger | Required checks | Responsible layer |
|---|---|---|
| Session start | Current authority, branch, worktree, active task reconciliation | Skill + Context Guardian |
| Task proposal | Decision conflicts, explicit scope, acceptance tests | Orchestrator + registry validator |
| Before edit | Authorized paths, protected modules, forbidden operations | Tool guards/hooks; hard gate in CI |
| After edit | Targeted lint, static checks, task diff review | Scripts/hooks |
| PR opened | Decision IDs, task ID, tests, affected screen list | CI / review bot |
| UI changed | Real screenshot(s), frame comparison, review | Visual QA + CI artifacts |
| Shared component changed | Impact map + expanded regression matrix | Test Engineer + CI |
| Pre-merge | Independent reviewer, P0/P1 status, approvals, test evidence | Branch protection / human review |
| Release candidate | E2E, permissions, subscription, recovery, App Review, scope | Release Manager + founder |

Prefer deterministic validators as CI requirements rather than relying only on model judgment or Mod UI. Hooks may provide early feedback, but enforce critical constraints in a separate runner.

## 12. Session failure handling

- 2 repeated identical failures: stop repeating; isolate cause, inspect logs and assumptions, change strategy.
- 3 attempts without meaningful progress: generate blocker artifact with attempts, outputs, suspected causes, options and owner. Ask founder only if a true founder choice remains.
- Before compaction / session end: write durable progress summary, git state, files changed, tests run, next step and ledger updates.
- On restart: verify state rather than trusting summary. New session has access to source registry and approval artifacts.
- On handoff: next agent receives a task packet with exact refs and the known uncertainties.

## 13. Release lane boundaries

**Launch branch/lane:** approved release features and safety/quality fixes only.  
**Tithe Control Center prototype:** separate branch/worktree, no behavior changes to production app until reviewed.  
**Main:** merge only after agreed release-candidate gates, not merely after screens compile.  
**Stale checkouts/worktrees:** audit uniqueness and uncommitted state before removal. Never delete the two preserved worktrees holding unlanded work without separate explicit approval.

Feature gates and App Review notes must match the submitted build. Post-launch features do not belong in the release lane merely because a subagent found a TODO.

## 14. Phased execution with exit criteria

### Phase 0 — Read-only discovery
**Deliverables:** current-state inventory, source graph, Claude capabilities report, branch/worktree status, gaps, and risk assessment.  
**Exit:** founder confirms source-of-truth architecture and first prototype scope. No unapproved modifications.

### Phase 1 — Authority and durable planning
Build decision register, source registry, active plan, task ledger, provenance validator, short bootstrap file, and Context Guardian. Import rulings with manual reconciliation.  
**Exit:** fresh-session test finds correct locks; contradictory input creates a conflict; completed task is not reintroduced.

### Phase 2 — Mod prototype + founder decisions
Implement minimal Decision Guardian / Live Plan Manager interfaces and multiple-choice artifact generator. Prefer one plugin; test UI fallback in unsupported environments.  
**Exit:** explicit selected ruling persists across session restart, without automatic supersession or accidental approval.

### Phase 3 — Independent engineering and visual verification
Activate implementer, reviewer, Design QA, Test Engineer; scope manifest, screenshot harness, component impact map and baseline review.  
**Exit:** deliberately wrong but compiling UI fails, unauthorized edits are caught, shared-component regression detected.

### Phase 4 — CI release gates and operational resilience
Add independently enforced checks, retry/blocker process, release manager, metrics, security review, dry runs, rollback.  
**Exit:** end-to-end dry run: task intake → approved change → implementation → independent visual/code/functional reviews → ledger update → safe PR readiness.

### Phase 5 — Controlled adoption
Pilot on 2–3 bounded tasks (one copy-only, one visual UI, one shared-component change), collect baseline and post-pilot metrics, adjust before rollout.  
**Exit:** measurable reduction in stale plan tasks, unreviewed screenshots, out-of-scope diffs and repeated manual corrections.

**Ordering constraint:** Do not build a complex UI Mod before solving authoritative data and update rules.

## 15. Acceptance tests — must be demonstrated with evidence

1. Start new session: current decisions and task are loaded correctly.
2. Simulate context compaction: durable progress survives; no invented rulings.
3. Send instruction conflicting with a lock: approval card appears; no silent override.
4. Subagent receives same current policy/task packet; cites correct decision ID.
5. Mark task done, restart: task remains done and exits active plan.
6. Change priorities mid-task: previous task is checkpointed and plan updated.
7. Present outdated doc: registry marks it superseded; agent refuses to treat it as current.
8. Compile a screen intentionally misaligned with frame: visual QA fails.
9. Edit shared component: all dependent screens are identified and tested.
10. Attempt out-of-scope edit: guard flags/blocking gate catches it.
11. Repeat identical failing command: escalation produces blocker report; no runaway retry loop.
12. Ask founder question: multiple-choice card + persisted artifact; `Brief me` does not authorize work.
13. Fail or skip a test: cannot report VERIFIED.
14. Disable Mods: canonical context, CLI fallback, and CI protections still work.
15. Attempt merge missing approval/test evidence: independent gate rejects it.

## 16. Reporting and metrics

Weekly lightweight scorecard:
- % consequential changes linked to valid approval ID (target: 100%).
- % changed UI screens with actual screenshots and independent visual review (target: 100%).
- Stale active tasks after completion (target: 0).
- Unauthorized behavior changes merged (target: 0).
- Reopened defects and regressions per PR (trend downward).
- Founder clarification requests per task (reduce while preserving necessary decisions).
- Mean attempts to resolve common build/test failure (reduce; do not optimize by hiding failures).

Report actual numerator/denominator, not fabricated success percentages.

## 17. Founder authority and non-negotiable stop conditions

**Founder approval required for:** financial commitment rules, transfer/verification semantics, permission/shield/recovery policy, schema migrations, identity and account deletion behavior, new product scope, feature flags, marketing claims, release merge/sign-off.

**Stop immediately and request a decision** if: sources conflict materially; a task changes real consequences; the design reference is ambiguous; required recovery is missing; safety/security/compliance boundaries change; or there is evidence of data loss or unverified financial settlement.

**Do not ask** when the agent can discover a fact, run a test, inspect a file, or safely handle an ordinary implementation detail within approved scope.

## 18. Required first handoff back to founder

Deliver **one clearly formatted artifact** with sections:
1. Executive assessment: current workflow and principal gaps.
2. Verified inventory: actual repo paths, versions, plugin/agent/hook configuration, branching, design sources.
3. Proposed authority graph and migrations, with conflicts flagged.
4. First prototype implementation plan, exact files and non-goals.
5. Risk table and safeguards.
6. A test plan proving persistence, scope guard, and visual QA.
7. **Founder Decision Cards**, each multiple-choice with recommendation; no open-ended wall of questions.
8. What can be done automatically versus what requires permission.

After presenting the report, **do not autonomously execute gated changes** until the respective decisions are approved. Be proactive with read-only discovery and low-risk verification work.

---

## Appendix A — Minimal task contract template

```yaml
task_id: TOS-000
status: proposed
objective: ""
source_decision_ids: []
source_registry_version: ""
branch_or_worktree: ""
owner_agent: ""
allowed_paths: []
forbidden_paths: []
acceptance_criteria: []
required_reviewers: []
required_tests: []
design_frame_ids: []
shared_component_impacts: []
founder_approval_required: false
approval_reference: null
evidence: []
blockers: []
next_step: ""
```

## Appendix B — Decision artifact template

```markdown
# Decision [ID] — [title]
Status: PENDING | APPROVED | DEFERRED | SUPERSEDED
Domain: [Product / Money / Fitness / Philanthropy / UI / Release]
Affected: [screens / files / flows]
Source evidence: [explicit links or paths]

**Question:** [one question]
**Why now:** [one paragraph]

- A. [choice, tradeoff]
- B. [choice, tradeoff] **RECOMMENDED**
- C. [choice, tradeoff]
- D. Brief me first / Hold, if applicable

**Consequences:** [user impact, engineering impact, risk]
**Approval scope:** policy only / implementation / release
**Founder selection:** [record only after explicit action]
**Approved by / timestamp / provenance:** [populate after validation]
```

## Appendix C — Useful official references

- Claude Code Mods overview: https://code.claude.com/docs/en/plugins/mods/overview
- Claude Code create a Mod: https://code.claude.com/docs/en/plugins/mods/getting-started
- Claude Code plugin documentation index: https://code.claude.com/docs/llms.txt

**Verification note:** Re-check API signatures and current documentation against the locally installed Claude Code version before implementing any Mod. Do not copy sample code into a production plugin without tests and permission review.
