# The sign-in panel draws only what works (FD-124(a)) — short plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development. One task.

**Founder ruling, 2026-09-19, verbatim:** "FD-124 a yes". FD-124(a) as put to the founder: the sign-in
panel's email and password fields and its "Create account" / "Sign in" CTA do nothing; "draw only
what works (the Apple control), remove the dead email form"; no new string.

**Goal:** the first interactive screen App Review meets offers no control that does nothing.

**Spec:** `FOUNDER-OPEN-DECISIONS.md` FD-124(a); register §T (freeze: a truth fix, ruled).

## Gap Audit (scoped to the sign-in panel)

| # | Gap | Evidence | Decision |
|---|---|---|---|
| G1 | The panel's primary CTA has an empty action | `Tithe/Screens/Redesign/SignInScreen.swift:371-372` `Button(action: {})` | remove it |
| G2 | Email and password fields feed nothing; no email auth exists | `:310-355`; `grep -rn "createUser\|signIn(withEmail" Tithe` finds no caller (implementer re-verifies) | remove both fields and the "Or use your email" divider |
| G3 | State left behind | `@State email`, `password`, `revealPassword`, `focusedField`, `enum Field`, `placeholderText`, `fieldBorder`, the field Metrics | deleted when they have no other reader (deletion over addition) |
| G4 | Error / recovery | Apple sign-in failure handling is outside this screen (`toSignInWithApple` closure) and unchanged | unchanged, pinned by existing tests |
| G5 | The prototype draws the form | `Tithe Sign In.dc.html:61-63,109`; reference `_claude_code/reference/signIn.png` is the THRESHOLD state and does not change | divergence recorded in `.planning/redesign/copy-divergence-from-prototype.md`, dated, with the ruling |

State matrix after this plan:

| View state | Draws |
|---|---|
| `.threshold` | unchanged (wordmark, "Create an account" outline pill, "Sign in" text button, about link) |
| `.create` | kicker "Create an account", **Create with Apple**, Back |
| `.form` | kicker "Sign in", **Continue with Apple**, Back |
| `.about` | unchanged |

Component hierarchy (panel): kicker `Text` → `appleButton` → `backTextButton`, same tokens, same
`Metrics.panelGap`, same paddings, same `panelBackground`. The panel is bottom-anchored, so it gets
shorter; nothing is re-spaced by hand.

No async or multi-step flow changes; no diagram applies.

## Global Constraints

- Only `Tithe/Screens/Redesign/SignInScreen.swift`, its tests, the copy register, the divergence doc
  and `FOUNDER-OPEN-DECISIONS.md` change. No new member-facing string. No token added.
- Never edit `AuthService`, money-path files, `SessionService.swift`, `Schema*.swift`.
- Never drive Sign in with Apple: captures stop at the panel.
- Isolated worktree; simulator iPhone 17 Pro `E8ABAB3C-B453-4E75-99E2-B8084043B39E`; DerivedData
  `~/Library/Developer/Xcode/DerivedData/tithe-proposals`. Text size default (the app caps at 100%).
- Commits end `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`; never push, reset, stash,
  clean, `checkout --`.

### Task 1: remove the dead form

- [ ] **Step 1: BEFORE captures** (Debug build, fixture route `-titheScreen signIn`, then tap
  "Create an account"; relaunch, tap "Sign in"): `signin-create-before.png`, `signin-form-before.png`
  into `.planning/redesign/signin-apple-only/`. Labelled: simulator iPhone 17 Pro, Debug, text 100%,
  fixture route.
- [ ] **Step 2: failing pin.** Add to `TitheTests/OnboardingFinalScreensPinTests.swift` (it already
  scans this file; reuse its source helper):

```swift
    /// FD-124(a), founder 2026-09-19 ("FD-124 a yes"): the panel draws only controls that work.
    /// There is no email authentication in the app, so no email field, no password field and no
    /// CTA with an empty action may come back.
    /// *** NAMED MUTANT (signin-dead-cta) — restore `Button(action: {})`: dies on the first assertion. ***
    /// *** NAMED MUTANT (signin-email-field) — restore a `TextField`: dies on the second. ***
    func test_theSignInPanelDrawsNoControlThatDoesNothing() throws {
        let code = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/Redesign/SignInScreen.swift"))
        XCTAssertFalse(code.contains("Button(action: {})"), "a button with an empty action is a control that does nothing")
        for dead in ["TextField(", "SecureField(", "Copy.orEmail", "Copy.emailPlaceholder",
                     "Copy.passwordPlaceholder", "Copy.createAccountCTA", "Copy.signInCTA"] {
            XCTAssertFalse(code.contains(dead), "\(dead) belongs to the removed email form")
        }
        XCTAssertTrue(code.contains("Button(action: toSignInWithApple)"), "the one working way in stays")
    }
```

  (If the file's existing helper is not `RedesignSourceScan`, use the one it has.)
- [ ] **Step 3: red**, output recorded.
- [ ] **Step 4: implement.** In `panelBlock` keep `Text(panelKicker)…`, `appleButton`, `backTextButton`;
  delete the divider `Text(Copy.orEmail)…`, `emailField`, `passwordField`, `primaryPanelCTA` and every
  symbol only they read (G3). `backTextButton`'s action drops `focusedField = nil`. `grep` each deleted
  symbol to prove zero readers remain. Update the type's header comment: one dated sentence saying the
  prototype's email form is not drawn because the app has no email authentication (FD-124(a)).
- [ ] **Step 5: green** (`OnboardingFinalScreensPinTests`, `RedesignDesignLinterTests`,
  `RedesignCorpusAccessibilityTests`, `OutlinePillBorderAlphaPinTests`); both mutants killed by the
  named assertions; Debug and Release builds for the simulator; full suite once (report the measured
  total against your measured base).
- [ ] **Step 6: AFTER captures**, same two states, same labels; LOOK at all four; the report says what
  changed besides the removed controls (panel height; whether the TITHE wordmark is still crossed by
  the panel's top edge: report, do not fix). The threshold capture must be byte-identical before/after
  (`cmp`).
- [ ] **Step 7: registers.** Copy register rows 729-733 (`Or use your email`, `Email`, `Password`,
  `Create account`, the CTA `Sign in` at `SignInScreen.swift:444`) → status `withdrawn`, note quoting
  "FD-124 a yes"; row 726 (`Sign in` kicker) stays, its line re-grepped; Python `csv`,
  `lineterminator='\n'`, `git diff --stat` shows only those rows. `copy-divergence-from-prototype.md`:
  dated entry. `FOUNDER-OPEN-DECISIONS.md` FD-124: item (a) prefixed `CLOSED 2026-09-19` with the commit.
- [ ] **Step 8: two commits:** `fix(sign-in): the panel draws only the control that works (FD-124(a))`;
  `docs: FD-124(a) closed — register rows withdrawn, prototype divergence recorded, before/after captures`.
