# UX audit fix wave 1 — D12/D13 disabled-state captures

Branch `fix/ux-audit-wave-1`, worktree
`/Users/irelandmcgill/Tithe/.claude/worktrees/agent-a0863c8266b051723`. Captured at the branch's
final tip (all eleven items landed, commit `cb74222c`) — after D12 (`97bbe9db`), D11 (`e17b915a`,
corrected at `b740f2e2`), and D13 (`b18bba89`).

Per the plan's Global Constraints: "D12 / D13 change only disabled frames: capture those two
(paywall "Restore purchases" disabled; `linkChecking` while requesting) and label them for the
founder."

## Capture conditions

- Simulator: iPhone 17 Pro, UDID `E8ABAB3C-B453-4E75-99E2-B8084043B39E`
- Configuration: Debug
- Text size: 100% (default Dynamic Type, no override applied)
- Fixture: `DebugScreenRouter` (`-titheScreen <node>`), status bar overridden to 9:41 / full
  signal / charging 100%

## 1. `paywall-restore-disabled.png`

Launch args: `-titheScreen paywall -titheSeedPaywallStore retrying`

`ScreenFixtures.paywallStoreState(from:)` maps `retrying` to `isRetrying: true`, which in turn
sets `isRestoreEnabled: !isRetrying` = `false` — the store-unreachable, in-flight-retry state.
Both quiet-text controls ("Try again", "Restore purchases") are disabled here; "Restore
purchases" is the one D12 targets. Visible result: "Restore purchases" reads at the
`TitheOpacity.faint` (0.58) rung, visibly dimmer than the "Terms of Service" / "Privacy Policy"
row above it (both still enabled, `TitheOpacity.soft`, 0.66).

This required no code change beyond D12 itself — `-titheSeedPaywallStore retrying` and
`isRestoreEnabled` were both already wired (Hunt #9, landed before this wave); D12 only taught
the primitive to actually READ `\.isEnabled`.

## 2. `linkChecking-requesting-disabled.png`

Launch args: `-titheScreen linkChecking -titheSeedLinkChecking requesting`

`-titheSeedLinkChecking requesting` is a new, small, DEBUG-only capture aid added to
`DebugScreenRouter.swift`'s `.linkChecking` case in this same round (mirrors the existing
`-titheSeedPaywallStore` pattern exactly) — there was no existing fixture hook for
`LinkCheckingScreen`'s in-flight state, and none of D13's own tests needed one (they are
source-scan pins), so this exists purely to produce this capture. Absent, both `isPrimaryEnabled`
and `showsLater` default `true` (today's `linkChecking` reference capture is unaffected — verified
by the `cmp` table in the task report).

Visible result: "I'll do this later" stays in its ORIGINAL position under "Continue" (no layout
jump — D13) and reads dimmer than an enabled quiet link would (D12, cascading automatically since
both fixes touch the same primitive).

## Verification

Both screenshots show the intended effect: the two disabled controls are visibly distinguishable
from their enabled state, and nothing on either screen shifted position relative to its own
enabled-state capture (compare against `before/paywall.png` / a normal `linkChecking` capture —
both letters, layout, and every other element sit exactly where the enabled-state screenshot has
them; only the ink opacity of the disabled control changed).

## D11 correction (fix round, same branch)

The first D11 pass attached `.brightness(isPressed ? … : 0)` / `.offset(y: isPressed ? … : 0)`
unconditionally, and D15's hit-inset padding/contentShape chain unconditionally at zero — both
neutral-valued, but SwiftUI still routes an attached filter/shape modifier through an offscreen
compositing pass even at a no-op value. `cmp` against the `paywall` fixture caught a real (if
tiny — max channel delta 38/255, confined to ~6.4K pixels) anti-aliasing perturbation on
"Restore purchases," a control neither D11 nor D15 should have touched at rest. Fixed at
`b740f2e2`: both treatments are now their own `@ViewBuilder` branch, attaching NO modifier at
all unless active.

## Pixel-rule finding: the OS home-indicator strip

Byte-for-byte `cmp` between the base commit's captures and this branch's final captures shows a
non-zero diff on every one of the 8 fixtures (`fork`, `homeActive`, `commitPaths`, `commitReview`,
`commitUnlock`, `shieldConfirm`, `paywall`, `linkChecking`), always at the IDENTICAL bounding box
`(387, 2583)-(819, 2598)` — 432×15pt, centred on the screen's own horizontal centre (603pt of
1206pt), i.e. exactly where iOS draws the home-indicator bar. Confirmed as a system overlay, not
app content: masking that one strip out of every pair before diffing (`ImageChops.difference`
after painting both images' `y:2575-2605` black) yields a perfect match (`bbox=None`) on all 8.
Two same-build relaunches (no code change) are byte-identical outside AND inside that strip,
so this is the home indicator's own idle/fade animation state at the moment `simctl io
screenshot` fires — not app rendering nondeterminism. Isolation test: reverting
`AuditContentBlocks.swift`, `SessionExitScreens.swift`, and `PaywallScreen.swift` to the base
commit's exact content (via `git show`, no checkout) while every other item stayed at branch
tip still showed the identical strip-only diff on `paywall` — conclusive that no item in this
wave moves a content pixel on any required fixture.
