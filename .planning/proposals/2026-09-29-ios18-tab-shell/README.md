# iOS 18.6: the drawn tab shell (2026-09-29)

Her word: "iOS 17 and 18: yes". The agent downloaded the iOS 18.6 simulator runtime (8.86 GB, universal; Apple does not offer the arm64-only build of 18.6) and created "Tithe iPhone 16 Pro iOS18".

**Tests on iOS 18.6 at lane `3d02e484`:** TabShellAccessibilityTests 13/13, HomeScreensPinTests 34/34, RedesignObligationFlowPinTests 21/21, FocusEnforcementTests 19/19 — 87 executed, 0 failures. These host the real `TitheTabShell`: the native bar hidden, the drawn bar's five items reachable by VoiceOver and no native button, the 58pt inset written on the tab controller and restored after a hiding screen.

**Pictures:** Home in the live shell (H10, text clears the bar) and two fixture routes (H2, H11). The `-titheSeedTab` route did not switch tabs on this fresh simulator, so Schedule, Clarity and Community were not captured on iOS 18; their pages sit on the same inset the tests pin.

**iOS 17:** not done. The Mac had 23.6 GB free after the iOS 18 runtime; the iOS 17 runtime is about 8 GB more. Waits on disk space (the agent's stray `tithe-lane-origmac/` folder, 5.4 GB, is the founder's to delete) and her go-ahead to proceed.

## iOS 17.5 (2026-09-30)

Her word: "Go ahead on iOS 17". The agent downloaded the iOS 17.5 simulator runtime (universal) and created "Tithe iPhone 15 Pro iOS17". **Tests on iOS 17.5 at lane `0fd091bc`:** TabShellAccessibilityTests 13/13, HomeScreensPinTests 35/35, RedesignObligationFlowPinTests 21/21, FocusEnforcementTests 19/19 — 88 executed, 0 failures. Pictures: `ios17-tab-shell.png` (Home in the live shell, H2 with the days-left line, H11); text read back by OCR confirms every label above the drawn bar. The earlier iOS 17 paragraph above is superseded. Disk after both runtimes: 10.1 GB free.
