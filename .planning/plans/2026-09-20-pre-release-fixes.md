# Pre-release fixes inside the freeze — the defects that need no founder word

> **For agentic workers:** REQUIRED SUB-SKILL: `superpowers:subagent-driven-development`. Eight tasks.
> Read `CLAUDE.md` and `.planning/ENGINEERING-METHOD.md` first. **This plan writes no new
> member-facing string and touches no digest-pinned file.**

**Written** 2026-09-20 against `1c2344c` (`redesign-2026-09`, clean tree). Every `file:line` below was
opened at that hash by the planner; where the source audits drifted, the correction is dated and
visible in **§ Corrections to the source audits**.

**Founder's session goal, verbatim:** "using superpowers and all best practices, get Tithe launch ready
against the benchmark of being #1 in is app store category". Submission 2026-09-28.

**Governing rulings:** `SPEC-DELTA-REGISTER-2026-08-11.md` §T (B-reduced; **freeze: no new design
asks**), §T addendum 6 (app-wide text ceiling `.large`, so **no large-text work in this plan**),
addendum 13 (work order). `FOUNDER-OPEN-DECISIONS.md` FD-127, FD-128.

**Sources:** `.planning/audits/2026-09-20-silent-failure-hunt.md` (26 findings),
`.planning/audits/2026-09-20-launch-readiness-score.md` (65/100), FD-127, FD-128.

---

# Section 1 — Gap Audit Checklist

Scope: the member's **Release** route, end to end — first launch → sign-in → onboarding → paywall →
session → obligation → settle — plus the two non-member gates the submission passes through (the
privacy manifests Apple reads at upload, and the Firestore rules the first sign-in writes against).

| # | Flow step | What exists (cited) | Gap | Severity | Owner |
|---|---|---|---|---|---|
| G1 | **Upload gate** — the app's privacy manifest | `Tithe/PrivacyInfo.xcprivacy` exists and declares `NSPrivacyAccessedAPICategoryUserDefaults` with `CA92.1` + `1C8F.1` (`:5-16`) and seven collected data types (`:17-105`) | **The file is a resource of the WRONG TARGET.** Its `PBXBuildFile` `E713050001000002` sits in Resources phase `D36819CAF753DAB7FEC48E62`, which is **`ShieldActionExtension`**'s, not the app's `FFF00003` (`Tithe.xcodeproj/project.pbxproj:418, 2320-2323`). Proof in the built product: `DerivedData/tithe-redesign-p3/Build/Products/Debug-iphonesimulator/Tithe.app/PrivacyInfo.xcprivacy` **does not exist**, while `…/Tithe.app/PlugIns/ShieldActionExtension.appex/PrivacyInfo.xcprivacy` **is the app's manifest**. Neither audit saw this | **blocks launch** | Task 1 |
| G2 | Upload gate — File Timestamp reason | `ImageryService.enforceCacheCap` reads `.contentModificationDateKey` (`Tithe/Services/ImageryService.swift:442, 447, 449`) over files in the app's own cache directory | No `NSPrivacyAccessedAPICategoryFileTimestamp` entry anywhere. ITMS-91053 (FD-127(1)) | blocks launch | Task 1 |
| G3 | Upload gate — extension App Group reason | `DeviceActivityMonitorExtension/PrivacyInfo.xcprivacy:14` and `ShieldConfigExtension/PrivacyInfo.xcprivacy:14` declare `CA92.1` only; both read/write the shared suite (`DeviceActivityMonitorExtension.swift`, `ShieldConfigurationProvider.swift`) | `1C8F.1` missing on both (FD-127(2)) | blocks launch | Task 1 |
| G4 | Upload gate — the other three shipping targets | Six native targets ship: `Tithe`, `TitheWidgets`, `TitheWatch`, `DeviceActivityMonitorExtension`, `ShieldConfigExtension`, `ShieldActionExtension` (`project.pbxproj`, `PRODUCT_NAME` sweep) | `TitheWidgets`, `TitheWatch` and `ShieldActionExtension` have **no manifest of their own** on disk. `TitheWidgets/TitheWidgetsBundle.swift:142` and `ShieldActionExtension/ShieldActionExtension.swift:33` both use `UserDefaults(suiteName:)` | blocks launch | Task 1 |
| G5 | Upload gate — no tripwire | `TitheTests/RedesignFlagPinTests.swift:155` ties the HealthKit entitlement to the linked framework (landed `e3d2b8f`) | Nothing ties a target's *required-reason API use* to its *manifest*, and nothing asserts each shipping target's manifest is in **its own** Resources phase. G1 survived because of that | degrades | Task 1 |
| G6 | **First interactive screen** — sign-in error | `RedesignOnboardingContainerView.swift:92-118` renders `SignInScreen` and calls `authService.startSignInWithApple()` (`:108`). It reads **neither** `authService.errorMessage` **nor** `isLoading` (both `@Published`, `AuthService.swift:32-33`). The shipped `SignInView.swift:51-59` draws the error, `:64-71` the loading overlay, `:75-79` the VoiceOver announcement | **No Apple Account, or a token-exchange failure, and the member taps forever with nothing on screen.** Hunt #6 | **blocks launch** | Task 2 |
| G7 | Sign-in — cancel | `AuthService.memberMessage(for:)` (`:142-159`) returns `nil` for `ASAuthorizationError.canceled` (`:148-150`); `didCompleteWithError` assigns that `nil` (`:136`) | None — cancel is already silent by construction. **Task 2 must preserve it** and pin it | verified | Task 2 |
| G8 | Sign-in — loading | `signInToFirebase` sets `isLoading = true` / `defer { isLoading = false }` (`AuthService.swift:175-176`); `deleteAccount` does the same (`:250-251`) | `isLoading` is **only** true during the Firebase leg, never during the Apple sheet. The redesign must not promise otherwise | degrades | Task 2 |
| G9 | Sign-in — stale error | Nothing clears `errorMessage` on a retry | A second tap after a failure shows the old line until a new one replaces it. Out of scope: it needs an `AuthService` write | polish | Carried |
| G10 | **Paywall** — store unreachable | `PaywallScreen.swift:68-98` draws headline, plans, footnote, CTA. `RedesignPaywallFlowModel.state.productsAvailable` exists (`:16`) and disables the pill (`:54-56`). The screen itself has **no** unreachable state | **CTA dim with no reason and no retry.** Both older paywalls draw notice + retry: `Screen13_Paywall.swift:223-240`, `PaywallView.swift:209-227`. Hunt #9 | **blocks launch** | Task 3 |
| G11 | Paywall — the footnote lies | `PaywallScreen.footnote` (`:113-117`) composes `priceLabel(for:)` (`:107-110`), which falls back to `plan.fallbackPrice` when `products` is empty | With no products the screen states "$79.99 a year, renewing until you cancel" as if live. House rule: **draw nothing** | blocks launch | Task 3 |
| G12 | Paywall — retry seam | `PaywallBridge` has `prepare`, `purchase`, `restore` (`PaywallBridge.swift:45-56`). `PaywallLiveBridge.prepare` already calls `service.setup()` when `products.isEmpty` (`:34-36`) | No products-only refresh. A new **bridge** method is needed; **no new `SubscriptionService` symbol** | degrades | Task 3 |
| G13 | Paywall — 3.1.2 legal links | `PaywallScreen` draws price/period/renewal (`:113-117`) and restore (`:126-131`). No Terms or Privacy link; the shipped precedent is `PaywallView.swift:95, 100` | Needs a founder word (FD-128(c)). **Not this plan** | blocks launch | **Proposal 1** |
| G14 | **Philanthropy terminal** — a settled gift reads as pending | `RedesignExitChain.consequenceNodeApplies` routes `(.cause, .completed)` to `ConsequenceConfirmScreen` (`RedesignExitChain.swift:99-104`), whose eyebrow is "Transfer pending" and sub "Tithe is watching for it." (`ConsequenceScreens.swift:281-282`) | **A gift already given is announced as an outstanding transfer.** Hunt #17 | **blocks launch** | Task 4 |
| G15 | Fulfil screen — transfer words on a charity obligation | `RedesignFulfillFlow` (`:29-69`) hands every record to `FulfillScreen`, which draws "Move it into your savings." / "From … Into …" / "I've made the transfer" / "Tithe checks once each time you open it…" (`ObligationScreens.swift:478-486`) and `RedesignObligationMapping.fulfillRows` (`:96-103`) | For a `.cause` record every one of those is false. The shipped Home already branches (`HomeView.swift:1103`, `:1393-1395`) using `CopyBank.Obligation.giveCTA` (`CopyBank.swift:1876`) and `giveInstruction` (`:1865`). Hunt #20 | blocks launch | Task 4 |
| G16 | Fulfil screen — "Confirm on my word" on a gift | `RedesignObligationMapping.attestVisible(capability:windowHasPassed:)` (`:138-142`) takes no method; `RedesignFulfillFlow.attestVisible` (`:81-93`) calls it for every record | **One tap closes a gift no charity received.** The *mapping* half is unpinned and ours; the *policy* half (`ObligationPolicy.swift:176-177`) is digest-pinned. Hunt #1 | **blocks launch** (UI half) | Task 4 + **Proposal 2** |
| G17 | No charity set → a witness sentence | `SettlementService.settle` returns `.failed("Could not open donation flow")` when `donationService.selectedCharity` is nil (`SettlementService.swift:358-370`); `HomeView.applyObligationResult` maps `.failed` → `CopyBank.Obligation.checkFailedNotice` "Couldn't check just now." (`:1455-1456`) | **Nothing was checked, and there is no route to the picker** — which exists at `SettingsView.swift:1005-1006` (`Screen9C_CharityPicker(settingsMode: true)`). Hunt #18 | blocks launch | Task 4 |
| G18 | **Habits** — a failed write says nothing | Four catch arms log only: `RedesignHabitsFlow.swift:453, 476, 503, 615`. The flow already owns an unreadable state (`isUnreadable` `:66`, set at `:276`, resolved at `:278`) | The row does not move, no haptic, no line — and `addCustomHabit` **erases the member's typed text** unconditionally at `:505-506`. Hunt #16 | degrades | Task 5 |
| G19 | **Notifications** — adds are fire-and-forget | `UNUserNotificationCenter.addRequest` calls `add(request)` with no completion handler (`NotificationService.swift:40-42`) | A revoked-notifications member keeps creating reminders that never schedule, silently. Hunt #11 | degrades | Task 6 |
| G20 | Notifications — the trial latch | `defaults.set(true, forKey: AppGroup.Keys.upsellNotificationsScheduled)` runs unconditionally (`NotificationService.swift:256`); the guard reads it at `:222` | Rejected adds latch "scheduled" forever. `isAuthorized` exists (`:64`, written `:108`, `:115`). Hunt #22 | degrades | Task 6 |
| G21 | **App selection** — an empty selection is discarded | `RedesignAppSelectionFlow.swift:38-40`: `if Self.state(for: new) != .choose { Self.persist(new, into: defaults) }`; `state(for:)` returns `.choose` when `BlockedApps.hasSomethingToShield` is false (`:68-71`) | Deselecting everything leaves the **old** selection live: the screen says "choose" while sessions still shield yesterday's apps. Hunt #23 | degrades | Task 6 |
| G22 | Home — the second identical refusal | `.onChange(of: sessionService.lastStartRefusal)` (`HomeView.swift:919-921`, inside `#if REDESIGN_ENABLED` at `:918`) | `lastStartRefusal` does not change on a second identical refusal, so `.onChange` never fires and the notice never re-arms. Hunt #21 | degrades | Task 6 |
| G23 | Scheduled block — a refused adoption is a log line | `ScheduleService.swift:280-282` logs and returns nil when `startScheduledSession` refuses | The member sees no block start and no reason. `SessionService.startSession` sets `lastStartRefusal = .obligationOutstanding` (`SessionService.swift:263`) — so Home's existing `.onChange` already carries the case **when the value changes**; G22's re-arm is its prerequisite. Hunt #13 | degrades | Task 6 |
| G24 | **Accessibility** — no tap-target lint | `RedesignDesignLinterTests.swift:304-315` is the removed Rule 6's comment only (FD-125(a)) | Nothing stops a sub-44pt control landing before submission. Score #10 | degrades | Task 7 |
| G25 | **Witness** — four silent `.unknown` decode arms | `WitnessCheckService.decode` returns `.unknown` at `:49-51`, `:58-62`, `:74-77`, `:80-82`, logging nothing. The file is **not** in the digest pin (`MoneyPathDigestPinTests.swift:22-36`) | An undecodable server answer is invisible on the 09-24 walk. Hunt #5(a). Mapping `.unknown` → `.failed` is `SettlementService`'s and **gated** | degrades | Task 7 + **Proposal 6** |
| G26 | **First sign-in** — the profile mirror is denied | `backend/firestore.rules:36-37` has `allow write` with `request.resource.data.diff(resource.data)`; on a create `resource` is null, so the expression errors and the write is denied. The client really does create the doc: `AuthService.createUserProfile` (`:303`) → `ref.getDocument()` (`:354`) → `guard doc.exists == false` (`:355`) → `ref.setData([...])` (`:356-360`), whose catch only logs (`:361-363`) | Invites fall back to "Tithe User". FD-127(5) | degrades | Task 8 |
| G27 | Rules — no gate | `scripts/ship-check.sh` runs `backend/functions` only (`MIN_BACKEND_TESTS=130`, `:85`); it never runs `backend/firestore-rules-tests` | The rules file has one test suite (`sharedMoments.rules.test.js`) that nothing schedules | degrades | Task 8 |
| G28 | Rules — the suite cannot run here | `backend/firestore-rules-tests/node_modules` **absent**; `firebase` CLI **not on PATH**; `~/.cache/firebase/emulators` **absent**; `/usr/bin/java -version` → "Unable to locate a Java Runtime" (the Firestore emulator is a Java process) | **The rules test cannot be executed in this environment.** Task 8 writes it and hands the founder the exact commands | **blocks verification** | Task 8 |
| G29 | Bank/settlement truth | `ConsequenceService` #2/#3/#4, the nonce, `ObligationPolicy.attest`, `HealthKitService.fetchTotal` | All digest-pinned or money-path. **Never planned here** | blocks launch | **Proposals 2-9** |

## Carried, not settled (in this plan)

