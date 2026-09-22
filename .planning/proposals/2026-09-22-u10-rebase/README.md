# U-10 rebase captures (2026-09-22)

U-10 ("a pill can say it is working, not just look dead"; P-61 "Working" as a VoiceOver value)
ported from `staged/ux-audit-group-3` (`ec4e9ab6`, `0e990e9a`, `da064cc6`, `ef682b57`) onto the
lane at `16686fd8`, conflicts resolved by hand. Founder conversion: "proceed with all
recommended decisions" (register T addendum 21); independent review FD-138, approved after
fix round 1.

Both captures were taken against the rebased build, not copied from the source branch.

| Capture | Node and launch args | Simulator | Config | Text size | Fixture |
|---|---|---|---|---|---|
| `paywall-working.png` | `-titheScreen paywall -titheSeedPaywallPurchasing` | iPhone 17, `3B1D3859-0777-4F3F-AFF6-BEE14DA67F54` | Debug | large | `DebugScreenRouter` paywall fixture, both plans, trial eligible, `isPurchasing: true` |
| `linkChecking-working.png` | `-titheScreen linkChecking -titheSeedLinkChecking requesting` | iPhone 17, `3B1D3859-0777-4F3F-AFF6-BEE14DA67F54` | Debug | large | `DebugScreenRouter` linkChecking fixture, `isPrimaryEnabled: true`, `showsLater: false`, `isWorking: true` |

What to look at: the primary pill is drawn at full-strength skye (the same fill the enabled
"Annual" card and the commit-flow pills use), with the spinner in place of the label. It is not
the dimmed `enabled: false` look. Nothing new is drawn as text; P-61 "Working" is only the
accessibility value on `TithePillButton` while `isWorking` is true.
