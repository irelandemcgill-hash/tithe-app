# Source

Copied verbatim from the design handoff's prototype source, 2026-09-02, for Phase 2 batch 3
(Onboarding — signIn/permissions/appSelection):
`scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/assets/img/woman-lamb-ledge.png`

`screens/02-onboarding.md`'s `signIn` row: "Full-bleed photo `woman-lamb-ledge`" — the SAME
photo `fork` already uses (`forkGround-default.imageset`, Phase 2 batch 1). A separate imageset
rather than reusing `forkGround-default` directly: each screen's slot gets its own named asset
per the established convention (`auditNotedGround-default`'s own SOURCE.md notes the same
one-imageset-per-screen-slot rule), so a future founder swap of one slot's final photography
never silently changes another screen that happens to share the same placeholder image today.

This is NOT the founder's final photography selection for this slot — matching the prototype's
own placeholder is required to make the pixel diff meaningful (a placeholder-vs-placeholder
comparison), same rationale as `forkGround-default/SOURCE.md`. If the founder supplies different
final art for this slot, swap this file's contents and keep the name so no Swift changes are
needed.