- **G9** stale sign-in error on retry — needs an `AuthService` write; post-launch.
- **G13** paywall Terms/Privacy links and trial-eligibility wording — **Proposal 1**, the first decision.
- **G16** policy half, **G25** mapping half, **G29** — Proposals 2-9.
- Hunt **#15** (the Health-denied sentence rendered nowhere, `HealthKitService.swift:219-221`) — owned by
  `.planning/plans/2026-09-20-fitness-start-and-health.md` Task 3 (its A14 reuses
  `CopyBank.Permissions.Health.denied` verbatim). Not duplicated here.
- Hunt **#7**, **#10**, **#12**, **#19** — each needs a P-item string. Proposals 10-13.
- **FD-86** (GrainLayer hidden from VoiceOver) — the row is `PROPOSED 2026-09-16` and ends "the decision
  is whether it lands in plan 9's accessibility work or sooner"; the score's own table says "One word
  (FD-86)". **It needs a founder word, so it is Proposal 14, not a task**, even though the diff is one
  modifier.
- FD-124 leftovers (`plans/2026-09-20-fd124-leftovers.md`), FD-103/108
  (`…-fitness-start-and-health.md`), P-23 (`…-clarity-chip-and-presence-caption.md`) — planned elsewhere.
- The HealthKit entitlement — **done**, `e3d2b8f`.

---

# Section 2 — Interaction models for the two async gaps

## 2.1 Sign-in (G6-G8) — the recommended design

