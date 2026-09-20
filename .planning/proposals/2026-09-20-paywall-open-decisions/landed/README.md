# Landed captures — notice first, P-58a/P-59a FINAL

Branch `land/paywall-notice-first-p58a`, commit `8effe895`, built from `882e56dd` (this
branch's base, which already carries the one-product fix, `cd15dc8f`/`882e56d`). Founder
ruling, verbatim: "notice first, P-58a P-59a, convert one-product paywall"
(`.planning/SPEC-DELTA-REGISTER-2026-08-11.md` §T addendum 15).

Simulator iPhone 17 Pro (`E8ABAB3C-B453-4E75-99E2-B8084043B39E`), Debug configuration
(`~/Library/Developer/Xcode/DerivedData/tithe-proposals`), **text size 100%**
(`xcrun simctl ui <sim> content_size` reports `large` — iOS's own name for the default,
unscaled category), fixture data (`-titheScreen paywall`, `ScreenFixtures`' fixed prices
$79.99/$9.99 — never a real StoreKit product or App Store sandbox session). Status bar
overridden to 9:41 / full signal / charging (house convention). All five files looked at
directly (not inferred from a passing build or test) before this report was written.

| File | State | Launch args | Shows |
|---|---|---|---|
| `landed-eligible.png` | both products, eligible | `-titheScreen paywall` | FINAL headline/CTA unchanged: "Fourteen days, then you decide." / "Start the trial", two cards, "Fourteen days free..." disclosure. |
| `landed-no-trial.png` | both products, not eligible | `-titheScreen paywall -titheSeedPaywallTrial ineligible` | P-58a/P-59a: "Choose your plan." / "Subscribe", two cards, P-55 compliance-only disclosure (no "Fourteen days free"). |
| `landed-one-product-no-trial.png` | one product loaded, not eligible | `-titheScreen paywall -titheSeedPaywallStore monthlyOnly -titheSeedPaywallTrial ineligible` | P-58a/P-59a, ONE card (Monthly — selection moved off the default-preselected Annual automatically), its own disclosure, pill live (not dimmed). |
| `landed-unreachable.png` | store unreachable | `-titheScreen paywall -titheSeedPaywallStore unavailable -titheSeedPaywallTrial ineligible` | Notice-first order: headline (FINAL, unchanged — eligibility is UNKNOWN with no products loaded, not "no"), then "The App Store can't be reached..." notice, then "Try again", then the Terms/Privacy row. Pill dimmed (`isPrimaryEnabled` false). |
| `base-eligible.png` | proof artifact, not one of the four required captures | `-titheScreen paywall`, built from `882e56dd` (this branch's base, unmodified) in a throwaway worktree | **`cmp` against `landed-eligible.png`: exit 0, byte-identical.** Proves the notice-first reorder and the P-58a/P-59a gate change nothing about the eligible/default path — `storeNotice` draws nothing when `productsAvailable`, and `headlineText`/`ctaText` both `guard productsAvailable, !isEligibleForTrial else { return Copy.headline/.cta }`. |

## cmp result

```
$ cmp base-eligible.png landed-eligible.png
$ echo $?
0
```
