# Prompt for Claude Code

Paste this as your first message after adding the folder to the repo.

---

The folder `design_handoff_tithe_launch/` is the binding design spec for Tithe at launch. Start by reading `design_handoff_tithe_launch/CLAUDE.md.handoff` and following its reading order (README → Playbook → Design Rules → Findings). Then append the contents of `CLAUDE.md.handoff` to the repo's root `CLAUDE.md` so the rules persist across sessions.

Once you have read them, produce a plan that:
1. Maps every atlas ID in README → Screen inventory to the existing Swift file(s) that render it today (or marks it as new).
2. Lists the Findings items that block each tree, so we can assign owners before implementation.
3. Proposes an implementation order: Home resolver and tab shell first, then the session loop (S1–S7, E-gates), then onboarding, then Schedule/Clarity, Settings, system surfaces, and universal states last.

Do not write UI code until I approve the plan. When you do, work one atlas ID at a time, open its screenshot before coding, copy text verbatim from the board, and use the design tokens in README. Ask before deviating from any Playbook rule.
