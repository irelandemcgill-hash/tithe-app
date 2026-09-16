# The three-question copy test — reviewer brief (2026-09-16)

You are auditing one surface's member-facing strings against a test the founder set today.

## The test, verbatim from the founder

> "Every piece of copy should pass one of three tests:
> 1. Does this tell me where I am?
> 2. Does this tell me what my current state is?
> 3. Does this explain something I could not reasonably infer from the interface?
> If not, cut it."

A string passes if it clears **any one** of the three. It fails if it clears none.

## What failure actually looks like

Three patterns account for nearly every real failure. Look for these first.

- **Definition.** The line explains a concept the member already holds by the time they read it.
  The founder's own example, found on the habits view: "Small, repeatable actions that compound."
  said to a member who has just chosen five habits.
- **Repetition.** The line states a policy or mechanic an earlier screen already stated. The
  first occurrence passes test 3 outright; the second tells the member nothing new. Note that you
  can only see YOUR surface, so when a line states a POLICY or a MECHANIC (what the app will or
  will not do), say so in your row even if it passes locally — the controller runs the
  cross-surface dedupe.
- **Decoration.** The line sets a mood, fills a layout, or softens a screen without carrying
  information. Brand voice is not a pass; a line can honour every voice law and still be furniture.

Near-misses that are usually a **pass**, not a cut:
- A screen's headline naming the room, even when the interface shows it. It is orientation and it
  is the screen's type anchor. Mark it `KEEP (marginal)`.
- Any figure, count, label or caption stating the member's own state. Test 2, always.
- A control's label, when it names where the control goes or what act it performs. Test 1.
- Mechanics the member could not deduce: what a shield will do, when money moves, what a mark
  commits them to.

## Exempt — never recommend a cut

- **Legal, consent, compliance and permission-rationale strings.** Terms, privacy, the link
  consent copy (counsel-locked), subscription and trial disclosure, App Store required text,
  Screen Time / Health / notification rationales. If the test would cut one, write
  `EXEMPT (legal/compliance)` and explain what it is, then move on.
- **Accessibility strings** (register status `derived (VoiceOver)`, or an `accessibilityLabel` /
  `accessibilityHint`). For a member using VoiceOver the visual interface is not available, so
  test 3's "infer from the interface" does not apply the same way. Judge these ONLY on whether
  they redundantly restate a visible label that VoiceOver already reads, and mark them
  `A11Y` either way.
- **Empty-state instructions.** A line telling a member what to do when a screen has nothing on it
  usually passes test 3 in that state even if it would fail on a populated screen. Say which state
  you judged.

## How to judge with context (required)

A string cannot be judged from the register row alone. For each screen in your slice:

1. Open the screen file at the cited `file:line` and read the surrounding view, so you know what
   else is on that screen and in what order the member meets it.
2. Ask test 3 against the WHOLE screen: could this member, looking at this screen, work it out?
3. Where the prototype node is cited, you may consult it under
   `scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app/` for what the line sits beside.
   The prototype being the source is NOT a pass: the founder's first finding was a prototype line.

Read-only. Change no code, no register row, no document. You are producing a recommendation list.

## Output

Write one markdown file to the path your dispatch names. Structure:

```
# <surface> — three-question test

**Slice:** N strings · **Fail:** N · **Exempt:** N · **A11Y:** N · **Pass:** N

## Failures

### <Screen name> (`File.swift`)
| string | constant + file:line | fails | why | recommendation |
```

`fails` names which tests it misses (all three, or "1,2" with a marginal 3). `why` is one
sentence, concrete, naming what on the screen already carries the information. `recommendation`
is exactly one of: **CUT**, **REWRITE** (give the replacement's *intent* in a phrase, never a
finished string — new copy is founder-gated), **DEDUPE** (name the other surface you suspect),
**KEEP (marginal)**, **EXEMPT (legal/compliance)**, **A11Y**.

Then:

```
## Policy and mechanic lines on this surface (for the cross-surface dedupe)
## Notable passes (at most five, the lines doing the most work)
## Notes and uncertainties
```

Be strict but not destructive. A surface that loses every sentence of character has failed the
member differently. When a line is genuinely close, say so and recommend KEEP (marginal) rather
than manufacturing a cut. Report the honest count: if your slice is mostly clean, say it is
mostly clean.
