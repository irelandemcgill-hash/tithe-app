# Community tab placeholder for launch (2026-09-23)

Grant: register §T addendum 25, verbatim "Community with P-69 to P-72". Strings FINAL in the copy
register. Branch `staged/community-placeholder`, worktree `~/Tithe-staged-community`. Lands on the
founder's word after she sees the captures (standing rule).

## Gap Audit

| # | Flow step | What exists (cite) | Gap | Severity | Owner |
|---|---|---|---|---|---|
| G1 | Member taps the Community tab | `TitheApp.swift:700-712` mounts `RedesignCommunityTab`; in-shell it draws the editorial feed and fetches once per appearance (`RedesignCommunityTab.swift:31-33`) | Founder: hide the feed; draw P-69/P-70/P-71 | launch | this plan |
| G2 | Member taps "Bring someone." | No CTA today; `InviteLinkView` (V2, never mounted) shows a tokened link behind an invite cap | Open the iOS share sheet with P-72; no token, no cap, no callable | launch | this plan |
| G3 | Share sheet dismissed / cancelled | n/a | Nothing to persist; the tab is unchanged after | none | n/a |
| G4 | Fixture routes `-titheSeedTab commNormal/commQuiet` | draw the feed node for design parity (`isSeedMode`) | Unchanged: the design record stays; the LIVE route (`-titheTab commNormal`) shows the placeholder, which is what a member sees | none | recorded |
| G5 | VoiceOver | headline and sub are text; the pill carries its title | Share sheet is the system's own | none | n/a |

No async gap beyond the system share sheet (a modal the OS owns), so no sequence diagram or state
machine. State matrix for the tab: `placeholder` (in-shell, always) vs `feed` (seeded fixture only).

## Steps

1. `CommunityScreen.swift`: add `RedesignCommunityPlaceholder` (same `TitheTabSurface`, same header
   type: `homeTitleHeadline` + `statementInk`, sub `bodySmall` + `ink70`, the screen's own `Metrics`),
   a `TithePillButton(Copy.cta)` that presents a `UIActivityViewController` bridge with
   `[Copy.shareText]`. `Copy` carries P-69..P-72 with the P numbers in comments.
2. `RedesignCommunityTab.swift`: `inShellScreen()` returns the placeholder; `.task` loads the feed
   only in seed mode (the `await feedService.load()` text stays for the existing pin).
3. Tests in `RedesignTabsFlowPinTests.swift` (existing file): the four strings byte-verbatim; the
   in-shell arm names `RedesignCommunityPlaceholder`; the load is guarded on `isSeedMode`; the share
   text ends with the site. Mutants: swap a string, drop the guard, route the feed in-shell.
4. Captures, simulator iPhone 17, Debug, text size `large`: `-titheTab commNormal` (live route) at
   rest, and with the share sheet up. Fixture `commNormal`/`commQuiet` before/after `cmp` identical.
5. Focused test classes; flag sites 32; no gated file; no project-file edit.
