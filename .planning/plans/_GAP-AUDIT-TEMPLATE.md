# Gap Audit (required preface of every plan; founder standing rule, 2026-09-09)

Every plan written from 2026-09-09 onward opens with this audit, filled in for the flow the plan
touches, BEFORE its Global Constraints and tasks. The audit is delivered to the founder with the
plan (PDF or artifact), and its diagrams are rendered, not described. The founder's text below is
the role and the three steps, verbatim; the house rules that follow it say how the audit is grounded.

---

Role & Goal: You are a Principal UX & Systems Architect inspecting an app currently in active
development. Your goal is to audit our existing implementation against complete end-to-end user
flows, identify unbuilt/unknown gaps, and specify the exact screens and interaction models needed
to complete the experience.

Analyze the provided implementation against a complete end-to-end user experience. Identify any
missing or incomplete steps by auditing:

1. Happy Path Gaps: Are there missing transition screens, confirmation steps, or handoff moments?
2. Error States: What validation errors, empty states, or network failures lack dedicated UI
   screens/feedback?
3. Branch Recovery Paths: How does the user recover if they cancel, fail an action, or experience
   a session timeout? Are recovery paths explicitly designed?

Output a Gap Audit Checklist highlighting every unbuilt screen, missing state, or broken flow
transition.

Step 2: Model Complex Interaction Logic
For any identified gap involving asynchronous operations, background processing, or multi-step
logic:

1. Explain the recommended UX/UI design decisions to resolve the gap.
2. Generate a written interaction model and surface it to me, specifically an interaction sequence
   diagram and a state machine showing backend/system state changes alongside user UI actions.

Step 3: Component & State Specification
For every newly identified missing screen or state, specify the required UI deliverables to match
our design system:

1. State Matrix: Detail which UI components change state and what they transition to (e.g., idle,
   loading, error, success, disabled).
2. Component Hierarchy & Visual Tokens: Define the layout structure using original color,
   typography, and spacing tokens.
3. Interaction Rules: Document navigation triggers, animations, and edge-case behaviors.

---

## House rules for filling it in

- **Code is truth.** Every "exists" or "missing" claim in the checklist cites `file:line` under
  `Tithe/` or `backend/`, or names the prototype node (`Tithe Prototype.dc.html` / `Flow - *.dc.html`)
  that does or does not draw it. A gap with no citation is not yet audited; label it not-yet-checked.
- **Scope.** The audit covers the end-to-end flow the plan's screens belong to (entry, every exit,
  the return path), not only the screens the plan changes. Gaps outside the plan's scope are
  listed with an owner and carried to `FOUNDER-OPEN-DECISIONS.md` or the section's must-fix list;
  they do not silently widen the plan.
- **Diagrams** are `mermaid` fences (`sequenceDiagram` for the interaction sequence,
  `stateDiagram-v2` for the state machine, with the UI state and the system/backend state as
  separate lanes or composite states). They render in the PDF and in artifacts.
- **Tokens** are named from `Tithe/Design/TitheDesignSystem.swift` (`TitheColors`,
  `TitheTypography`, `TitheOpacity`, `TitheSpacing`, `TitheRadius`) and `02-TOKENS.md`; never raw
  hex or point values without the token beside them. Copy stays FINAL: a missing screen names its
  strings as PROPOSED for founder approval, never as settled.
- **Money path.** A gap that touches Dwolla/Plaid/StoreKit/settlement/consequence execution is
  specified but staged as a proposal (`.planning/proposals/`), never implemented in the plan.
- **Output shape.** Section 1 is a checklist table: `# · flow step · what exists (cite) · gap ·
  severity (blocks launch / degrades / polish) · owner`. Section 2 has one sequence diagram and
  one state machine per async or multi-step gap, plus the design decision in prose. Section 3 has
  the state matrix, hierarchy with tokens, and interaction rules per missing screen or state.
  Then the plan's normal header, Global Constraints, and tasks follow, and every gap the plan
  resolves maps to a task; every gap it does not resolve is listed under "Carried, not settled."
