# Remove the manifesto from onboarding (2026-09-25)

Grant: register §T addendum 26, verbatim "remove these screens they are redundant in the onboarding flow" (five screenshots of the manifesto beats).

## Gap Audit

| # | Flow step | What exists (cite) | Gap | Owner |
|---|---|---|---|---|
| G1 | First launch after the splash | `OnboardingState.currentScreen = .manifesto` (`OnboardingState.swift:178`, D15) | open on `.thesis` | this plan |
| G2 | Account deletion resets onboarding | `reset()` sets `.manifesto` (`:619`) | reset to `.thesis` | this plan |
| G3 | Thesis Back | `previousScreen(.thesis)` is nil (`:809-810`) but `ThesisScreen` draws the chrome back arrow (`ThesisScreen.swift:35`) | arrow on the first screen does nothing: hide it | this plan |
| G4 | Relaunch mid-onboarding with a path picked | `init()` resumes at `.redirect` from the stored method | unchanged | none |
| G5 | Funnel telemetry | reach events key on the screen; the manifesto simply stops being reached | none | recorded |

No async step; no state machine changes beyond the entry point. `.manifesto` stays in the enum (rawValues frozen) and `ManifestoScreen` stays in code, unreached; `nextScreen(.manifesto)` still returns `.thesis`, so any stray path into it still exits forward. Imagery: the manifesto's photographs stay in the catalog (the thesis reuses the first one); removing unused imagery is a separate cleanup.

## Steps and verification

1. `currentScreen` and `reset()` → `.thesis`. 2. Thesis chrome `showBack: false`. 3. Pins in `OnboardingStoreTests`: first launch and post-reset open on `.thesis`; new `test_theColdOpenDrawsNoBackArrow` (mutant: drop `showBack: false`, caught). 4. Fifteen onboarding/chrome/linter classes: 206 executed, 0 failed. 5. Capture a fresh first launch. No string, no gated file, flag sites 32.
