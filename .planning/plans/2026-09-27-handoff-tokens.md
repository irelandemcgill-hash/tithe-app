# Handoff tokens (2026-09-27)

Grant: register §T addendum 27, verbatim "the new hex codes are accurate, update tokens accordingly". Source: `design_handoff_tithe_launch/README.md` → Design tokens. Branch `staged/handoff-tokens`, worktree `~/Tithe-staged-tokens`; lands on the founder's word after the pictures.

## Gap Audit (token level)

| # | Token today | Handoff | Change |
|---|---|---|---|
| 1 | `TitheColors.espressoDeep` `#1E1515` (95 sites), `espressoDeepest` `#151210`, `TitheDark.ground` `#1A1211` (22), `homeGround` `#241A16`, `tabBarStandard` `#18110E`, `sessionFrame` `#100B0A`, `TitheTabsTheme.ground/tabBarFill/tabBarFillOverPhoto`, `LaunchBackground` colourset, the shield card's literal | ground `#22160C` | one ground everywhere |
| 2 | `TitheColors.espresso` `#2A2025`, `espressoMid` `#2D2824`, `TitheDark.tile` `#241A18` (18), `TitheTabsTheme.cardFill` espresso `F1F1EB @0.07`, `tabActiveTileFill` (R10a: follows cardFill) | surface `#2E1F13` | cells, rows, sheets solid |
| 3 | `TitheTabsTheme` espresso ink `#F1F1EB` (16 roles) | ink `#F5F1EA` | matches `TitheDark.ink` |
| 4 | `TitheDark.hairline` ink 15% (16 sites), `TitheTabsTheme.hairline` 16% | none | alpha 0; call sites compile, draw nothing |
| 5 | none | glass fill/stroke, quiet tone, red, rouge | new `TitheDark.glassFill/glassStroke/glassStrokeWidth/quietTone/red/rougeText`, unused until the tree plans wire them |

Not changed: paper (light) values (dark-only is collision 6 in the launch plan); pre-redesign light tokens; the app icon's own `#2A1D1D`; component grammar (pill fills, strokes) which is per-screen work.

## Verification
Pins moved with the values: `TitheTabsThemeTests` (role table, R8 anchor, layouts, photo overrides, R10a tile RGB), `TithePrimitivesPinTests` (tab bar ground), `CoreLoopCopyTests` (shield card literal). Eight classes: 208 executed, 0 failed. Captures before/after under `.planning/proposals/2026-09-27-handoff-tokens/captures/`. Full suite and ship check at landing.
