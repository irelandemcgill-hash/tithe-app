# Community placeholder captures, 2026-09-23

All: simulator iPhone 17 (iOS 26.2), Debug, text size `large`, branch `staged/community-placeholder`.

- `live-community-placeholder.png`: the in-shell tab as a member sees it (launch args
  `-titheSeedSession sessionSetup -titheTab commNormal`, `TITHE_SESSION_PHASE=idle`: the seed only
  marks onboarding complete and selects the tab; the tab's own content is the shipped placeholder).
- `live-community-share-sheet.png`: after tapping "Bring someone." (the simulator lists only its
  own apps; a phone shows Messages, Mail, AirDrop and the rest).
- `fixture-commNormal-before/after.png`, `fixture-commQuiet-before/after.png`: the seeded design
  nodes, byte-identical before and after (`cmp`).