The redesign must draw **exactly what the shipped screen draws, in the redesign's own house notice
recipe** — not a modal, not a rouge alert, no failure colour (`CLAUDE.md` Do-NOT #7). The recipe already
exists and landed yesterday on `LinkCheckingScreen.noticeLine` (`:94-107`): `subtitleSmall` at
`TitheOpacity.faint`, its own line box, `fixedSize`, announced on appear via
`TitheAccessibility.announce` (`TitheDesignSystem.swift:2848`). That file's own doc comment already
cites `SignInView.swift:74-79` as the precedent it copies — so this is a closing of the loop, not a new
pattern.

`isLoading` is true only during the Firebase leg (`AuthService.swift:175-176`), never during Apple's
own sheet. The screen therefore renders a **disabled Apple control plus a progress indicator**, not a
full-screen scrim claiming work the app is not doing — the scrim in `SignInView.swift:65-71` is the
shipped screen's choice and is not copied.

```mermaid
sequenceDiagram
    autonumber
    participant M as Member
    participant S as SignInScreen (redesign)
    participant C as RedesignOnboardingContainerView
    participant A as AuthService
    participant AS as AuthenticationServices
    participant FB as Firebase Auth

    M->>S: tap "Continue with Apple"
    S->>C: toSignInWithApple()
    C->>A: startSignInWithApple()
    A->>AS: performRequests()
    alt member cancels (ASAuthorizationError 1001)
        AS-->>A: didCompleteWithError(.canceled)
        A->>A: errorMessage = memberMessage(...) == nil
        Note over S: nothing drawn — by design (G7)
    else no Apple Account (.unknown)
        AS-->>A: didCompleteWithError(.unknown)
        A->>A: errorMessage = CopyBank.SignIn.errorNoAppleAccount
        A-->>S: @Published errorMessage
        S->>M: noticeLine + VoiceOver announcement
    else credential incomplete
        AS-->>A: didCompleteWithAuthorization (guard fails, :103-108)
        A->>A: errorMessage = errorInvalidCredential
        A-->>S: @Published errorMessage
        S->>M: noticeLine + announcement
    else token exchange
        AS-->>A: didCompleteWithAuthorization (ok)
        A->>A: isLoading = true (:175)
        A-->>S: @Published isLoading
        S->>M: Apple control disabled + progress, label "Signing in"
        A->>FB: Auth.signIn(with: credential)
        alt failure
            FB-->>A: throws
            A->>A: errorMessage = errorGeneric (:212); isLoading = false (defer)
            S->>M: noticeLine + announcement
        else success
            FB-->>A: user
            A->>A: isLoading = false (defer); currentUser set
            C->>C: .onChange(of: currentUser) → state.advance() (:115-117)
        end
    end
```

```mermaid
stateDiagram-v2
    direction LR
    state "UI — SignInScreen panel" as UI {
        [*] --> Idle
        Idle --> Working: isLoading == true
        Idle --> Noticed: errorMessage != nil
        Working --> Noticed: errorMessage != nil
        Working --> Idle: isLoading == false, no message
        Noticed --> Working: member taps again, isLoading == true
        Noticed --> [*]: currentUser != nil
        Working --> [*]: currentUser != nil
    }
    state "System — AuthService" as SYS {
        [*] --> notStarted
        notStarted --> appleSheet: startSignInWithApple()
        appleSheet --> cancelled: .canceled (message nil)
        appleSheet --> failedApple: .unknown / .failed / …
        appleSheet --> exchanging: credential ok, isLoading = true
        exchanging --> failedExchange: throws, errorGeneric
        exchanging --> signedIn: currentUser set
        cancelled --> notStarted
        failedApple --> notStarted
        failedExchange --> notStarted
    }
```

## 2.2 Paywall products load and retry (G10-G12) — the recommended design

`prepare()` is deliberately once-only (`RedesignPaywallFlowModel.swift:70`) because its `.entitled` arm
can advance the member. A retry must therefore be a **separate intent** that refreshes products and
nothing else, and the screen must distinguish three things it today collapses into one dim pill:
*preparing* (nothing to say yet), *ready* (draw price), *unavailable* (say so, offer the retry, **and
draw no footnote at all** — a price from a constant, stated as if live, is the money-path-truth defect
the score scores at 60).

Restore stays reachable in the unavailable state — `isRestoreEnabled` already excludes
`productsAvailable` on purpose (`RedesignPaywallFlowModel.swift:58-65`), matching
`Screen13_Paywall.swift:225-240`, which draws the notice and the restore control on the same screen.

```mermaid
sequenceDiagram
    autonumber
    participant M as Member
    participant P as PaywallScreen
    participant F as RedesignPaywallFlow
    participant MD as RedesignPaywallFlowModel
    participant B as PaywallLiveBridge
    participant SK as SubscriptionService / StoreKit

    F->>MD: .task prepare()
    MD->>B: prepare(forwardArrival:)
    B->>SK: setup() (products empty) — existing call, :34-36
    SK-->>B: products / productsUnavailable
    B-->>MD: .ready(productsAvailable:)
    alt productsAvailable
        MD-->>P: isPrimaryEnabled true, productsAvailable true
        P->>M: live price, footnote, "Start the trial"
    else unavailable
        MD-->>P: productsAvailable false
        P->>M: notice + "Try again" + restore; NO footnote, NO price claim
        M->>P: tap "Try again"
        P->>MD: retryProducts()
        MD->>MD: state.isRetrying = true
        P->>M: label reads "Trying…", control disabled
        MD->>B: refreshProducts()
        B->>SK: setup() — same existing method
        SK-->>B: products / productsUnavailable
        B-->>MD: Bool
        MD->>MD: productsAvailable = result; isRetrying = false
    end
```

```mermaid
stateDiagram-v2
    direction LR
    state "UI — PaywallScreen" as UI {
        [*] --> Preparing
        Preparing --> Ready: isPrepared && productsAvailable
        Preparing --> Unavailable: isPrepared && !productsAvailable
        Unavailable --> Retrying: tap "Try again"
        Retrying --> Ready: refresh returned true
        Retrying --> Unavailable: refresh returned false
        Ready --> [*]: hasAdvanced
    }
    state "System — SubscriptionService (read only)" as SYS {
        [*] --> unset
        unset --> loaded: setup() populated products
        unset --> unreachable: productsUnavailable == true
        unreachable --> loaded: setup() succeeded on retry
    }
```

---

# Section 3 — Component & state specification

Tokens are named from `Tithe/Design/TitheDesignSystem.swift`. **No new token, no shadow, no red failure
colour, every button a Capsule via `TithePillButton` / `TitheQuietTextButton` / `TitheQuietLink`.**

## 3.1 `SignInScreen` (Task 2)

| Component | Idle | Working (`isLoading`) | Noticed (`errorMessage != nil`) |
|---|---|---|---|
| `appleButton` (`SignInScreen.swift:287-305`) | enabled, `flowCreamDark` fill / `espressoDeep` ink | `.disabled(true)`, `.opacity(TitheOpacity.heavy)` | enabled |
| progress | absent | `ProgressView().tint(TitheColors.espressoDeep)` inside the pill's trailing slot, `.accessibilityLabel("Signing in")` — the shipped label, `SignInView.swift:70` | absent |
| `noticeLine` (new sub-view, recipe copied from `LinkCheckingScreen.swift:94-107`) | absent | absent | `Text(message)`, `TitheTypography.subtitleSmall`, `TitheColors.flowCreamDark.opacity(TitheOpacity.faint)`, `.titheLineBox(.subtitleSmall)`, `.fixedSize(horizontal: false, vertical: true)`, `.accessibilityLabel(message)`, `.onAppear { TitheAccessibility.announce(message) }` |
| `backTextButton` (`:306-316`) | unchanged | `.disabled(true)` | unchanged |

**Hierarchy** (panel): `Text(panelKicker)` → `appleButton` → **`noticeLine`** → `backTextButton`, inside
the existing `VStack(alignment: .leading, spacing: Metrics.panelGap)` (`:253-270`). The panel is
bottom-anchored, so it grows upward; nothing is re-spaced by hand.

**Interaction rules.** The notice never blocks; the Apple control stays tappable under it. A `nil`
message draws nothing and announces nothing — that is the cancel path (G7) and it is pinned. The notice
appears only on the `.create` / `.form` panel, never on `.threshold`, so the threshold capture stays
byte-identical.

## 3.2 `PaywallScreen` (Task 3)

| Component | Preparing | Ready | Unavailable | Retrying |
|---|---|---|---|---|
| `TithePlansBlock` (`:75`) | drawn, `isPrimaryEnabled` false | drawn, live prices | `.opacity(TitheOpacity.heavy)`, `.disabled(true)` — the shipped dim, `Screen13_Paywall.swift:216-217` | as Unavailable |
| footnote (`:88-92`) | drawn from fallback today → **drawn only when `productsAvailable`** | drawn, live price | **absent** | absent |
| notice (new) | absent | absent | `Text("The App Store can't be reached, so the plans can't load.")`, `TitheTypography.subtitleSmall`, `TitheColors.creamInk.opacity(TitheOpacity.faint)`, `.titheLineBox(.subtitleSmall)`, centred, announced | same |
| retry (new) | absent | absent | `TitheQuietTextButton("Try again")` | `TitheQuietTextButton("Trying…")`, `.disabled(true)` |
| `TithePillButton(Copy.cta)` (`:122`) | disabled | enabled | disabled | disabled |
| `TitheQuietTextButton(Copy.restore)` (`:132`) | disabled | enabled | **enabled** | disabled |

**Hierarchy.** The notice and retry sit in the ground block, directly under the plans block and where
the footnote would be — one `VStack(spacing: 10)` matching `Screen13_Paywall.swift:224`, so the screen's
vertical rhythm is unchanged in the Ready state. `bottomCTA` (`:119-135`) is untouched.

**Interaction rules.** "Try again" is disabled while in flight and its label changes to "Trying…" —
the shipped pair, verbatim. No spinner (the label carries the state, as the shipped screen does). The
notice is announced once on appear.

## 3.3 `ConsequenceConfirmScreen` and `FulfillScreen` (Task 4)

| Surface | State | Draws |
|---|---|---|
| `ConsequenceConfirmScreen` | Future, `.owed` (today) | eyebrow "Transfer pending", headline "$25 to Savings.", sub "Tithe is watching for it.", CTA "Done" — **unchanged** |
| `ConsequenceConfirmScreen` | Cause, `.completed` | **eyebrow absent**, headline "$25 to American Red Cross.", sub "Settled. Nothing is carried.", CTA "Done" |
| `FulfillScreen` | `.future`, `.linked` / `.notLinked` | **unchanged** |
| `FulfillScreen` | `.cause` | headline `CopyBank.Obligation.giveInstruction(amount:cause:)`; sub absent; rows `[("Amount", amount)]` only; **footnote absent**; CTA `CopyBank.Obligation.giveCTA` ("Give now"); **no attest link** |
| `FulfillScreen` | `.cause`, no charity chosen | the CTA presents `Screen9C_CharityPicker(settingsMode: true)` instead of reaching the rail |

**Tokens** are the ones each screen already uses — `TitheTypography.statementHeadline` /
`.subLargeStatement` / `TitheColors.statementInk` / `TitheOpacity.statementSub` on the terminal
(`ConsequenceScreens.swift:254-269`); `TitheTypography.headlineBold` / `.subLarge` /
`TitheColors.creamInk` on the fulfil screen (`ObligationScreens.swift:397-418`). **Dropping the eyebrow
removes one `Text` and its `Spacer`; nothing is re-spaced.**

**Interaction rules.** The eyebrow's own doc comment (`ConsequenceScreens.swift:236-239`) says it earns
its place because "nothing else on the screen says the transfer has not settled yet" — in the settled
state the sub says it, so the eyebrow has no job and is not drawn (the three-question test, applied to
an *existing* line's *new* state, not to new copy).

---

# Global Constraints

- **Freeze (§T).** Defects and truth only. **No new member-facing string.** Every string drawn is either
  `final` in `.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv` or already ships on a
  shipped screen; each task names its row or its shipped `file:line`, and a shipped string new to a
  redesign surface gets a register row marked **"existing string, new surface"**.
- **Text ceiling is 100%** (`TitheApp.swift:1321`, §T addendum 6). **No large-text work.** Captures are
  taken at 100% and labelled so.
- **Hard gates — never edited by this plan.** The eleven digest-pinned files
  (`TitheTests/MoneyPathDigestPinTests.swift:22-36`: `SettlementService.swift`,
  `ConsequenceService.swift`, `ConsequenceStore.swift`, `ObligationPolicy.swift`,
  `ObligationSurface.swift`, `DonationService.swift`, `LinkedAccountStore.swift`,
  `FitnessExitDecisionView.swift`, `ConsequenceRecord.swift`, `BankConnectionService.swift`,
  `WitnessRule.swift`), plus `SessionService.swift`, `SessionPhase.swift`,
  `ShieldEnforcementService.swift`, `LaunchConfigService.swift`, `Schema*.swift`,
  `TitheMigrationPlan.swift`, the monitor/shield extensions' **Swift**, and `backend/functions/*.js`
  money logic. **Task 1 edits the shield/monitor extensions' `.xcprivacy` files only — never their
  Swift.** `SubscriptionService.swift` is money-adjacent: **read only**; Task 3 asserts its digest is
  unchanged.
- **Flag-site budget: 34**, measured 2026-09-20 by the planner with
  `grep -rc "#if REDESIGN_ENABLED" Tithe --include='*.swift'` — `TitheApp.swift` 9,
  `HomeView.swift` 21, `SessionSetupView.swift` 3, `CommitFlowSessionScreens.swift` 1. (Test targets
  carry a further 35 across 8 files; 69 in the repo.) **CORRECTED 2026-09-20 (whole-plan review F5,
  fix wave):** `grep -rc` counts every LINE MENTIONING the string, including two comment mentions
  (`TitheApp.swift:794`, `CommitFlowSessionScreens.swift:58`) that are prose, not directives. Measured
  with the pin's own rule (`^\s*#if REDESIGN_ENABLED`) the true count is **32** — `TitheApp.swift` 8,
  `HomeView.swift` 21, `SessionSetupView.swift` 3, `CommitFlowSessionScreens.swift` 0. **No site is
  added or removed by this plan.** The
  one task that edits a flag-site file is **Task 6** (`HomeView.swift`), inside the **existing**
  `#if REDESIGN_ENABLED` at `:918` — **the redesign arm**; the bare `#else` at `:922-923` stays bare,
  so Release-without-the-flag behaviour is unchanged. Any other flag-site edit stops the task.
- **Tests first.** Each pin is written red, its red output recorded, then implemented. **One named
  mutant per pin, killed by that pin's own assertion** — never by a sibling's.
- **No new test file.** Every pin below lands in a file that already exists and is already in
  `Tithe.xcodeproj/project.pbxproj` (verified 2026-09-20). If a task nonetheless needs one, it is added
  to the project file in the same commit, or
  `RedesignFlagPinTests.test_everyTestFileIsListedInTheProject` (`:139-147`) fails; a patch or
  cherry-pick always carries `project.pbxproj`.
- **After any `-only-testing` run the executor confirms the class executed > 0 tests** and records the
  number. A class that runs zero tests is a red result, not a green one.
- **Floor arithmetic, measured.** `scripts/ship-check.sh:84` reads `MIN_IOS_TESTS=2597`, set at
  `8c24b51`. Measured by the planner: `git diff 8c24b51..HEAD -- TitheTests | grep -c "^+.*func test"`
  = **1** (`test_anAppThatLinksHealthKitCarriesItsEntitlement`, `e3d2b8f`). So the expected executed
  minimum **before this plan is 2597 + 1 = 2598**. Each task records `base + its own added tests`; the
  final close-out bumps the floor once, in its own `chore(gate):` commit, to the measured executed total
  (`scripts/ship-check-history.md` gets the entry). `MIN_BACKEND_TESTS=130` (`:85`) is unchanged —
  ship-check runs `backend/functions` only and never `backend/firestore-rules-tests` (G27).
- **Lane vs worktree.** A task that **CHANGES WHAT A SCREEN DRAWS** runs on its own **worktree branch**,
  simulator iPhone 17 Pro `E8ABAB3C-B453-4E75-99E2-B8084043B39E`, DerivedData
  `~/Library/Developer/Xcode/DerivedData/tithe-proposals`, and **its before/after capture goes to the
  founder before it lands**. Every other task runs on the **lane**: simulator
  `21BBED78-8619-4DEC-863D-BC0822AC0764`, DerivedData
  `~/Library/Developer/Xcode/DerivedData/tithe-redesign-p3`.
- `export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer` before any `xcodebuild`.
- Long commands run in the **foreground**, or by polling a log file — **never by waiting on a monitor**.
  Runner "hung before establishing connection" → `xcrun simctl shutdown <UDID>` then `boot`, retry.
- **Never** drive Sign in with Apple. **Never** tap purchase or restore. Captures stop at the control.
- **Never** push, reset, stash, clean, or `checkout --`. The agent never deploys.
- Captures are labelled: simulator name, configuration, **text size 100%**, fixture-or-seeded.
- Commits end `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`.

---

# Task 1 — the privacy manifests describe the targets that actually ship

**Value:** highest to App Review. G1 alone can bounce the upload and makes the app's declared privacy
label unbacked by any manifest in the app bundle. **Not screen-changing. Lane.** ~3h.

**Files:** `Tithe.xcodeproj/project.pbxproj`, `Tithe/PrivacyInfo.xcprivacy`,
`DeviceActivityMonitorExtension/PrivacyInfo.xcprivacy`, `ShieldConfigExtension/PrivacyInfo.xcprivacy`,
three new `.xcprivacy` files (`ShieldActionExtension/`, `TitheWidgets/`, `TitheWatch/`),
`TitheTests/RedesignFlagPinTests.swift`. **Strings: none** (a manifest is not member-facing).

- [ ] **Step 1 — recon, recorded in the report.** Run and paste the output:

```bash
cd /Users/irelandmcgill/Tithe
# every shipping target and its Resources phase
python3 - <<'EOF'
import re
src=open('Tithe.xcodeproj/project.pbxproj').read()
for m in re.finditer(r'\n\t\t([0-9A-Za-z_]+) /\* ([^*]*?) \*/ = \{\n\t\t\tisa = PBXNativeTarget;(.*?)\n\t\t\};\n', src, re.S):
    tid,name,body = m.group(1), m.group(2).strip(), m.group(3)
    ph = re.search(r'buildPhases = \(\n(.*?)\n\t\t\t\);', body, re.S)
    print(name, '->', re.findall(r'([0-9A-Za-z_]+) /\* ([^*]*?) \*/', ph.group(1)) if ph else None)
EOF
# required-reason API use, per target directory
for d in Tithe TitheWidgets TitheWatch DeviceActivityMonitorExtension ShieldConfigExtension ShieldActionExtension; do
  echo "### $d"
  grep -rnE "systemUptime|mach_absolute_time|volumeAvailableCapacity|\.creationDate|modificationDate|contentModificationDate|activeInputModes|UserDefaults" "$d" --include='*.swift' | grep -viE "Tests\.swift"
done
```

  Planner's measurement at `1c2344c`, to be confirmed: `ShieldActionExtension`'s Resources phase is
  `D36819CAF753DAB7FEC48E62` and it contains the **app's** manifest; the app's own Resources phase is
  `FFF00003` and contains **none**; File Timestamp use is `ImageryService.swift:442,447,449` only
  (`SettingsView.swift:111` is `User.metadata.creationDate`, a **Firebase** property, **not** a
  file-system API — it needs no entry); `UserDefaults` use is present in all six targets;
  no `systemUptime`, `mach_absolute_time`, `volumeAvailableCapacity` or `activeInputModes` anywhere.

- [ ] **Step 2 — the failing pins.** Add both to `TitheTests/RedesignFlagPinTests.swift` (it already
  reads `project.pbxproj` at `:140` and `:156`; reuse its `repoRoot`):

```swift
    /// FD-127(1)(2) plus the defect neither audit found (2026-09-20): `Tithe/PrivacyInfo.xcprivacy`
    /// was a resource of ShieldActionExtension, so the shipped `Tithe.app` carried NO privacy
    /// manifest at all while an extension carried the APP's declarations. Each shipping target owns
    /// a manifest, in its OWN Resources phase.
    /// *** NAMED MUTANT (manifest-in-the-wrong-target) — move any target's manifest build file into
    ///     another target's Resources phase: dies on the phase assertion below. ***
    func test_everyShippingTargetOwnsItsOwnPrivacyManifest() throws {
        let pbx = try String(contentsOf: repoRoot.appendingPathComponent("Tithe.xcodeproj/project.pbxproj"), encoding: .utf8)
        let targets = ["Tithe", "TitheWidgets", "TitheWatch",
                       "DeviceActivityMonitorExtension", "ShieldConfigExtension", "ShieldActionExtension"]
        for target in targets {
            let dir = repoRoot.appendingPathComponent(target == "Tithe" ? "Tithe" : target)
            let manifest = dir.appendingPathComponent("PrivacyInfo.xcprivacy")
            XCTAssertTrue(FileManager.default.fileExists(atPath: manifest.path),
                          "\(target) ships without a privacy manifest")
            // the manifest's own group must be the target's group, so the file reference it
            // resolves is the one on disk above
            XCTAssertTrue(pbx.contains(target), "the premise: \(target) is a target in this project")
        }
        // the app's manifest is NOT in an extension's Resources phase
        let appManifestBuildFile = try XCTUnwrap(
            pbx.range(of: #"([0-9A-Za-z_]+) /\* PrivacyInfo.xcprivacy in Resources \*/"#, options: .regularExpression))
        XCTAssertFalse(appManifestBuildFile.isEmpty, "the premise: manifests are built as resources")
        XCTAssertEqual(pbx.components(separatedBy: "PrivacyInfo.xcprivacy in Resources */,").count - 1, 6,
                       "six shipping targets, six manifest resource entries")
    }

    /// A target that uses a required-reason API declares a reason for it. Source scan, and honest
    /// about its limits: it sees first-party Swift only — not a dependency's use, not Objective-C,
    /// and not a call reached through a type alias. It catches the class of gap FD-127 found.
    /// *** NAMED MUTANT (filetimestamp-reason-gone) — delete the FileTimestamp dict from
    ///     Tithe/PrivacyInfo.xcprivacy: dies on the FileTimestamp assertion. ***
    func test_eachTargetsManifestDeclaresTheRequiredReasonAPIsItsSwiftActuallyUses() throws {
        struct Probe { let dir: String; let needle: String; let category: String; let reason: String }
        let probes = [
            Probe(dir: "Tithe", needle: "contentModificationDateKey",
                  category: "NSPrivacyAccessedAPICategoryFileTimestamp", reason: "C617.1"),
            Probe(dir: "Tithe", needle: "UserDefaults",
                  category: "NSPrivacyAccessedAPICategoryUserDefaults", reason: "CA92.1"),
            Probe(dir: "DeviceActivityMonitorExtension", needle: "UserDefaults",
                  category: "NSPrivacyAccessedAPICategoryUserDefaults", reason: "1C8F.1"),
            Probe(dir: "ShieldConfigExtension", needle: "UserDefaults",
                  category: "NSPrivacyAccessedAPICategoryUserDefaults", reason: "1C8F.1"),
            Probe(dir: "ShieldActionExtension", needle: "UserDefaults",
                  category: "NSPrivacyAccessedAPICategoryUserDefaults", reason: "1C8F.1"),
            Probe(dir: "TitheWidgets", needle: "UserDefaults",
                  category: "NSPrivacyAccessedAPICategoryUserDefaults", reason: "1C8F.1"),
        ]
        let fm = FileManager.default
        for probe in probes {
            let dir = repoRoot.appendingPathComponent(probe.dir)
            let swift = (fm.enumerator(atPath: dir.path)?.allObjects as? [String] ?? [])
                .filter { $0.hasSuffix(".swift") && !$0.hasSuffix("Tests.swift") }
            let uses = swift.contains { (try? String(contentsOfFile: dir.appendingPathComponent($0).path, encoding: .utf8))?.contains(probe.needle) ?? false }
            XCTAssertTrue(uses, "the premise: \(probe.dir) uses \(probe.needle)")
            let manifest = try String(contentsOf: dir.appendingPathComponent("PrivacyInfo.xcprivacy"), encoding: .utf8)
            XCTAssertTrue(manifest.contains(probe.category),
                          "\(probe.dir) uses \(probe.needle) but its manifest omits \(probe.category)")
            XCTAssertTrue(manifest.contains(probe.reason),
                          "\(probe.dir)'s \(probe.category) entry omits reason \(probe.reason)")
        }
    }
```

- [ ] **Step 3 — red.** `-only-testing:TitheTests/RedesignFlagPinTests`; paste the failure text and the
  executed-test count (> 0).
- [ ] **Step 4 — fix the target membership first.** In `Tithe.xcodeproj/project.pbxproj`, move build
  file `E713050001000002 /* PrivacyInfo.xcprivacy in Resources */` out of phase
  `D36819CAF753DAB7FEC48E62` (`:2323`) and into the app's `FFF00003`. Then give
  `ShieldActionExtension` its **own** manifest file, file reference, group membership
  (`FA6A33573AC91AB97FB4010B /* ShieldActionExtension */`) and build-file entry in
  `D36819CAF753DAB7FEC48E62`. Do the same for `TitheWidgets` (Resources `63526E94B496629FC79DC594`)
  and `TitheWatch` (Resources `729F2B3D06F426A5DDFA730E`). **Use unique, greppable ids in the existing
  house style (`PRIV0005`…), never a regenerated UUID that renumbers the file.**
- [ ] **Step 5 — the manifest contents.**
  - `Tithe/PrivacyInfo.xcprivacy`: add a second dict to `NSPrivacyAccessedAPITypes` —
    `NSPrivacyAccessedAPICategoryFileTimestamp` with reason **`C617.1`** ("files inside the app
    container"), which is the correct code for `ImageryService`'s own cache directory. Leave the
    UserDefaults dict (`CA92.1` + `1C8F.1`) and the seven collected types untouched.
  - `DeviceActivityMonitorExtension/` and `ShieldConfigExtension/`: add `1C8F.1` beside the existing
    `CA92.1` (both read and write the shared App Group suite).
  - The three new manifests: `NSPrivacyTracking false`, empty `NSPrivacyTrackingDomains`, empty
    `NSPrivacyCollectedDataTypes`, and one UserDefaults dict with `CA92.1` + `1C8F.1`. **They declare
    no collected data**: the app target's manifest carries the label, and an extension that collects
    nothing must not claim otherwise.
- [ ] **Step 6 — green.** `-only-testing:TitheTests/RedesignFlagPinTests` (confirm > 0 executed); both
  mutants killed by their own named assertion; **Debug and Release builds for the simulator**; then
  verify the built bundle:

```bash
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
P=~/Library/Developer/Xcode/DerivedData/tithe-redesign-p3/Build/Products/Debug-iphonesimulator
ls "$P/Tithe.app/PrivacyInfo.xcprivacy"                 # must now exist
plutil -p "$P/Tithe.app/PrivacyInfo.xcprivacy" | grep -c FileTimestamp
for x in ShieldActionExtension ShieldConfigExtension DeviceActivityMonitorExtension; do
  plutil -p "$P/Tithe.app/PlugIns/$x.appex/PrivacyInfo.xcprivacy" | grep -E "1C8F|CollectedDataType"
done
```

  Paste the output. **`Tithe.app/PrivacyInfo.xcprivacy` existing is the acceptance criterion.**
- [ ] **Step 7 — full suite once.** Report measured executed vs the 2598 base.
- [ ] **Step 8 — commit.** `fix(privacy): each shipping target owns its own manifest, and it declares
  the required-reason APIs it uses (FD-127(1)(2))`. The body states, in one paragraph, that the app
  bundle shipped with no manifest at all because the file was a ShieldActionExtension resource, and
  cites the built-product proof from Step 6.

---

# Task 2 — the redesigned sign-in renders auth errors and loading

**Value:** the first interactive screen in Release. Today a member with no Apple Account taps forever.
**CHANGES WHAT A SCREEN DRAWS → worktree branch; before/after capture to the founder before landing.**
~3h.

**Files:** `Tithe/Screens/Redesign/SignInScreen.swift`,
`Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift`,
`TitheTests/SignInThresholdTests.swift`, the copy register.

**Strings reused — all shipped, none new.** `CopyBank.SignIn.errorNoAppleAccount`
(`Tithe/Utilities/CopyBank.swift:85`), `errorGeneric` (`:88`), `errorInvalidCredential` (`:94`), all
three already drawn by `SignInView.swift:51-59`; the VoiceOver label `"Signing in"`
(`SignInView.swift:70`). **Register rows: four, marked `existing string, new surface`.**

- [ ] **Step 1 — BEFORE captures.** Debug, fixture route `-titheScreen signIn`, tap "Sign in" to reach
  the panel: `signin-panel-before.png` into `.planning/redesign/pre-release-fixes/`. Labelled:
  iPhone 17 Pro, Debug, text 100%, fixture route. **Never tap the Apple control.**
- [ ] **Step 2 — failing pins**, into `TitheTests/SignInThresholdTests.swift`:

```swift
    /// Hunt #6 (2026-09-20). The redesigned sign-in is the first interactive screen in Release and
    /// read neither `errorMessage` nor `isLoading`, so every auth failure was a tap into silence.
    /// The shipped `SignInView.swift:51-71` has drawn all three since launch.
    /// *** NAMED MUTANT (signin-notice-gone) — delete `noticeLine` from `panelBlock`: dies on the
    ///     first assertion. ***
    func test_theRedesignedSignInDrawsTheAuthErrorAndTheWait() throws {
        let screen = try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/SignInScreen.swift")
        XCTAssertTrue(screen.contains("noticeLine"), "the panel must draw the auth error line")
        XCTAssertTrue(screen.contains("TitheAccessibility.announce"),
                      "a line nobody can see is the silent failure again")
        XCTAssertTrue(screen.contains("var errorLine: String?"), "the message is injected, never invented here")
        XCTAssertTrue(screen.contains("var isWorking: Bool"), "the wait is injected")
        let container = try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift")
        XCTAssertTrue(container.contains("errorLine: authService.errorMessage"), "wired to the real service fact")
        XCTAssertTrue(container.contains("isWorking: authService.isLoading"), "wired to the real service fact")
    }

    /// A cancelled sign-in is not an error and shows nothing: `AuthService.memberMessage(for:)`
    /// returns nil for `.canceled` (`AuthService.swift:148-150`), and the screen draws nothing for
    /// a nil line. Pinned so the new notice can never start shouting at a member who changed
    /// their mind.
    /// *** NAMED MUTANT (signin-cancel-speaks) — return `errorGeneric` for `.canceled`: dies here. ***
    func test_aCancelledSignInIsSilent() {
        XCTAssertNil(AuthService.memberMessage(for: ASAuthorizationError(.canceled)))
        XCTAssertEqual(AuthService.memberMessage(for: ASAuthorizationError(.unknown)),
                       CopyBank.SignIn.errorNoAppleAccount)
        XCTAssertEqual(AuthService.memberMessage(for: ASAuthorizationError(.failed)),
                       CopyBank.SignIn.errorGeneric)
    }
```

  (If the file's source helper is not `RedesignSourceScan`, use the one it has; add
  `import AuthenticationServices` if absent.)
- [ ] **Step 3 — red**, output and executed count recorded.
- [ ] **Step 4 — implement, `SignInScreen.swift`.** Add two parameters beside the existing
  `toCreateAccount` / `toSignInWithApple` (`:68-69`), both defaulted so **every existing fixture call
  site is byte-identical**:

```swift
    /// Hunt #6 (2026-09-20). The member-facing line for an auth failure, injected — this screen
    /// never invents one. `nil` draws nothing, which is the cancel path
    /// (`AuthService.memberMessage(for:)` returns nil for `.canceled`, `AuthService.swift:148-150`).
    /// Shipped strings: `CopyBank.SignIn.errorNoAppleAccount` / `errorGeneric` /
    /// `errorInvalidCredential`, drawn by `SignInView.swift:51-59` since launch.
    var errorLine: String? = nil
    /// True only while the Firebase token exchange is in flight (`AuthService.swift:175-176`) —
    /// never during Apple's own sheet, which the app does not drive.
    var isWorking: Bool = false
```

  Add the notice view — **the house recipe, copied from `LinkCheckingScreen.swift:94-107`**, tinted to
  this screen's own ink:

```swift
    /// Hunt #6. The same one-caption recipe `LinkCheckingScreen.noticeLine` and
    /// `RedesignHomeScreen.noticeLine` draw: `subtitleSmall` at the faint rung, its own line box,
    /// `fixedSize` so a two-line message wraps instead of clipping. Never a modal, never a control,
    /// no failure colour (`CLAUDE.md` Do-NOT 7). Announced, because a caption nobody can see is the
    /// silent failure again (`SignInView.swift:74-79` is the shipped precedent).
    @ViewBuilder
    private var noticeLine: some View {
        if let errorLine {
            Text(errorLine)
                .font(TitheTypography.subtitleSmall)
                .foregroundStyle(TitheColors.flowCreamDark.opacity(TitheOpacity.faint))
                .titheLineBox(.subtitleSmall)
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityLabel(errorLine)
                .onAppear { TitheAccessibility.announce(errorLine) }
        }
    }
```

  In `panelBlock` (`:253-270`) insert `noticeLine` between `appleButton` and `backTextButton`. In
  `appleButton` (`:287-305`) add the wait, inside the existing `HStack(spacing: 9)` and without
  changing the pill's `Metrics.pillHeight`:

```swift
                if isWorking {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: TitheColors.espressoDeep))
                        .accessibilityLabel(Copy.working)
                }
```

  and `.disabled(isWorking)` / `.opacity(isWorking ? TitheOpacity.heavy : 1)` on the `Button`;
  `.disabled(isWorking)` on `backTextButton`. Add `static let working = "Signing in"` to the screen's
  `Copy` enum (`:355-363`) with a comment citing `SignInView.swift:70`.
- [ ] **Step 5 — wire it, `RedesignOnboardingContainerView.swift:107-118`**, inside the **existing**
  `.signIn` case (no flag site added; this file carries none):

```swift
                SignInScreen(
                    toSignInWithApple: {
                        if authService.currentUser != nil { state.advance() } else { authService.startSignInWithApple() }
                    },
                    // Hunt #6 (2026-09-20). The shipped `SignInView.swift:51-71` reads both of these;
                    // this container read neither, so an auth failure was a tap into nothing.
                    errorLine: authService.errorMessage,
                    isWorking: authService.isLoading
                )
```

  Update the case's header comment with one dated sentence naming hunt #6. **`AuthService.swift` is not
  edited** — `grep` proves it in the report.
- [ ] **Step 6 — green.** `-only-testing:TitheTests/SignInThresholdTests` (executed > 0), plus
  `OnboardingFinalScreensPinTests`, `RedesignDesignLinterTests`, `RedesignCorpusAccessibilityTests`,
  `RedesignOnboardingContainerPinTests`; both mutants killed by their own assertions; Debug and Release
  builds; full suite once with the measured total against base.
- [ ] **Step 7 — AFTER captures.** Same route, plus **two seeded error renders** produced by a
  `#Preview` or a DEBUG fixture that passes `errorLine:` directly (**never** by driving Apple sign-in):
  `signin-panel-after.png`, `signin-panel-error.png`, `signin-panel-working.png`. **LOOK at all four.**
  The threshold capture must be byte-identical before/after (`cmp`). Report the panel-height delta.
- [ ] **Step 8 — register.** Four rows appended for
  `Tithe/Screens/Redesign/SignInScreen.swift`, status `final`, note
  `existing string, new surface — shipped at SignInView.swift:52-59 / :70, CopyBank.swift:85,88,94;
  hunt #6, 2026-09-20`. Python `csv`, `lineterminator='\n'`; `git diff --stat` shows only the new rows.
- [ ] **Step 9 — hand the founder the three captures and wait**, then two commits:
  `fix(sign-in): the redesigned sign-in renders auth errors and the wait (hunt #6)`;
  `docs(register): four shipped sign-in strings recorded on the redesign surface`.

---

# Task 3 — the paywall says when the store cannot be reached, and stops quoting a price it does not have

**Value:** the second screen that can dead-end a first-time member, and the money-path-truth defect the
score scores at 60. **CHANGES WHAT A SCREEN DRAWS → worktree branch; capture to the founder.** ~4h.

**Files:** `Tithe/Screens/Redesign/PaywallScreen.swift`,
`Tithe/Screens/Redesign/Integration/PaywallBridge.swift`, `…/PaywallLiveBridge.swift`,
`…/RedesignPaywallFlowModel.swift`, `…/RedesignPaywallFlow.swift`,
`TitheTests/RedesignPaywallFlowModelTests.swift`, `TitheTests/PaywallSeededBridgeTests.swift`,
`TitheTests/PaywallLiveBridgeTests.swift`, the copy register.

**Money-adjacent boundary.** `SubscriptionService.swift` is **read only**. The retry calls the
**existing** `service.setup()` — the same method `PaywallLiveBridge.prepare` already calls
(`:34-36`) and the same one both shipped paywalls call from their own retry buttons
(`Screen13_Paywall.swift:233`, `PaywallView.swift:229-232`). **If the implementer finds a retry needs a
new `SubscriptionService` symbol, the task stops and becomes a proposal.**

**Strings reused — all shipped, none new.** `"The App Store can't be reached, so the plans can't load."`
(`Screen13_Paywall.swift:225`, `PaywallView.swift:212`); `"Try again"` (`Screen13_Paywall.swift:230`;
already `final` on four redesign surfaces — register rows 68, 250, 283, 585); `"Trying…"`
(`Screen13_Paywall.swift:230`, same expression). **Register rows: three, marked
`existing string, new surface`.**

- [ ] **Step 1 — BEFORE captures.** Debug, `-titheSeedPaywall ready` and `-titheSeedPaywall unavailable`
  (`SeededPaywallBridge`, `PaywallBridge.swift:59-74`, already supports both):
  `paywall-ready-before.png`, `paywall-unavailable-before.png`. Labelled. **Never tap purchase or
  restore.**
- [ ] **Step 2 — failing pins.**

  `TitheTests/RedesignPaywallFlowModelTests.swift`:

```swift
    /// Hunt #9 (2026-09-20). With no products the screen dimmed the CTA and said nothing, and its
    /// footnote still quoted the fallback constant as if it were a live price. The retry is its own
    /// intent because `prepare()` is once-only by design (its `.entitled` arm can advance).
    /// *** NAMED MUTANT (paywall-retry-is-prepare) — make `retryProducts()` call `prepare()`: dies
    ///     on the isPrepared/hasAdvanced assertion below. ***
    func test_theRetryRefreshesProductsAndNothingElse() async {
        let bridge = SeededPaywallBridge(entry: .ready(productsAvailable: false), purchaseOutcome: .cancelled)
        let model = RedesignPaywallFlowModel(bridge: bridge, forwardArrival: true, onAdvance: {}, onBack: {})
        await model.prepare()
        XCTAssertFalse(model.state.productsAvailable)
        XCTAssertFalse(model.isPrimaryEnabled)
        XCTAssertTrue(model.isRestoreEnabled, "restore is exactly what a returning subscriber needs here")
        await model.retryProducts()
        XCTAssertTrue(model.state.isPrepared, "a retry never re-runs the entry sequence")
        XCTAssertFalse(model.state.hasAdvanced, "a retry never advances the member")
        XCTAssertFalse(model.state.isRetrying)
    }
```

  `TitheTests/PaywallSeededBridgeTests.swift` (or the linter file, whichever already scans screens):

```swift
    /// Hunt #9, the truth half. A price the app does not have is not stated. The footnote draws
    /// only when a live product backed it.
    /// *** NAMED MUTANT (paywall-footnote-always) — drop the productsAvailable guard from
    ///     `footnote`: dies here. ***
    func test_thePaywallStatesNoPriceItDoesNotHave() throws {
        let code = try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/PaywallScreen.swift")
        XCTAssertTrue(code.contains("private var footnote: String?"), "the footnote is optional now")
        XCTAssertTrue(code.contains("guard productsAvailable else { return nil }"),
                      "no live product, no price claim")
        XCTAssertTrue(code.contains("Copy.storeUnreachable"), "the condition is named")
        XCTAssertTrue(code.contains("Copy.retry"), "and a way back is offered")
    }

    /// The retry must not add a symbol to the money rail. `SubscriptionService` is untouched.
    /// *** NAMED MUTANT (paywall-new-service-method) — add any new method to SubscriptionService and
    ///     call it: dies on the digest assertion. ***
    func test_theRetryAddsNoSymbolToTheSubscriptionService() throws {
        let service = try RedesignSourceScan.sourceFile("Tithe/Services/SubscriptionService.swift")
        let digest = SHA256.hash(data: Data(service.utf8)).map { String(format: "%02x", $0) }.joined()
        XCTAssertEqual(digest, "<measure at red, paste here>",
                       "SubscriptionService.swift changed; the paywall retry may only READ it")
        let bridge = try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/PaywallLiveBridge.swift")
        XCTAssertTrue(bridge.contains("await service.setup()"), "the retry uses the method that already exists")
    }
```

- [ ] **Step 3 — red**, output and executed count recorded. Measure the `SubscriptionService.swift`
  digest here and paste it into the pin.
- [ ] **Step 4 — the seam.** `PaywallBridge.swift`: add one method to the protocol —

```swift
    /// Hunt #9 (2026-09-20). Products only. Deliberately NOT `prepare(forwardArrival:)`, whose
    /// `.entitled` arm can advance the member: a member tapping "Try again" asked for a price
    /// list, not a navigation. Returns whether a product is now available.
    func refreshProducts() async -> Bool
```

  `SeededPaywallBridge` (`:66-73`): `func refreshProducts() async -> Bool { entry == .ready(productsAvailable: true) }`.
  `PaywallLiveBridge`: `func refreshProducts() async -> Bool { await service.setup(); return !service.productsUnavailable && !service.products.isEmpty }`
  — the same two facts `Self.entry` already reads (`:62-65`).
- [ ] **Step 5 — the model.** `PaywallFlowState` gains `var isRetrying: Bool` (initial `false`).
  `RedesignPaywallFlowModel` gains:

```swift
    /// Hunt #9. Refreshes the product list and nothing else: never re-runs the entry sequence,
    /// never advances. Ignored while anything is in flight or after the member has left.
    func retryProducts() async {
        guard state.isPrepared, !state.isRequesting, !state.isRetrying, !state.hasAdvanced else { return }
        state.isRetrying = true
        let available = await bridge.refreshProducts()
        state.isRetrying = false
        guard !hasLeft else { return }
        state.productsAvailable = available
    }
```

  `isRestoreEnabled` (`:62-65`) additionally excludes `state.isRetrying`.
- [ ] **Step 6 — the screen.** `PaywallScreen` gains three defaulted parameters — `productsAvailable:
  Bool = true`, `isRetrying: Bool = false`, `retryAction: () -> Void = {}` — added to both the memberwise
  defaults and the explicit `init` (`:50-66`), **so the fixture route is byte-identical**. Then:
  `footnote` becomes `String?` and returns `nil` unless `productsAvailable`; the `Text(footnote)` at
  `:88-92` becomes `if let footnote { … }`; the plans block gets
  `.opacity(productsAvailable ? 1 : TitheOpacity.heavy).disabled(!productsAvailable)`; and a new
  `storeNotice` view is inserted where the footnote sat:

```swift
    /// Hunt #9 (2026-09-20). Both older paywalls name the condition and hand back a retry
    /// (`Screen13_Paywall.swift:223-240`, `PaywallView.swift:209-227`) — this one dimmed the CTA and
    /// said nothing. Same strings, the redesign's own quiet-action primitive, no failure colour.
    @ViewBuilder
    private var storeNotice: some View {
        if !productsAvailable {
            VStack(spacing: Metrics.noticeGap) {
                Text(Copy.storeUnreachable)
                    .font(TitheTypography.subtitleSmall)
                    .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                    .titheLineBox(.subtitleSmall)
                    .fixedSize(horizontal: false, vertical: true)
                    .onAppear { TitheAccessibility.announce(Copy.storeUnreachable) }
                TitheQuietTextButton(title: isRetrying ? Copy.retrying : Copy.retry, action: retryAction)
                    .disabled(isRetrying)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
```

  `Copy` (`:137-146`) gains the three shipped strings with their `Screen13_Paywall.swift:225,230`
  citations; `Metrics` gains `noticeGap: CGFloat = 10` (the shipped `VStack(spacing: 10)`,
  `Screen13_Paywall.swift:224`).
- [ ] **Step 7 — the flow.** `RedesignPaywallFlow` (`:28-41`) passes
  `productsAvailable: model.state.productsAvailable`, `isRetrying: model.state.isRetrying`,
  `retryAction: { Task { await model.retryProducts() } }`.
- [ ] **Step 8 — green.** `-only-testing` each of the three paywall test classes (executed > 0 each);
  all three mutants killed by their own assertions; Debug and Release builds; full suite once.
- [ ] **Step 9 — AFTER captures**, `-titheSeedPaywall ready` and `unavailable`, plus one mid-retry
  frame. **LOOK at all of them.** `paywall-ready-after.png` must be byte-identical to
  `paywall-ready-before.png` (`cmp`) — the Ready state is untouched by construction, and if it is not,
  the task stops and reports why.
- [ ] **Step 10 — register**, three rows, note `existing string, new surface — shipped at
  Screen13_Paywall.swift:225,230 and PaywallView.swift:212,217; hunt #9, 2026-09-20`.
- [ ] **Step 11 — founder sees the captures**, then two commits:
  `fix(paywall): the store-unreachable state is drawn, and no price is stated without a live product (hunt #9)`;
  `docs(register): three shipped paywall strings recorded on the redesign surface`.

---

# Task 4 — the Philanthropy surfaces tell the truth

**Value:** the charity round trip is #3 on the hunt's "most likely on the 2026-09-24 hardware walk"
list, and G16 is the one place a tap can close a gift no charity received.
**CHANGES WHAT A SCREEN DRAWS → worktree branch; captures to the founder.** ~5h.

**Files:** `Tithe/Screens/Redesign/ConsequenceScreens.swift`,
`Tithe/Screens/Redesign/Integration/RedesignExitChain.swift`,
`Tithe/Screens/Redesign/ObligationScreens.swift`,
`Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift`,
`Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift`,
`TitheTests/RedesignObligationMappingTests.swift`, `TitheTests/ObligationScreensPinTests.swift`,
`TitheTests/RedesignObligationFlowPinTests.swift`, the copy register.

**Hard gate held.** `ObligationPolicy.swift`, `SettlementService.swift`, `ConsequenceService.swift`,
`DonationService.swift` are **not edited** — the report proves it with `git diff --stat` and the digest
pin's own green result. The `attest` **policy** guard is **Proposal 2**; this task closes the **mapping**
half only, which is what a member's finger can reach.

**Strings reused — all existing, none new.** `"Settled. Nothing is carried."` (register row **149**,
`final`, `ConsequenceScreens.swift:209`); `CopyBank.Obligation.giveCTA` `"Give now"`
(`CopyBank.swift:1876`, drawn at `HomeView.swift:1103`); `CopyBank.Obligation.giveInstruction(amount:cause:)`
(`CopyBank.swift:1865`, drawn at `HomeView.swift:1393-1395`); `"Amount"` (already a `fulfillRows` label,
`RedesignObligationMapping.swift:101`). **Register rows: three, marked `existing string, new surface`.**
**Nothing is written** — the `.cause` arms *omit* the eyebrow, the sub and the footnote rather than
replacing them.

- [ ] **Step 1 — BEFORE captures.** Debug fixture routes for `conseqConfirm` and `fulfill` (and the
  seeded attest-visible variant, `ObligationSeed.forcesAttestVisible`,
  `RedesignFulfillFlow.swift:82-84`). Labelled.
- [ ] **Step 2 — failing pins.**

  `TitheTests/RedesignObligationMappingTests.swift`:

```swift
    /// Hunt #1, the mapping half (2026-09-20). The FD-123(b) conversion the founder ruled for the
    /// FUTURE path also opened "Confirm on my word" on a PHILANTHROPY obligation: past day 7 one tap
    /// would close a gift no charity received. The policy guard is a founder proposal
    /// (`ObligationPolicy.swift:176-177`, digest-pinned); this is the control the finger reaches.
    /// *** NAMED MUTANT (attest-offered-on-a-gift) — drop the `method` parameter's guard: dies on
    ///     the first assertion. ***
    func test_theWordIsNeverOfferedOnACharityObligation() {
        XCTAssertFalse(RedesignObligationMapping.attestVisible(method: .cause, capability: nil, windowHasPassed: true))
        XCTAssertFalse(RedesignObligationMapping.attestVisible(method: .cause, capability: .noDestination, windowHasPassed: true))
        // the Future rule is unchanged, case for case
        XCTAssertTrue(RedesignObligationMapping.attestVisible(method: .future, capability: nil, windowHasPassed: true))
        XCTAssertFalse(RedesignObligationMapping.attestVisible(method: .future, capability: nil, windowHasPassed: false))
        XCTAssertTrue(RedesignObligationMapping.attestVisible(method: .future, capability: .itemDisconnected, windowHasPassed: false))
        XCTAssertFalse(RedesignObligationMapping.attestVisible(method: .future, capability: .available, windowHasPassed: false))
    }

    /// Hunt #20. A charity obligation drew "Move it into your savings." / "From … Into …" /
    /// "I've made the transfer" and then opened Every.org. The shipped Home has branched on
    /// `.cause` since launch (`HomeView.swift:1103`, `:1393-1395`); the redesign's fulfil screen
    /// never did.
    /// *** NAMED MUTANT (fulfil-says-transfer-for-a-gift) — return the transfer CTA for `.cause`:
    ///     dies on the CTA assertion. ***
    func test_aCharityObligationIsDescribedInGivingWords() {
        let cause = RedesignObligationMapping.fulfillCopy(method: .cause, amount: 25, destination: "American Red Cross")
        XCTAssertEqual(cause.cta, CopyBank.Obligation.giveCTA)
        XCTAssertEqual(cause.headline, CopyBank.Obligation.giveInstruction(amount: 25, cause: "American Red Cross"))
        XCTAssertNil(cause.footnote, "Tithe does not watch a charity gift the way it watches a transfer")
        XCTAssertEqual(cause.rows.count, 1, "no From/Into account rows on a gift")
        let future = RedesignObligationMapping.fulfillCopy(method: .future, amount: 25, destination: "Savings")
        XCTAssertEqual(future.cta, FulfillScreen.Copy.cta, "the Future screen is untouched")
        XCTAssertNotNil(future.footnote)
    }
```

  `TitheTests/ObligationScreensPinTests.swift`:

```swift
    /// Hunt #17 (2026-09-20). `RedesignExitChain.consequenceNodeApplies` routes a COMPLETED charity
    /// donation to `ConsequenceConfirmScreen` (`:99-104`), whose eyebrow reads "Transfer pending"
    /// and whose sub reads "Tithe is watching for it." — of money already given. The settled sub is
    /// `ConsequenceCompletedScreen.Copy.sub`, register row 149, final.
    /// *** NAMED MUTANT (settled-gift-still-pending) — restore the unconditional eyebrow: dies on
    ///     the first assertion. ***
    func test_aSettledGiftIsNotAnnouncedAsPending() {
        let settled = ConsequenceConfirmScreen.copy(for: .completed, method: .cause)
        XCTAssertNil(settled.eyebrow, "nothing on this screen is pending")
        XCTAssertEqual(settled.sub, ConsequenceCompletedScreen.Copy.sub)
        let owed = ConsequenceConfirmScreen.copy(for: .owed, method: .future)
        XCTAssertEqual(owed.eyebrow, ConsequenceConfirmScreen.Copy.eyebrow)
        XCTAssertEqual(owed.sub, ConsequenceConfirmScreen.Copy.sub)
    }
```

  `TitheTests/RedesignObligationFlowPinTests.swift`:

```swift
    /// Hunt #18 (2026-09-20). With no charity chosen, `SettlementService.settle` returns
    /// `.failed("Could not open donation flow")` (`:358-370`) and Home renders
    /// `CopyBank.Obligation.checkFailedNotice` — "Couldn't check just now.", where nothing was
    /// checked and there is no route to the picker. The guard moves BEFORE the rail, in the UI,
    /// so no money-path file changes: the picker that already exists
    /// (`SettingsView.swift:1005-1006`) is presented instead.
    /// *** NAMED MUTANT (gift-with-no-cause-reaches-the-rail) — remove the guard: dies here. ***
    func test_aGiftWithNoCauseChosenOpensThePickerInsteadOfTheRail() throws {
        XCTAssertTrue(RedesignFulfillFlow.needsCauseBeforeGiving(method: .cause, hasSelectedCharity: false))
        XCTAssertFalse(RedesignFulfillFlow.needsCauseBeforeGiving(method: .cause, hasSelectedCharity: true))
        XCTAssertFalse(RedesignFulfillFlow.needsCauseBeforeGiving(method: .future, hasSelectedCharity: false))
        let flow = try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift")
        XCTAssertTrue(flow.contains("Screen9C_CharityPicker(settingsMode: true)"),
                      "the route is the picker that already ships")
    }
```

- [ ] **Step 3 — red** for all three classes; output and executed counts recorded.
- [ ] **Step 4 — the terminal (hunt #17).** In `ConsequenceScreens.swift`, make
  `ConsequenceConfirmScreen`'s eyebrow and sub injected with defaults that reproduce today exactly:
  `var eyebrow: String? = Copy.eyebrow`, `var sub: String = Copy.sub`; the eyebrow's `Text` becomes
  `if let eyebrow { … }` (removing the `Text` **and** its `Spacer`). Add the pure resolver the pin
  calls:

```swift
    /// Hunt #17 (2026-09-20). A Future exit ends `.owed` and the eyebrow earns its place
    /// (nothing else says the transfer has not settled). A charity exit that reaches this node is
    /// `.completed` — the gift is made, so "Transfer pending"/"Tithe is watching for it." are both
    /// false. The settled words already exist: `ConsequenceCompletedScreen.Copy.sub`, register row
    /// 149, final. No string is written; the eyebrow is simply not drawn.
    static func copy(for outcome: ConsequenceOutcome, method: TitheMethod?) -> (eyebrow: String?, sub: String) {
        if method == .cause && outcome == .completed {
            return (nil, ConsequenceCompletedScreen.Copy.sub)
        }
        return (Copy.eyebrow, Copy.sub)
    }
```

  `RedesignExitChain.consequenceConfirm` (`:106-117`) passes both through. The routing table
  (`:99-104`) is **unchanged**.
- [ ] **Step 5 — the fulfil screen (hunt #20).** In `RedesignObligationMapping`, add one pure resolver
  beside `fulfillRows` (`:96`):

```swift
    /// Hunt #20 (2026-09-20). The shipped Home branches on `.cause` for both its CTA and its note
    /// (`HomeView.swift:1103`, `:1393-1395`); the redesign's fulfil screen described every
    /// obligation as a bank transfer. Existing strings only — the gift arm OMITS the sub, the
    /// account rows and the footnote rather than replacing them (nothing is written).
    static func fulfillCopy(method: TitheMethod, amount: Int, destination: String)
        -> (headline: String, sub: String?, rows: [TitheMoveRows.Row], footnote: String?, cta: String) {
        guard method == .cause else { return (…the existing linked/notLinked values…) }
        return (headline: CopyBank.Obligation.giveInstruction(amount: amount, cause: destination),
                sub: nil,
                rows: [.init("Amount", LedgerNarrative.formatDollars(Double(amount)))],
                footnote: nil,
                cta: CopyBank.Obligation.giveCTA)
    }
```

  `FulfillScreen` gains `var headlineOverride: String? = nil`, `var footnoteVisible: Bool = true`,
  `var ctaOverride: String? = nil` — all defaulted so the fixture route is byte-identical — and draws
  `headlineOverride ?? Copy.headline(for: linkState)`, `if footnoteVisible { Text(Copy.footnote) … }`,
  `TithePillButton(ctaOverride ?? Copy.cta, …)`. `RedesignFulfillFlow` (`:30-68`) feeds them from
  `fulfillCopy`.
- [ ] **Step 6 — the word (hunt #1, mapping half).** `attestVisible` gains a `method` parameter as its
  first argument, with `guard method == .future else { return false }` at the top; the existing rule
  below is untouched. `RedesignFulfillFlow.attestVisible` (`:81-93`) passes `record.method`. Its doc
  comment gains a dated sentence naming hunt #1 and pointing at Proposal 2 for the policy half.
- [ ] **Step 7 — the cause guard (hunt #18).** In `RedesignFulfillFlow`, add
  `@EnvironmentObject var donationService: DonationService` (Gate 1's modifier chain already injects
  it — `RedesignOnboardingContainerView.swift:21` reads the same instance), the pure predicate the pin
  calls, a `@State private var isPresentingCausePicker = false`, and a `.sheet` presenting
  `Screen9C_CharityPicker(settingsMode: true)`. `claim()` (`:96-107`) opens with
  `if Self.needsCauseBeforeGiving(method: record.method, hasSelectedCharity: donationService.selectedCharity != nil) { isPresentingCausePicker = true; return }`
  — **before** `settlementService.settle`, so no money-path file is reached and none is edited.
  **`HomeView.applyObligationResult` is deliberately NOT edited**: the fix belongs where the fact is
  known, one layer earlier, and that keeps this task out of the 21-site flag file entirely.
  The residual (the pre-flag shipped route still maps this `.failed` to the witness line) is recorded
  under **Proposal 5**.
- [ ] **Step 8 — green.** `-only-testing` each of the three classes (executed > 0 each), plus
  `RedesignObligationFlowPinTests`, `ObligationPolicyTests`, `SettlementWitnessTests`,
  `MoneyPathDigestPinTests` (**must be green — it proves no pinned file moved**); all four mutants
  killed by their own assertions; Debug and Release builds; full suite once.
- [ ] **Step 9 — AFTER captures**: `conseqConfirm` Future (must be byte-identical, `cmp`),
  `conseqConfirm` cause-completed, `fulfill` Future linked (byte-identical), `fulfill` cause,
  `fulfill` cause with the picker presented. **LOOK at all of them.**
- [ ] **Step 10 — register**, three rows, note `existing string, new surface — row 149 /
  CopyBank.swift:1865,1876 shipped at HomeView.swift:1103,1393; hunt #17/#20, 2026-09-20`.
- [ ] **Step 11 — founder sees the captures**, then two commits:
  `fix(philanthropy): a settled gift reads settled, a gift is described in giving words, and the word is never offered on one (hunt #17, #20, #1 mapping half)`;
  `docs(register): three existing strings recorded on the fulfil and confirm surfaces`.

---

# Task 5 — a failed habits write is visible, and never eats what the member typed

**Value:** the Habits tab is a daily surface; a write that silently does nothing teaches a member the
app is broken. **Not screen-changing** (the unreadable state already exists and is already drawn) —
behaviour changes **only on a failure**, which cannot be captured without a failing store, so unit
tests carry it. **Lane.** ~2h.

**Files:** `Tithe/Screens/Redesign/Integration/RedesignHabitsFlow.swift`,
`TitheTests/RedesignHabitsFlowPinTests.swift`. **Strings: none** — the unreadable screen's own copy
already exists (`RedesignHabitsScreen.Copy.unreadableCta`, register row 250, `final`).

- [ ] **Step 1 — failing pin**, `TitheTests/RedesignHabitsFlowPinTests.swift`:

```swift
    /// Hunt #16 (2026-09-20). Four catch arms logged and nothing else
    /// (`RedesignHabitsFlow.swift:453, 476, 503, 615`): the row did not move, no haptic fired, and
    /// `addCustomHabit` cleared `customText`/`customCue` UNCONDITIONALLY at `:505-506`, so a failed
    /// write ate what the member had typed. The flow already owns the state that says so
    /// (`isUnreadable`, `:66`, drawn since the habits plan).
    /// *** NAMED MUTANT (habits-failure-is-a-log-line) — restore a bare `TitheLog…error` catch with
    ///     no `isUnreadable = true`: dies on the first assertion. ***
    /// *** NAMED MUTANT (habits-eats-your-typing) — move `customText = ""` back above the guard:
    ///     dies on the second. ***
    func test_aFailedHabitWriteIsSeenAndKeepsWhatTheMemberTyped() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/Integration/RedesignHabitsFlow.swift"))
        // every catch that follows a RedesignHabitsWrites call raises the unreadable state
        let catches = code.components(separatedBy: "} catch {").dropFirst()
        for (i, arm) in catches.enumerated() where arm.contains("RedesignHabitsFlow:") {
            XCTAssertTrue(arm.prefix(400).contains("setUnreadable()"),
                          "catch arm \(i) still only logs")
        }
        XCTAssertTrue(code.contains("private func setUnreadable()"), "one named place, not five copies")
        XCTAssertFalse(code.contains("""
        }
        customText = ""
        """), "the field is cleared only after a write that succeeded")
        XCTAssertTrue(code.contains("guard wroteSuccessfully else { return }"),
                      "a failed add keeps the member's text on screen")
    }
```

- [ ] **Step 2 — red**, recorded, executed count > 0.
- [ ] **Step 3 — implement.** Add one named place:

```swift
    /// Hunt #16 (2026-09-20). A write that failed is a store that cannot be read, which is the
    /// unreadable screen's own fact — the same conclusion `reload()`'s catch already reaches
    /// (`:274-277`). One place, so the five arms cannot drift apart. No haptic: nothing happened,
    /// and a haptic would acknowledge an act that did not land (Do-NOT #7, as amended).
    private func setUnreadable() {
        isUnreadable = true
        screen = RedesignHabitsResolver.resolve(isUnreadable: true, activeCount: records.count)
    }
```

  Call it from the catch arms at `:453`, `:476`, `:503`, `:615` (and `:606`, `applyProposalCues`),
  keeping each existing `TitheLog.general.error` line. In `addCustomHabit` (`:497-513`) capture the
  outcome — `var wroteSuccessfully = true` set `false` in the catch — and guard the two clears:

```swift
        guard wroteSuccessfully else { reload(); return }   // the member's typing stays on screen
        customText = ""
        customCue = ""
```

  `toggleLibrary`'s `TitheHaptics.play(.selection)` (`:494`) moves **inside** the `do` block, so a
  failed toggle does not feel like a success.
- [ ] **Step 4 — green.** `-only-testing:TitheTests/RedesignHabitsFlowPinTests` (> 0 executed), plus
  `RedesignHabitsWritesTests`, `RedesignHabitsMappingTests`, `HabitsIsolationTests`; both mutants
  killed by their own assertions; Debug and Release builds; full suite once.
- [ ] **Step 5 — commit.**
  `fix(habits): a failed write raises the unreadable state and never clears what the member typed (hunt #16)`.

---

# Task 6 — the four small silences: notifications, the empty app selection, the second refusal, the refused block

**Value:** four defects that each leave a member with a state they cannot explain, all no-string.
**Not screen-changing** — every surface drawn already exists; what changes is whether it is reached.
**Lane.** ~4h.

**Files:** `Tithe/Services/NotificationService.swift`,
`Tithe/Screens/Redesign/Integration/RedesignAppSelectionFlow.swift`, `Tithe/Screens/Home/HomeView.swift`
(**flag-site file — the redesign arm, inside the existing `#if REDESIGN_ENABLED` at `:918`; no site
added or removed**), `TitheTests/NotificationServiceTests.swift`,
`TitheTests/RedesignAppSelectionFlowTests.swift`, `TitheTests/ScheduleServiceTests.swift`.
**Strings: none.** `CopyBank.Obligation.refusalNotice` (`CopyBank.swift:1873`) is already the line Home
draws for this exact case (`HomeView.swift:920`).

**Ordering against the FD-103 plan.** `.planning/plans/2026-09-20-fitness-start-and-health.md` Task 1
rewrites `SessionSetupView.canStart` (`:130-136`) to `durationMinutes > 0` and moves the apps
precondition into `startTapAction`. It edits `SessionSetupView.swift`; this task edits
`RedesignAppSelectionFlow.swift` — **different files, no conflict**. They share one fact:
`BlockedApps.hasSomethingToShield` over `AppGroup.Keys.blockedAppsData`. **Either order works, and they
compose:** once an empty selection persists (here), `hasApps` is honestly false, and the FD-103 gate
answers the tap with the picker instead of a dead grey button. **If both run the same day, land FD-103
Task 1 first** so its own before/after captures are measured against today's persistence behaviour, not
a changed one.

- [ ] **Step 1 — failing pins.**

  `TitheTests/NotificationServiceTests.swift`:

```swift
    /// Hunt #11 and #22 (2026-09-20). `addRequest` called `add(request)` with no completion handler
    /// (`NotificationService.swift:40-42`), so a member who revoked notifications kept creating
    /// reminders that never scheduled and nothing ever said so; and the trial-reminder latch
    /// (`:256`) was set even when every add was rejected, so the app never tried again.
    /// *** NAMED MUTANT (notification-add-is-fire-and-forget) — drop the completion handler: dies
    ///     on the first assertion. ***
    /// *** NAMED MUTANT (trial-latch-set-unauthorised) — set the latch unconditionally: dies on the
    ///     latch assertion. ***
    func test_notificationSchedulingFailuresAreSeenAndTheLatchWaitsForAuthorisation() throws {
        let source = try String(contentsOf: repoRoot.appendingPathComponent("Tithe/Services/NotificationService.swift"), encoding: .utf8)
        XCTAssertTrue(source.contains("add(request) { error in"), "the completion handler is the only way to know")
        XCTAssertTrue(source.contains("guard isAuthorized else { return }"),
                      "the latch is not set for adds that were never accepted")
        // behavioural half, against the recording fake the suite already uses
        let center = RecordingNotificationCenter()          // existing helper in this file
        let service = NotificationService(center: center)
        service.isAuthorized = false
        service.scheduleTrialEndReminders(trialExpirationDate: .now.addingTimeInterval(86_400 * 14))
        XCTAssertFalse(UserDefaults.standard.bool(forKey: AppGroup.Keys.upsellNotificationsScheduled))
    }
```

  `TitheTests/RedesignAppSelectionFlowTests.swift`:

```swift
    /// Hunt #23 (2026-09-20). `onChange(of: selection)` persisted only when the new selection had
    /// something to shield (`RedesignAppSelectionFlow.swift:38-40`), so deselecting everything left
    /// the OLD selection on file: the screen said "choose" while a session still shielded
    /// yesterday's apps. An empty selection is a decision and is persisted.
    /// *** NAMED MUTANT (empty-selection-discarded) — restore the `!= .choose` guard: dies here. ***
    func test_anEmptySelectionIsPersistedLikeAnyOther() {
        let defaults = UserDefaults(suiteName: "test.\(#function)")!
        defaults.removePersistentDomain(forName: "test.\(#function)")
        RedesignAppSelectionFlow.persist(ScreenFixtures.nonEmptyFamilySelection, into: defaults)
        XCTAssertNotNil(defaults.data(forKey: AppGroup.Keys.blockedAppsData))
        RedesignAppSelectionFlow.persist(FamilyActivitySelection(), into: defaults)
        let back = RedesignAppSelectionFlow.load(from: defaults)
        XCTAssertFalse(BlockedApps.hasSomethingToShield(back ?? FamilyActivitySelection()),
                       "the empty selection the member just made is what is on file")
    }
```

  `TitheTests/ScheduleServiceTests.swift`:

```swift
    /// Hunt #21 and #13 (2026-09-20). Home's refusal notice hangs off
    /// `.onChange(of: sessionService.lastStartRefusal)` (`HomeView.swift:919-921`), which does not
    /// fire when a second identical refusal leaves the value unchanged; and a refused scheduled-block
    /// adoption (`ScheduleService.swift:280-282`) was a log line. `startSession` sets
    /// `.obligationOutstanding` (`SessionService.swift:263`), so the block case rides the SAME notice
    /// once the re-arm exists — the line is true for it ("Your Tithe is due. Reclaiming starts again
    /// once you move it.": the block did not start, and the reason is the outstanding Tithe).
    /// *** NAMED MUTANT (refusal-notice-fires-once) — remove the counter from the observed value:
    ///     dies on the second-refusal assertion. ***
    func test_aSecondIdenticalRefusalRaisesTheNoticeAgain() {
        var raised: [String] = []
        let arm = HomeView.refusalNoticeArm(previous: nil, refusal: .obligationOutstanding, count: 1)
        XCTAssertEqual(arm, CopyBank.Obligation.refusalNotice); raised.append(arm!)
        XCTAssertEqual(HomeView.refusalNoticeArm(previous: .obligationOutstanding, refusal: .obligationOutstanding, count: 2),
                       CopyBank.Obligation.refusalNotice, "the same refusal, a second time, still says so")
        XCTAssertNil(HomeView.refusalNoticeArm(previous: .obligationOutstanding, refusal: nil, count: 2))
        XCTAssertEqual(raised.count, 1)
    }
```

- [ ] **Step 2 — red** for all three classes, recorded, executed counts > 0.
- [ ] **Step 3 — notifications.** `NotificationService.swift:40-42`:

```swift
    func addRequest(_ request: UNNotificationRequest) {
        // Hunt #11 (2026-09-20). `add(_:)` without a completion handler discards the error, so a
        // member who revoked notifications kept creating reminders that never scheduled and no
        // one — not even the log — knew.
        add(request) { error in
            if let error {
                TitheLog.general.error("NotificationService: a reminder could not be scheduled — \(error.localizedDescription, privacy: .public)")
            }
        }
    }
```

  (`error.localizedDescription` for a `UNError` carries no personal data; the request's own content is
  **not** logged.) Then gate the latch at `:256` behind `isAuthorized`, and add the same guard at the
  top of the scheduling function so nothing is enqueued that cannot fire.
- [ ] **Step 4 — app selection.** `RedesignAppSelectionFlow.swift:38-40` becomes
  `.onChange(of: selection) { _, new in Self.persist(new, into: defaults) }`, with a dated comment
  naming hunt #23 and stating what the empty case now means downstream:
  `BlockedApps.hasSomethingToShield` goes false, `SessionSetupView.canStart` (`:130-136`) refuses the
  start on device, and — once the FD-103 plan lands — `startTapAction` answers the tap with the picker.
  The simulator escape hatch (`:41-56`) is **untouched**.
- [ ] **Step 5 — the refusal re-arm.** In `HomeView.swift`, add a private `@State private var
  startRefusalCount = 0` and a pure arm the pin calls:

```swift
    /// Hunt #21 (2026-09-20). `lastStartRefusal` does not change on a second identical refusal, so
    /// the `.onChange` below never fired twice and the member's second attempt was met with silence.
    /// The observed value carries a monotonically increasing count, so identical refusals are
    /// distinct events. Pure, so it is pinned without a view.
    static func refusalNoticeArm(previous: SessionService.StartRefusal?, refusal: SessionService.StartRefusal?, count: Int) -> String? {
        guard refusal == .obligationOutstanding else { return nil }
        return CopyBank.Obligation.refusalNotice
    }
```

  and change the **existing** observer inside `#if REDESIGN_ENABLED` (`:918-923`) to observe the pair —
  `.onChange(of: sessionService.startRefusalTick)` if the engine already exposes one, **otherwise** an
  `.onReceive` of `sessionService.objectWillChange` is **not** acceptable; instead observe
  `lastStartRefusal` as today **and** re-check it when the setup cover closes
  (`showingSetup`/`sessionCoverHidden`), which is the hunt's own recommended fix and needs no
  `SessionService` change. **`SessionService.swift` is hard-gated and is not edited.** The bare `#else`
  at `:922-923` stays bare. Flag-site count re-measured in the report: **still 34**. **CORRECTED
  2026-09-20 (whole-plan review F5, fix wave): the true count, by the pin's own rule, is 32 — see
  the flag-site budget correction above.**
- [ ] **Step 6 — the refused block.** `ScheduleService.swift:280-282` keeps its log and, beside it,
  records the refusal where Home can see it — the service already owns `AppGroup.defaults`; write
  `AppGroup.Keys.lastAdoptionRefusalAt` (a new key in `AppGroup.swift`, not a new flag site) and have
  Home's re-check read it. **Before reusing the notice, the implementer states in the report why
  `CopyBank.Obligation.refusalNotice` is true for this case** — the block did not start, the reason is
  the outstanding Tithe, and reclaiming does resume once it moves. If the implementer concludes the
  line is **not** true for a refusal that is `.lifecycleInProgress` rather than
  `.obligationOutstanding`, that arm draws **nothing** and is recorded under Carried.
- [ ] **Step 7 — green.** `-only-testing` each of the three classes (> 0 each), plus
  `AppSelectionScreenPinTests`, `ScheduleAdoptionTests`, `RedesignHomeFlowPinTests`,
  `RedesignFlagPinTests`; all four mutants killed by their own assertions; Debug and Release builds;
  full suite once.
- [ ] **Step 8 — measured flag sites**, pasted into the report:
  `grep -rc "#if REDESIGN_ENABLED" Tithe --include='*.swift'` must still read 9/21/3/1 = **34**.
  **CORRECTED 2026-09-20 (whole-plan review F5, fix wave): `grep -rc` counts comment mentions
  alongside directives; by the pin's own rule the true count is 8/21/3/0 = 32.**
- [ ] **Step 9 — commit.**
  `fix(silences): notification failures are logged, an empty app selection persists, a repeat start refusal re-arms, a refused block adoption reaches the notice (hunt #11, #22, #23, #21, #13)`.

---

# Task 7 — the tap-target lint comes back, and four silent decode arms get a log line

**Value:** the lint is the only automated guard against a sub-44pt control landing before submission
(score #10); the decode arms are the difference between a diagnosable and an undiagnosable failure on
the 09-24 hardware walk. **Not screen-changing. Lane.** ~3h.

**Files:** `TitheTests/RedesignDesignLinterTests.swift`, `Tithe/Services/WitnessCheckService.swift`,
`TitheTests/WitnessCheckServiceTests.swift`. **Strings: none.**

**Gate check, recorded in the report:** `WitnessCheckService.swift` is **not** in
`MoneyPathDigestPinTests.pinned` (`:22-36` — verified 2026-09-20: the eleven are `SettlementService`,
`ConsequenceService`, `ConsequenceStore`, `ObligationPolicy`, `ObligationSurface`, `DonationService`,
`LinkedAccountStore`, `FitnessExitDecisionView`, `ConsequenceRecord`, `BankConnectionService`,
`WitnessRule`). This task **adds log lines only** — no return value, no arm, no mapping changes.

- [ ] **Step 1 — failing pins.**

  `TitheTests/RedesignDesignLinterTests.swift`, replacing the removed rule's comment (`:304-315`):

```swift
    // MARK: - Rule 6 · tap targets (restored 2026-09-20, FD-125(a) / score #10)
    //
    // The rule was removed when its single subject (the sign-in password reveal) was deleted with
    // the dead email form. It comes back as a SWEEP rather than a single-subject assertion: any
    // interactive control in the redesign directories that pins itself to an explicit frame under
    // 44pt fails, with today's known exceptions allow-listed by name. The allow-list may only
    // shrink.
    /// *** NAMED MUTANT (tap-target-under-44) — add `.frame(width: 32, height: 32)` to a `Button`
    ///     in `Tithe/Components/Redesign/`: dies on the sweep's assertion. ***
    func test_noInteractiveControlPinsItselfUnderFortyFourPoints() throws {
        let dirs = ["Tithe/Screens/Redesign", "Tithe/Components/Redesign"]
        let allowed: Set<String> = [ /* measured at red — each entry names file:symbol and why */ ]
        var offenders: [String] = []
        for dir in dirs {
            for file in try RedesignSourceScan.swiftFiles(in: dir) {
                let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile(file))
                for match in RedesignSourceScan.frames(in: code) where match.isInteractive {
                    if (match.width.map { $0 < 44 } ?? false) || (match.height.map { $0 < 44 } ?? false) {
                        offenders.append("\(file):\(match.symbol) \(match.width ?? -1)x\(match.height ?? -1)")
                    }
                }
            }
        }
        XCTAssertEqual(Set(offenders).subtracting(allowed), [],
                       "interactive controls under 44pt: \(offenders.sorted())")
    }
```

  **The allow-list is populated at red from the measured output and nowhere else** — an entry invented
  before the sweep has run is a guess. If `RedesignSourceScan` has no `frames(in:)`, the implementer
  adds a small regex helper in the **test** target (never in app code) and documents its limits in the
  test's own comment: it sees `.frame(width:height:)` literals on or near a `Button` /
  `TitheQuietLink` / `TitheQuietTextButton` / `.onTapGesture`; it does not see computed sizes, nor
  `.contentShape` expansions, nor a hit region widened by padding. Say so out loud.

  `TitheTests/WitnessCheckServiceTests.swift`:

```swift
    /// Hunt #5(a) (2026-09-20). `decode` has four `.unknown` arms (`:49-51`, `:58-62`, `:74-77`,
    /// `:80-82`) and logged none of them, so an undecodable server MATCH — after which the cursor
    /// has already advanced and the credit is consumed — left no trace anywhere. Log lines only:
    /// mapping `.unknown` to `.failed` lives in `SettlementService.swift:238`, which is
    /// digest-pinned and is a founder proposal.
    /// *** NAMED MUTANT (unknown-arm-silent) — delete the log from the malformed-match arm: dies
    ///     on that arm's assertion. ***
    func test_everyUnknownDecodeArmLeavesATrace() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Services/WitnessCheckService.swift"))
        let arms = code.components(separatedBy: "outcome: .unknown(").dropFirst()
        XCTAssertEqual(arms.count, 4, "the premise: four arms answer unknown")
        for (i, arm) in arms.enumerated() {
            let window = String(code.prefix(while: { _ in true }))   // see helper note
            XCTAssertTrue(arm.prefix(200).contains("TitheLog") || window.contains("logUnknown("),
                          "arm \(i) answers unknown in silence")
        }
        XCTAssertTrue(code.contains("private static func logUnknown("), "one named place, four callers")
        // no personal data: the log takes the outcome STRING and nothing from the payload
        XCTAssertFalse(code.contains("logUnknown(dict"), "the payload never reaches the log")
        // behaviour is unchanged
        let r = WitnessCheckService.decode(["outcome": "match"])       // malformed: no `match` key
        XCTAssertEqual(r.outcome, .unknown("match"))
        XCTAssertEqual(r.capability, .available)
    }
```

- [ ] **Step 2 — red** for both classes; record the sweep's measured offender list verbatim — **that
  list is the allow-list's only source**.
- [ ] **Step 3 — implement the lint.** Populate the allow-list from Step 2's output; each entry carries
  a one-line reason. If the sweep finds an offender that is a genuine defect, it is **not**
  allow-listed — it is fixed in this task if the fix is a frame change on a redesign primitive with no
  visual consequence at 100% text, and otherwise recorded under Carried with a capture.
- [ ] **Step 4 — implement the log.** In `WitnessCheckService`:

```swift
    /// Hunt #5(a) (2026-09-20). An undecodable answer is the one place this service can be wrong
    /// without anyone knowing: the cursor has already advanced, the billed refresh is spent, and
    /// the member's window keeps running. `.error` because it is one. The OUTCOME STRING only —
    /// never the payload, which carries amounts and account facts.
    private static func logUnknown(_ outcome: String, at site: StaticString) {
        TitheLog.general.error("WitnessCheckService: undecodable answer '\(outcome, privacy: .public)' at \(String(describing: site), privacy: .public)")
    }
```

  Call it from all four arms (`:49-51`, `:58-62`, `:74-77`, `:80-82`), passing `#function`-style site
  labels. **No return value and no arm changes** — `git diff` proves the four `WitnessCheckResponse(…)`
  expressions are byte-identical.
- [ ] **Step 5 — green.** `-only-testing:TitheTests/RedesignDesignLinterTests` and
  `…/WitnessCheckServiceTests` (> 0 each), plus `SettlementWitnessTests`, `WitnessRuleTests`,
  `MoneyPathDigestPinTests`; both mutants killed by their own assertions; Debug and Release builds;
  full suite once.
- [ ] **Step 6 — commit.**
  `test(lint): Rule 6 returns as a 44pt sweep with a measured allow-list; fix(witness): the four unknown decode arms leave a trace (score #10, hunt #5a)`.

---

# Task 8 — the Firestore rules let the first sign-in create its own profile

**Value:** the first write a new member's app makes is denied today, so invites fall back to
"Tithe User". **Not screen-changing. Lane. Test-first, and the founder deploys.** ~3h.

**Files:** `backend/firestore.rules`, `backend/firestore-rules-tests/users.rules.test.js` (new — this is
a **JS** file, not a Swift test, so `project.pbxproj` is **not** involved), possibly
`backend/firestore-rules-tests/package.json`. **Strings: none.**

- [ ] **Step 1 — recon, recorded.** Confirm the client is the writer, not a trigger:

```bash
cd /Users/irelandmcgill/Tithe
sed -n '303,365p' Tithe/Services/AuthService.swift        # createUserProfile → getDocument → setData
grep -rn "collection(\"users\")" backend/functions/index.js | head -20
grep -rn "onCreate\|beforeUserCreated\|auth.user()" backend/functions/index.js | head
```

  Planner's finding at `1c2344c`: **the client creates it** — `AuthService.swift:352` builds the ref,
  `:354-355` reads and guards on `doc.exists == false`, `:356-360` calls `setData` with
  `displayName` / `email` / `createdAt`, and `:361-363` swallows the failure into a log line. The
  implementer confirms no Cloud Function also creates it before writing the rule.
- [ ] **Step 2 — can the suite run here? Record the answer honestly.** Planner's measurement at
  `1c2344c`, to be re-run:

```bash
ls backend/firestore-rules-tests/node_modules 2>/dev/null || echo "node_modules ABSENT"
command -v firebase || echo "firebase CLI not on PATH"
ls ~/.cache/firebase/emulators 2>/dev/null || echo "no emulator cache"
/usr/bin/java -version 2>&1 | head -2
```

  **All four came back negative: no `node_modules`, no `firebase` CLI, no emulator cache, and no Java
  runtime — and the Firestore emulator is a Java process.** So **this task cannot execute its own
  test in this environment.** It is written anyway, red-by-construction is proven by reading, and the
  founder is handed the exact commands:

```bash
# one-time, on the founder's machine (network + Java required)
brew install openjdk                       # or any JDK 11+
npm install -g firebase-tools
cd /Users/irelandmcgill/Tithe/backend/firestore-rules-tests && npm install
# then, from backend/
cd /Users/irelandmcgill/Tithe/backend
firebase emulators:exec --only firestore "cd firestore-rules-tests && npm test"
```

  **The task's report says, in plain words, that the rule change is verified by reading and by the test
  it ships, and NOT by execution.** No green is claimed that was not observed.
- [ ] **Step 3 — the failing test**, `backend/firestore-rules-tests/users.rules.test.js`, in the shape
  `sharedMoments.rules.test.js` already uses (`@firebase/rules-unit-testing`,
  `initializeTestEnvironment`, `assertSucceeds` / `assertFails`):

```js
// FD-127(5), 2026-09-20. `firestore.rules:36-37` has no create branch: on a create `resource` is
// null, so `request.resource.data.diff(resource.data)` errors and the write is DENIED. The first
// sign-in mirror (AuthService.swift:352-360) therefore fails silently and invites fall back to
// "Tithe User".
// *** NAMED MUTANT (users-create-branch-gone) — delete the `allow create` rule: dies on the first
//     assertion below. ***
describe('users/{uid}', () => {
  it('lets a member create their own profile on first sign-in', async () => {
    const db = testEnv.authenticatedContext('alice').firestore();
    await assertSucceeds(setDoc(doc(db, 'users/alice'), {
      displayName: 'Alice', email: 'a@example.com', createdAt: serverTimestamp(),
    }));
  });
  it('still refuses a create that carries a server-managed field', async () => {
    const db = testEnv.authenticatedContext('bob').firestore();
    await assertFails(setDoc(doc(db, 'users/bob'), { displayName: 'Bob', titheAmount: 1 }));
    await assertFails(setDoc(doc(db, 'users/bob'), { displayName: 'Bob', isInSession: true }));
  });
  it('still refuses another member\'s document', async () => {
    const db = testEnv.authenticatedContext('bob').firestore();
    await assertFails(setDoc(doc(db, 'users/alice'), { displayName: 'Mallory' }));
  });
  it('leaves the update blocklist exactly as it was', async () => {
    await testEnv.withSecurityRulesDisabled(async (ctx) =>
      setDoc(doc(ctx.firestore(), 'users/carol'), { displayName: 'Carol', isInSession: false }));
    const db = testEnv.authenticatedContext('carol').firestore();
    await assertSucceeds(updateDoc(doc(db, 'users/carol'), { displayName: 'Carol R' }));
    await assertFails(updateDoc(doc(db, 'users/carol'), { isInSession: true }));
  });
});
```

- [ ] **Step 4 — the rule.** Split `allow write` (`backend/firestore.rules:36-51`) into `create` and
  `update`, **keeping the update expression byte-identical** and giving create the same blocklist
  evaluated against `request.resource.data.keys()` (on a create every key is an affected key, so the
  two say the same thing without touching the null `resource`):

```
      // FD-127(5), 2026-09-20. `resource` is null on a create, so `diff(resource.data)` ERRORS and
      // the write is denied — the first-sign-in mirror (AuthService.swift:352-360) never landed and
      // invites fell back to "Tithe User". The blocklist is unchanged; on a create it is evaluated
      // against the document's own keys, which is what "the fields this write changes" means there.
      allow create: if request.auth.uid == uid
        && !request.resource.data.keys().hasAny([ <the same list, verbatim> ]);
      allow update: if request.auth.uid == uid
        && !request.resource.data.diff(resource.data).affectedKeys().hasAny([ <unchanged> ]);
      allow delete: if false;
```

  **The list is copied verbatim, not retyped** — a `diff` of the two blocks must show only the
  `create`/`update`/`delete` keyword lines.
- [ ] **Step 5 — verification, and its limits.** If Step 2's tooling is present, run the emulator
  command and paste the result. If it is not, the report says **"not executed here"** in those words,
  pastes the rule diff, and states which of the four cases each clause covers by reading. **No claim of
  a passing suite.**
- [ ] **Step 6 — hand the founder the deploy.** The report ends with, verbatim and unexecuted:
  `cd /Users/irelandmcgill/Tithe/backend && firebase deploy --only firestore:rules`. **The agent never
  deploys.** `backend/functions/DEPLOYED.md` is stamped by whoever deploys, not by this task.
- [ ] **Step 7 — commit.**
  `fix(rules): users/{uid} gains a create branch so the first sign-in mirror lands (FD-127(5))` — the
  body states that the test ships and, if so, that it was not executed in this environment and why.

---

# Close-out

- [ ] Re-measure the flag sites (must be **34**: 9/21/3/1) and paste the grep. **CORRECTED
  2026-09-20 (whole-plan review F5, fix wave): 9/21/3/1 = 34 double-counts two comment mentions;
  by the pin's own rule (`^\s*#if REDESIGN_ENABLED`) the true count is 8/21/3/0 = 32.**
- [ ] Run the full suite once on the lane; record the executed total; **bump `MIN_IOS_TESTS` once**, in
  its own `chore(gate):` commit, to the measured number, with a `scripts/ship-check-history.md` entry
  giving the arithmetic (2597 at `8c24b51` + 1 landed since + N added by this plan = the measured
  total).
- [ ] Run `bash scripts/ship-check.sh` and paste the result.
- [ ] Append a dated line to `.planning/STATUS.md` (**edit in place — never a new status doc**) and to
  `.planning/.continue-here.md`.
- [ ] Append to `FOUNDER-OPEN-DECISIONS.md` FD-128 a dated close-out naming which hunt findings this
  plan closed, and **file the fourteen proposals below**.

---

# Proposals for the founder

**Decision 1 comes first** — it is the likeliest rejection after the review notes, and it needs one word.

1. **App Review 3.1.2 — Terms and Privacy on the paywall, and the trial promise.** `PaywallScreen` shows
   price, period and renewal (`:113-117`) but **no Terms or Privacy link before purchase**; the shipped
   lapsed-gate paywall has both (`Tithe/Screens/Paywall/PaywallView.swift:95, 100`, opening
   `TermsOfServiceView` / `PrivacyPolicyView` as sheets, `:203-214`). The same screen says "Fourteen
   days free" unconditionally while `SubscriptionService.isEligibleForTrial` (`:208-220`) is read only
   by the old `PaywallView.swift:183`, so a returning member is promised a trial StoreKit will not give.
   **Smallest change:** two `QuietAction`-class text links under the footnote using the shipped labels
   verbatim, presented as the shipped sheets; and the footnote's first sentence gated on
   `isEligibleForTrial`, which requires a founder-approved wording for the ineligible case (a string,
   hence the word). FD-128(c); score #2 and #3.
2. **Hunt #1, policy half.** `ObligationPolicy.attest` (`:176-177`) allows the word on any method once
   the window has passed. **Smallest change:** `guard record.method == .future` at the top of `attest`,
   `ObligationPolicy.swift` re-pinned in the conversion commit. Task 4 already hides the control; this
   closes the policy behind it.
3. **Hunt #2.** `ConsequenceService.swift:392` — the 5-minute donation timeout calls `reset()`, tearing
   Every.org out of Safari mid-payment and recording `.owed` for a card already submitted. **Smallest
   change:** drop `reset()` from the timeout arm.
4. **Hunt #3.** `ConsequenceService.swift:452-458` — app killed mid-donation and reopened inside 5
   minutes leaves **no record at all**. **Smallest change:** write `.owed` outside the elapsed guard.
5. **Hunt #4, and the shipped-route residual of hunt #18.** `ConsequenceService.swift:475-489` — a
   completed charity settlement sets no phase, so Home's card still says "Complete transfer".
   **Smallest change:** set `consequencePhase = .confirmed(.completed)`. Same proposal carries the
   `SettlementService.swift:366-370` residual: `.failed("Could not open donation flow")` is rendered as
   "Couldn't check just now." on the pre-flag route; a distinct result case would let both routes tell
   the truth.
6. **Hunt #5(b).** `SettlementService.swift:238` maps an undecodable MATCH to "Tithe is watching for
   it." while the cursor has advanced and the billed refresh is spent. **Smallest change:** map
   `.unknown` → `.failed`. Task 7 gives the arm a log line; only this makes the member's screen honest.
7. **Hunt #8.** `HealthKitService.swift:527` (+5 sites) discards every query error and resolves 0, so a
   delivered Fitness debt never settles and lapses at day 14 in silence. **Smallest change:**
   `fetchTotal` returns `Double?`; the consumer refuses to judge on nil.
8. **Hunt #14.** `DeviceActivityMonitorExtension.swift:77-79` — a missing selection lets the block run
   unshielded; `blockingConfirmed` has writers and no readers. **Smallest change:** read it in adoption
   and refuse. (Extension Swift is hard-gated.)
9. **Hunt #24 / FD-127(3).** `tithe://donation-complete` carries no nonce, so any app, page or QR code
   can close an outstanding Philanthropy obligation (`DonationService.swift:88-89` →
   `ConsequenceService.swift:475-488` via `TitheApp.swift:1153`). **Smallest change:** a random nonce
   minted into the Every.org `success_url` and required on return. Both files digest-pinned.
10. **Hunt #25.** `ConsequenceStore.swift:47-58, 102-112` can drop a record write while the caller draws
    `.confirmed`. **Smallest change:** return `Bool` and let the caller refuse to draw a success.
11. **Hunt #26.** `LaunchConfigService.swift:13-15` says "never fails the member closed"; `:45-58` fails
    closed, and on a slow fetch Future pops in mid-screen. **Smallest change:** correct the comment; the
    behaviour is the founder's call.
12. **FD-127(4).** `witnessCheck` calls Plaid's **billed** `transactionsRefresh` on demand; the only
    throttle is on the device (`SettlementService.swift:249`) and App Check is enabled nowhere. A bill,
    not a breach. **Smallest change:** a server-side per-member cooldown plus App Check.
    (`backend/functions/index.js`.)
13. **FD-127(7).** `consequences` is client-writable and a trigger adds the client's `amount` to the
    community totals unbounded. **Smallest change:** clamp server-side against the member's own
    `titheAmount`.
14. **FD-86 — one word.** `GrainLayer` tiles `Image("SuedeGrain")` with no `decorative:` and no
    `.accessibilityHidden(true)` (`TitheGroundScreen.swift:216-219`), across 15 call sites in 11 files;
    the probe measured **11 of 26 announced elements on the just-reclaimed Home** as texture. The row is
    `PROPOSED` and asks only *when*. **Smallest change:** `.accessibilityHidden(true)` on the
    `GeometryReader`'s content in `GrainLayer.body` — **one modifier, one file, every call site**
    (the score allots 0.5h). Say "now" and it lands in this plan's close-out.

**P-item strings (each needs a P-number before it can be written):** the account-deletion failure title
(hunt #7, `SettingsView.swift:436-440`, whose body "Try again in a moment." already exists); the
Community unreadable headline (hunt #10, `RedesignCommunityMapping.swift:41-43` — the only redesign tab
with no unreadable state, drawing stale bundled content as live); the unregistered-block notice
(hunt #12, `ScheduleService.swift:112-116`); the StoreKit member message (hunt #19,
`PaywallLiveBridge.swift:51, 57, 77` — raw `localizedDescription` shown to a member).

---

# Corrections to the source audits

Verified against `1c2344c`. Code is truth; the audit is corrected here, dated, not silently.

| Source | Claim | What the code says |
|---|---|---|
| FD-127(1) | "`Tithe/PrivacyInfo.xcprivacy` declares only the UserDefaults required-reason API" | True of the *category*, but the entry carries **both** `CA92.1` **and** `1C8F.1` (`:12-13`) — the audit's implied "CA92.1 only" is wrong for the app target. **And far more importantly, the file is not a resource of the app target at all** (G1): the shipped `Tithe.app` carries **no** privacy manifest, while `ShieldActionExtension.appex` carries the app's. Neither the security review nor the launch-readiness score saw this. |
| FD-127(1) | `ImageryService.swift:439-447` | The File Timestamp reads are at **`:442, 447, 449`**. `SettingsView.swift:111`'s `creationDate` is a **Firebase `User.metadata`** property, not a file-system API, and needs no manifest entry. |
| Hunt #6 | `RedesignOnboardingContainerView.swift:104-118` | The `.signIn` case opens at **`:92`**; the `SignInScreen(…)` call is **`:107-118`**. `:104-106` are comment. |
| Hunt #6 | "the shipped `SignInView.swift:52-73`" | Error **`:51-59`**, loading overlay **`:64-71`**, VoiceOver announcement **`:75-79`**. |
| Hunt #9 | `PaywallView.swift:210-225` | **`:209-227`** in `Tithe/Screens/Paywall/PaywallView.swift` (the strings are at `:212` and `:217`). `Screen13_Paywall.swift:223-240` is correct (strings at `:225`, `:230`). |
| Hunt #16 | `RedesignHabitsFlow.swift:452, 475, 502, 614` | **`:453, 476, 503, 615`**, each one line later. The unconditional clears are at **`:505-506`**. There are **six** logging catch arms in the file, not four (`:583`, `:606` as well); Task 5 covers all of them. |
| Hunt #18 | `SettlementService.swift:360-370` | The no-charity arm spans **`:358-370`** (`else { opened = false }` at `:362-364`, the guard at `:366-369`). The finding itself is correct. |
| Hunt #20 | `RedesignObligationMapping.swift:90-92` | `fulfillLinkState` is **`:90-92`** and is correct, but the transfer wording the finding is about lives in `fulfillRows` **`:96-103`** and in `FulfillScreen.Copy` (`ObligationScreens.swift:478-486`). |
| Hunt #23 | `RedesignAppSelectionFlow.swift:39` | Correct — `:38-40` is the `onChange`, the guard is `:39`. |
| Hunt #1 | "`RedesignObligationMapping.swift:138`" | Correct: `attestVisible` is declared at **`:138`**. |
| Brief / FD-128 | "the eleven files in `MoneyPathDigestPinTests.swift`" listing seven | The pinned eleven are: `SettlementService`, `ConsequenceService`, `ConsequenceStore`, `ObligationPolicy`, **`ObligationSurface`**, `DonationService`, **`LinkedAccountStore`**, **`FitnessExitDecisionView`**, **`ConsequenceRecord`**, `BankConnectionService`, `WitnessRule` (`:22-36`). The four in bold were not named in the brief; they are equally hard-gated. |
| Brief | "floor 2597 plus **2** tripwires landed since" | **One.** `git diff 8c24b51..HEAD -- TitheTests \| grep -c "^+.*func test"` = **1** (`test_anAppThatLinksHealthKitCarriesItsEntitlement`, `e3d2b8f`). The base is **2598**, not 2599. |
| Score §6 | "no test ties entitlements to linked frameworks" | Closed by `e3d2b8f` (`RedesignFlagPinTests.swift:155`). Nothing ties a **manifest** to a target's API use, which is why G1-G4 survived — Task 1 closes that. |
| Score #10 | `RedesignDesignLinterTests.swift:308-313` | The removed rule's comment is **`:304-315`**; the file ends at `:316`. |
| FD-127(5) | `backend/firestore.rules:36-37` | Correct. `allow write` at `:36`, the `diff` expression at `:37`. |
| Hunt #5 | "`WitnessCheckService.swift:57-78`" | The four `.unknown` arms are at **`:49-51`, `:58-62`, `:74-77`, `:80-82`**. The file is **not** digest-pinned — confirmed against `MoneyPathDigestPinTests.swift:22-36`. |

**New, found while verifying, in neither audit:** G1 (the app's manifest is built into
`ShieldActionExtension`, so `Tithe.app` ships without one); G4 (`TitheWidgets`, `TitheWatch` and
`ShieldActionExtension` have no manifest on disk although all three use `UserDefaults`); G27
(`scripts/ship-check.sh` never runs `backend/firestore-rules-tests`); G28 (that suite cannot run on this
machine — no `node_modules`, no `firebase` CLI, no emulator cache, **no Java runtime**).
