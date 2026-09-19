# Launch critical path — 2026-09-18 → 2026-09-28

As of `4e4c564` (`redesign-2026-09`). No build, sim or test was run for this audit; gate result is borrowed from `fixwave-logs/ship-check.log` (2506 / 0, backend 104/104, Release clean) — *asserted-by-document*. Labels: **V** verified-in-code · **D** asserted-by-document (named) · **N** not-checked. Sibling memory: `tithe-token-migration` has none; `tithe-qa` is stale (506-test baseline, July) — neither used.

## 1. What ships if Release is cut today

| Fact | Status |
|---|---|
| `REDESIGN_ENABLED` is defined in exactly one configuration: project-level Debug (`project.pbxproj:3206`). No Release config, no xcconfig, no extension target defines it. | V |
| Release = pre-redesign UI over the current engine (witness, adoption, shield way out are in shared services). | V (`TitheApp.swift:584-588, 666-697` `#else` arms) |
| Flag sites: **33 `#if` in 3 files** — `HomeView.swift` 21, `TitheApp.swift` 9, `SessionSetupView.swift` 3. Flipping = add the condition to Release (one line) or delete 33 `#else` arms (C7), plus retiring the Release byte-identity pins in `TitheTests/Redesign*PinTests`. **CORRECTED 2026-09-19: 32 `#if` directives, not 33 — `TitheApp.swift` carries 8, not 9; the ninth was a prose mention at `TitheApp.swift:794`. `RedesignTabsFlowPinTests:57-58` already pinned 8 over comment-stripped source.** (Re-verified this close-out: `grep -c "#if REDESIGN_ENABLED" Tithe/TitheApp.swift` returns 9 over raw source, matching the stale count exactly — the ninth is the comment at `:794` reading "The `#if REDESIGN_ENABLED` branch"; `21 + 8 + 3 = 32`.) | V |
| **Correction to the brief:** a flagged Release build CAN link and buy. Outside DEBUG the container falls to `Screen9B_LinkAccounts()` and `Screen13_Paywall()` (`RedesignOnboardingContainerView.swift:143-146, 174-176`); `SeededLinkAccountsBridge` / `SeededPaywallBridge` are `#if DEBUG` (`LinkAccountsBridge.swift:44-60`, `PaywallBridge.swift:58-73`). The cost is two pre-redesign screens, not a dead end. **CONFIRMED BY READING this close-out** (`RedesignOnboardingContainerView.swift:144-146, 175-177`), re-verified rather than re-quoted — and **now STALE, dated 2026-09-19**: since the link v3 (`8957178`) and paywall v2 (`63e8232`) conversions landed the same day (register §T addendum 2), the container's non-DEBUG arms no longer fall to `Screen9B_LinkAccounts()` / `Screen13_Paywall()` at all — they render `liveLinkAccountsFlow` / `livePaywall` unconditionally (`:158-162`, `:187-191`), the redesign's own flows over the now-live bridges. The DEBUG-vs-live split this row described is still structurally correct (the seeded conformers are still `#if DEBUG`); only the non-DEBUG destination changed. | V |
| **Both forks: live linking cannot succeed on HEAD.** Release runs `.live` (`BankConnectionService.swift:88-92`); `createDwollaFundingSource` is a hard `return false` (`:412-415`); the shipped link screen gates advance on it and shows an error (`Screen9B_LinkAccounts.swift:543-555`; same at `SettingsView.swift:897, 927`). Only "I'll do this later" (`:493`) passes. Debug is `.mock`, so no sim or device pass has met this. `must-fix-before-c7.md:75-77` attributes the fix to backend cutover; that is wrong — the false is client-side. The fix is the link bridge v2 proposal (FD-26). | V |
| Both staged patches **no longer apply** to HEAD (`git apply --check` fails: `project.pbxproj`, container, container pin tests). STATUS gate 2 "applies clean" is stale. | V (dry run) |

Un-redesigned surfaces a member reaches under the flag (fork B):

