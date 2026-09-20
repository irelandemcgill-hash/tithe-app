# UX audit fix wave 1 — D12/D13 disabled-state captures

Branch `fix/ux-audit-wave-1`, worktree
`/Users/irelandmcgill/Tithe/.claude/worktrees/agent-a0863c8266b051723`. Captured after D11, D12,
D13 landed (commits `97bbe9db`, `b6856c0b` predate this wave's D12; see the branch's own commit
list for the exact order — D12 landed at `97bbe9db`, D13 at `b18bba89`).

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
