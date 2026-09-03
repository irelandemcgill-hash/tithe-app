# Source

Copied verbatim from the design handoff's prototype source, 2026-09-03, for Phase 5
(Home, 11 states):
`scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/assets/img/tennis-court.png`

This is the exact image `Tithe Tabs.dc.html`'s `isHome` block uses as the standard-variant
Act I photograph (`background-image:url(assets/img/tennis-court.png)`), and therefore the
exact image baked into `reference/homeFailure.png`, `obOutstanding.png`, `homeActive.png`,
`obDayTen.png`, `obVerified.png`, `homeEmpty.png`, and `homeUnreadable.png`. Registered as a
SEPARATE imageset from `homeIdleGround-default` (a different source photo, `bedroom-tithe.png`)
rather than reused under a shared name, so each Home-state variant's own asset reference stays
self-describing — same discipline `celebrationGround-default`'s own SOURCE.md established in
Phase 4. It is NOT the founder's final photography selection for this slot — matching it here
is required to make the pixel diff meaningful (a placeholder-vs-placeholder comparison), per
the same convention `homeIdleGround-default`'s own SOURCE.md documents. If the founder supplies
different final art for this slot, swap this file's contents and keep the name so no Swift
changes are needed.