| Surface | Evidence | Status |
|---|---|---|
| Profile/Settings tab (plan 9, 6 nodes, not started) | `TitheApp.swift:703-705` — no flag site | V |
| Link accounts (3 screens), Paywall | above | V |
| Session terms builder (FD-34 → FD-104) | `SessionSetupView.swift` shipped body | V |
| Starting-schedule intake quiz (FD-28) | `must-fix-before-c7.md` #8 | D |
| Revoked-member gate | `TitheApp.swift:814-823` | V |
| Fitness exit: repeat, discharged, charity, earn-back | `TitheApp.swift:884-893` | V |
| Consequence confirm fallback (cause `.owed`) | `TitheApp.swift:952-955` | V |
| Ledger unreadable state; schedule editor; audit check-in sheet (`:991`) | FD-42; no flag site | D / V |
| 26 nodes not on real state (7 habits fixture-only, 4 link, paywall, 6 settings, remainder) | STATUS "Feature state" | D |

## 2. External lead times

| Item | Repo shows | Repo cannot show |
|---|---|---|
| Plaid production | Env read at `backend/functions/index.js:98`; value lives in untracked `backend/functions/.env`; `DEPLOYED.md:32` stamps sandbox; `PRODUCTION-CUTOVER.md` says prod access "likely already granted — verify" (D) | Whether production + Transactions product is approved. **Founder: check dashboard 09-19.** |
| Dwolla | **Off the launch path.** Integration deleted (`index.js:1238-1240, 1297-1298`); no Dwolla callable among the 13 the app calls; rails are Plaid `witnessCheck` + member's own transfer. `DWOLLA-PRODUCTION-CHECKLIST.md` and cutover steps naming `DWOLLA_*` are stale. | — |
| Family Controls | Capability present in app + DeviceActivityMonitor + ShieldConfig + ShieldAction entitlements; Widgets has App Group only (V). Roadmap `:187` says approved #46 (D). | Per-bundle-ID distribution approval: `COUNSEL-PACK/03-APP-REVIEW-NOTES.md:150-153` records it **unconfirmed at the distribution-profile level**. Proven only by an App Store-signed archive. |
| StoreKit | Product IDs `SubscriptionService.swift:60-61` (V) | Created / attached / agreements in ASC — not checkable. |
| App Review | Counsel pack item 7: Guideline 3.2.1(viii) entity risk, counsel confirmation and possible Developer Relations inquiry **open** (`00-INDEX.md:206-208`) | Review duration. 09-28 can mean *submitted*, not *approved*. |
| Counsel open | 3.2.1(viii); Reg E / GLBA; privacy-policy sufficiency; file written responses; confirm policy/ToS text arrived (STATUS gate 6). Items 5-6 (Dwolla, Nacha) are moot under witness. | D |

## 3. PRE-SHIP-CHECKLIST (27 top-level + 3 sub-items unchecked)

| Group | Items | Owner | Parallel | Size |
|---|---|---|---|---|
| Backend parity (stamp, drift, rules scope, function list, hosting) | 5 | Eng reads, founder runs `firebase` | yes | hours |
| Colour schemes (Dashboard, FitnessExit, SessionComplete, Quiz4, new screens) | 5 | Eng + founder eye | yes; mostly moot under B | hours |
| iOS 17/18 tab tile | 1 | Founder (device/runtime) | yes | hours |
| Privacy label, Calendar + Health strings/denials | 3 | Founder (ASC) + eng | yes | a day |
| Account deletion on real account | 1 | Founder | after cutover | hours |
| `/terms`, `/privacy` 200 (both 200 today, checked by curl), matching effective dates | 3 | Founder / tithe-website | yes | hours |
| Real photography | 1 | Founder | blocks screenshots | unknown-external |
| Feature honesty (no undeliverable feature; every method functional; savings claim) | 3 | Eng | **fails today: Future cannot link (§1)** | days |
| Marketing surfaces x3 | 3 | Founder / website agent | yes | a day |
| Three peers | 3 | Eng | yes | hours |
| Taste | 2 | Founder | at device walk | hours |

## 4. Launch-blocking defects

| ID | State |
|---|---|
| Live link always fails (§1) | Open, V, both forks, money-path proposal |
| F-26 / Leg A2 | Fixed in logic; **never on hardware**; FD-121(b) re-shield-after-paid-exit decided only there |
| F-27 | Closed in code, not reproduced |
| F-18 / FD-103 | Open: disabled Start gives no reason; device-only branch |
| F-23 / FD-108 | Open and widened (third door): Fitness session without Health |
| F-25 / FD-111 | Ruled, plan unwritten: no start from Home for 60 min |
| F-8 | Open (`RedesignScheduleRowMapping.swift:28`): afternoon block labelled "Mornings" (B only) |
| F-5 / FD-27 | Open: Investments selectable, ruled hidden |
| F-14, F-12, F-16, F-20 | Fixed in source, not re-walked on hardware |
| must-fix 21, 22 | Open, mainline: wellbeing refresh race; lapsed reads outstanding |
| FD-121(c) | Open: 59 s window strips a new session's shield; extension file, proposal |

## 5. Founder decisions

| BLOCKS-SUBMISSION | Why |
|---|---|
| FD-121(a) | Shield line promises a free / existing exit; false twice (`ShieldCopy.swift:93`) |
| FD-26 + FD-27 conversion | Future path cannot link; Investments offered |
| D-B2 | Schedule editor takes a method and amount nothing reads; reaches Release |
| FD-103, FD-108 | Silent dead end; unverifiable Fitness obligation |
| FD-29 (B only) | Restore control, Guideline 3.1.1 |
| FD-53, P-23 (B only) | "AUGUST" literal in September; "right now" over a weekly figure |
| Paywall bridge conversion (B only) | Else paywall is pre-redesign |
| D-B3, FD-120(i) earn-back resume, FD-40 | N — read before 09-21; possible trap / silent money failure |

CAN-SHIP: FD-1 to FD-13, FD-24, FD-25, FD-28, FD-30, FD-35 to FD-52 (excl. above), FD-54 to FD-99, FD-104 to FD-106, FD-109, FD-110, FD-112, FD-114 to FD-116, FD-118, FD-120 (a)-(h),(j)-(l), all P-items except P-23.

## 6. Critical path

| Date | Fork A (Release as built) | Fork B-reduced (flag on, named shipped fallbacks) | Founder |
|---|---|---|---|
| 09-19 | Founder lifts embargo in writing; Plaid dashboard check; rule FD-121(a), D-B2 | Same rulings; freeze new design asks until submission | **yes** |
| 09-20 | Eng rebases link bridge v2 (shipped-screen half) | Rebase both bridges + FD-29 control | |
| 09-21 | Founder converts link proposal | Converts both | **yes** |
| 09-22 | FD-103/108 reason line + Health ask; D-B2 removal | Same + F-8, FD-53, P-23; flag into Release, pins retired | |
| 09-23 | App Store-signed archive (proves entitlements); photography due | Same | **yes** |
| 09-24 | Hardware: Leg A2 + Release walk, live Plaid | Same, plus full flagged walk | **yes** |
| 09-25 | Fix wave | Fix wave (9/17 pass produced 23 asks in one day) | |
| 09-26 | Cutover deploy; account-deletion walk | Same | **yes** |
| 09-27 | ASC: label, screenshots, subscriptions, review notes | Same | **yes** |
| 09-28 | Submit | Submit | **yes** |

**Statement.** Fork A can make a 09-28 *submission* with about a day of slack, and only if the founder lifts the embargo. Fork B as the embargo defines it (every screen redesigned) cannot: plan 9, FD-104, FD-111, FD-36, the revoked gate and 12 must-fix items exceed ten days before any device rework. B-reduced is possible with zero slack if cut: plan 9 (ship `SettingsView`), FD-104/110/111 redesigns, FD-89 to FD-99, 7 fixture-only habits nodes, FD-36 draws, and a founder freeze on new asks.

**Off the critical path.** Token migration (in flight; working tree dirty in `TitheDesignSystem.swift`): finish Phase A/B only if zero-pixel and done by 09-20; **defer C1-C5** — four founder picture gates compete with the six founder days above. FD-111 Home plan: **reduce** to one start control on `homeSoon`; defer the rework.
