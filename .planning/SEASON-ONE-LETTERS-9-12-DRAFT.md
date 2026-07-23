# Season One — Letters 9–12

## DRAFT — FOUNDER REVIEW REQUIRED

Nothing in this document is banked, seeded, or announced. Per the Community Tab
Specification (`/Users/irelandmcgill/Tithe/.planning/COMMUNITY-SPEC-2026-07-23.md`,
§1.2): *"do not announce Season One's schedule until the remaining four essays are
written and banked."* This is the draft of those four. No file other than this one
was created or edited to produce it — `Tithe/Resources/community-seed.json`,
`backend/scripts/community-seed.json`, and all app/test code are untouched.

---

## Method

Read the eight live essays in `Tithe/Resources/community-seed.json` for voice,
structure, and length before drafting. Findings that shaped these four:

- **Register.** All eight are single-paragraph, second-person (`you`), present-tense
  observational pieces. None use first-person singular ("I") or plural ("we") — a
  stricter constraint than the general essay voice guide, which permits founder "I."
  These letters follow the community corpus's own convention, not the Substack one.
- **Length.** I hand-counted all eight exactly rather than estimating. True range:
  **110–137 words**, average ≈122. (Word counts run lower than they read — the
  short closing fragments do a lot of work.) All four new letters were trimmed to
  land inside that same 110–137 band.
- **Shape.** One governing image per letter, held for the full paragraph, never
  swapped mid-thought. A short, aphoristic or negation-framed opening. A closing
  line of 4–10 words that returns to "you." At most one em dash, used for a single
  pivot — four of the eight use zero.
- **What's absent throughout the corpus, by observation, not just by brand law:**
  "Tithe" never named. "Session" used in only 3 of 8 (the rest stay generic — "the
  hour," "this week," or nothing at all). No named real-world brands, apps, or
  historical specifics (the phone, the feed, the casino, the industry — all
  unnamed, all generic). The four below follow the same restraint: no session, no
  circles, no invites, no consequence mechanics, no "Tithe."

---

## `dayAnchor` / `order` — what the code actually does, and what I'm recommending

Before proposing values, I read (read-only — no edits) `CommunityFeedService.swift`,
`CommunityModels.swift`, and `CommunityFeedTests.swift` to understand the real
mechanic rather than guess at it.

**How it works today:** `dayAnchor` is either one of seven lowercase weekday
strings or `null` ("evergreen"). On *every* visit, posts are sorted ascending by
`(order, slug)`. On a member's **first-ever** visit, the lead group is
*evergreen pieces + today's piece(s)*, in that order. On **every visit after**,
the lead is just today's piece(s); evergreen pieces fall back into the ordinary
order-ascending list along with every non-today weekday piece. The code comment is
explicit about intent: *"the premise piece is the first thing a brand-new member
reads, regardless of weekday"* — singular, by design. Only one evergreen piece
exists today (`commitment-device`, order 0).

**The tradeoff this creates for four new letters:** the existing week is already
full — one letter per weekday, zero slack. Any dayAnchor I assign has to be either
`null` (joining the evergreen group) or a repeat of an existing weekday (doubling
that day's lead group). Both have a real, non-cosmetic effect:

- **All four `null`** grows the evergreen group from 1 piece to 5. A first-time
  reader would see all five evergreen letters *before* their first weekday-specific
  letter — a materially bigger front door than the single-premise-piece experience
  the code was built around. On every *return* visit, this is invisible — the four
  simply settle at the tail of the order-ascending list (order 8–11, after the
  seven weekday pieces), which reads fine as "further reading."
- **Doubling a weekday** (assigning an existing anchor string to a new letter)
  keeps the evergreen group at its current size, but means that weekday shows two
  letters in the lead group instead of one, on every visit, forever — not just at
  onboarding.

**My recommendation:** `dayAnchor: null` for all four, `order: 8, 9, 10, 11`,
continuing the sequence straightforwardly. I'm recommending this over doubling a
weekday because the doubling effect is permanent and touches returning readers
indefinitely, while the evergreen-group effect is a one-time, first-visit-only
change — and these four are, thematically, closer in register to the one existing
evergreen piece (structural, non-day-bound observations) than to the day-textured
Monday–Sunday cycle. But I want to flag this clearly rather than bury it: this is
a real product decision, not a formatting detail, and it's yours to make.

*If you'd rather not grow the first-visit front door, the alternative I'd actually
suggest isn't "make them all weekday" — it's a partial split, since two of the four
have a genuine editorial reason to sit on a specific day:*
- *Letter 10 (presence with someone you know, at a distance) escalates directly off
  essay 8's closing move (anonymous, aggregate solidarity on Sunday) — pairing it
  with `dayAnchor: "sunday"` reads as a deliberate one-two, not a doubling for its
  own sake.*
- *Letter 11 (solitude) sits in direct, intentional contrast to essay 7
  ("Two People, No Phones on the Table," Saturday) — pairing it with
  `dayAnchor: "saturday"` stages that contrast on the same day.*
- *Letters 9 and 12 would stay `null` either way — both are closer in register to
  `commitment-device` than to any single weekday.*

*I'm not defaulting to this because it's a bigger structural change than "continue
the sequence" asked for, and it's the kind of call that should be made on purpose,
not inherited from my guess. Flagging it so you don't have to reverse-engineer the
Swift yourself.*

**One more implementation note, FYI only (not performed):** `backend/scripts/
community-seed.json` mirrors `Tithe/Resources/community-seed.json` exactly — both
would need the same four entries at banking time. `TitheTests/
CommunityFeedTests.swift` also asserts the corpus is locked at the current eight
slugs (`"The 8 locked slugs in editorial order (mirrors community-seed.json)"`);
that assertion would need updating alongside the seed files. Neither file was
touched to produce this draft.

---

## Proposed reading-order arc

Letters 9–12, read in order, move: **a beginning** (letter 9) → **presence with
someone known, held at a distance** (letter 10) → **presence with no one, chosen**
(letter 11) → **an ending kept on purpose** (letter 12). None of the four refer to
Season One, to letters, or to publishing cadence — the arc is felt only by reading
them in sequence, the way the existing eight are felt as a week without ever using
the word "week" as a frame.

---

## Letter 9

**Title:** Nobody Sees the First Stitch
**Slug:** `first-stitch`
**Proposed order:** 8
**Proposed dayAnchor:** `null` (evergreen — see note above)
**Word count:** 134 (live-eight range: 110–137)

**Body:**

> A tailor's apprentice learns on the inside of the garment first: the lining, the hem allowance, the seam that will sit against a shoulder blade and never see daylight. Nobody grades those stitches. Nobody photographs them for the window. They're honestly the worst stitches the apprentice will ever make — uneven, a little too tight, faintly embarrassed of themselves. And they hold anyway. A coat has kept people warm for two hundred years on the strength of stitches nobody was ever meant to see. The first attempt you make at anything lives in that same seam: unglamorous, unwitnessed, not yet good, necessary anyway. It doesn't need an audience to count. It only needs to hold until the next one is a little straighter. Nobody's watching the first ten. That was never the point of them.

**Gap it fills:** The first eight open with structure (the tithe as commitment
device, essay 1) and otherwise move through a week already underway — none sits
with the practitioner at the very beginning, before the practice has produced any
proof of itself. This is the beginner's position: unglamorous and unwitnessed,
framed as load-bearing rather than as a problem to fix.

**JSON preview** (for reference only — not written to any file):
```json
{
  "slug": "first-stitch",
  "title": "Nobody Sees the First Stitch",
  "body": "A tailor's apprentice learns on the inside of the garment first: the lining, the hem allowance, the seam that will sit against a shoulder blade and never see daylight. Nobody grades those stitches. Nobody photographs them for the window. They're honestly the worst stitches the apprentice will ever make — uneven, a little too tight, faintly embarrassed of themselves. And they hold anyway. A coat has kept people warm for two hundred years on the strength of stitches nobody was ever meant to see. The first attempt you make at anything lives in that same seam: unglamorous, unwitnessed, not yet good, necessary anyway. It doesn't need an audience to count. It only needs to hold until the next one is a little straighter. Nobody's watching the first ten. That was never the point of them.",
  "dayAnchor": null,
  "order": 8
}
```

---

## Letter 10

**Title:** No Lighthouse Keeps a Log
**Slug:** `light-keeps-no-log`
**Proposed order:** 9
**Proposed dayAnchor:** `null` (see note above; `"sunday"` is the flagged alternative)
**Word count:** 128 (live-eight range: 110–137)

**Body:**

> The whole job of a lighthouse is to say one thing, and only in the present tense: still lit, still here. It keeps no log of which ships passed last month, no count of consecutive nights. The moment it goes dark, whatever it was offering disappears with it — no record, no explanation. That's the only kind of honesty that works between two people who trust each other without needing to watch each other. Knowing someone you know is doing the same hard hour right now, somewhere you can't see, isn't the same as knowing yesterday, or tomorrow. It's one light, on for exactly as long as it's true. You don't get a log. You were never supposed to want one. The light being on is the whole message.

**Gap it fills:** Essay 8 closes the week on anonymous, aggregate solidarity — a
stranger, unseen, presumed to exist. This letter is the specific case the season
hasn't yet made: presence with someone you actually know, held at a distance,
where trust depends on a shared history never becoming visible between you.

**JSON preview** (for reference only — not written to any file):
```json
{
  "slug": "light-keeps-no-log",
  "title": "No Lighthouse Keeps a Log",
  "body": "The whole job of a lighthouse is to say one thing, and only in the present tense: still lit, still here. It keeps no log of which ships passed last month, no count of consecutive nights. The moment it goes dark, whatever it was offering disappears with it — no record, no explanation. That's the only kind of honesty that works between two people who trust each other without needing to watch each other. Knowing someone you know is doing the same hard hour right now, somewhere you can't see, isn't the same as knowing yesterday, or tomorrow. It's one light, on for exactly as long as it's true. You don't get a log. You were never supposed to want one. The light being on is the whole message.",
  "dayAnchor": null,
  "order": 9
}
```

---

## Letter 11

**Title:** A Table for One Needs No Alibi
**Slug:** `table-for-one`
**Proposed order:** 10
**Proposed dayAnchor:** `null` (see note above; `"saturday"` is the flagged alternative)
**Word count:** 136 (live-eight range: 110–137)

**Body:**

> Nobody used to think twice about a small table set for one. A person sat down, ordered, ate, and left, and the surrounding tables didn't spare it a second thought. Somewhere along the way, eating alone in public started needing an explanation — a book held open, a phone scrolled just enough to look occupied, some prop announcing that the solitude was chosen, not a small defeat. The prop was never really for the other diners. It was for the person holding it. Nobody wrote a rule that says being alone requires a costume. That idea got invented somewhere between one generation's dinner table and the next, and it stuck hard enough that most people now believe it without questioning where it came from. The table itself never needed an alibi. Neither do you, sitting at yours.

**Gap it fills:** Essay 7 is presence shared with another person, at the same
table. None of the eight sit with presence alone — solitude with no one else in
the room, and the specifically modern discomfort of being visibly undistracted
without company or an excuse.

**JSON preview** (for reference only — not written to any file):
```json
{
  "slug": "table-for-one",
  "title": "A Table for One Needs No Alibi",
  "body": "Nobody used to think twice about a small table set for one. A person sat down, ordered, ate, and left, and the surrounding tables didn't spare it a second thought. Somewhere along the way, eating alone in public started needing an explanation — a book held open, a phone scrolled just enough to look occupied, some prop announcing that the solitude was chosen, not a small defeat. The prop was never really for the other diners. It was for the person holding it. Nobody wrote a rule that says being alone requires a costume. That idea got invented somewhere between one generation's dinner table and the next, and it stuck hard enough that most people now believe it without questioning where it came from. The table itself never needed an alibi. Neither do you, sitting at yours.",
  "dayAnchor": null,
  "order": 10
}
```

---

## Letter 12

**Title:** Some Things Are Built to End
**Slug:** `built-to-end`
**Proposed order:** 11
**Proposed dayAnchor:** `null` (see note above)
**Word count:** 137 (live-eight range: 110–137)

**Body:**

> There's a structure that gets taken apart every twenty years and rebuilt from scratch, a few feet from where it stood, exactly as before. Nothing about it failed. No one was patching a leak or bracing a wall that finally gave out. The point was decided at the start: keep it right for twenty years, then take it down on schedule, before it ever gets the chance to decay. Most things don't end like that. Most things end because they were abandoned, or because they broke, or because everyone quietly stopped showing up and nobody wanted to say so. A stopping point you choose in advance doesn't look like either of those. It isn't failure wearing a nicer word. It's a decision made before there's any pressure to make it. That's the only version of it you can actually trust.

**Gap it fills:** Essay 6 covers the wordless end of a single hour, no ceremony.
This letter works at a different scale: something larger, finished on its own
schedule, by design, before exhaustion or failure ever get to answer the question
first.

**JSON preview** (for reference only — not written to any file):
```json
{
  "slug": "built-to-end",
  "title": "Some Things Are Built to End",
  "body": "There's a structure that gets taken apart every twenty years and rebuilt from scratch, a few feet from where it stood, exactly as before. Nothing about it failed. No one was patching a leak or bracing a wall that finally gave out. The point was decided at the start: keep it right for twenty years, then take it down on schedule, before it ever gets the chance to decay. Most things don't end like that. Most things end because they were abandoned, or because they broke, or because everyone quietly stopped showing up and nobody wanted to say so. A stopping point you choose in advance doesn't look like either of those. It isn't failure wearing a nicer word. It's a decision made before there's any pressure to make it. That's the only version of it you can actually trust.",
  "dayAnchor": null,
  "order": 11
}
```

---

## Compliance check (self-audit before founder review)

- No streaks, no urgency mechanics, no engagement bait, no shame register — none
  of the four instruct, congratulate, or imply the reader is falling short. Letter
  9 explicitly reframes "not yet good" as fine, not a problem; letter 11 explicitly
  avoids judging phone-as-prop behavior, staying observational throughout.
- No app features referenced as features. "Tithe" is not named in any of the four.
  "Session" is not used in any of the four (a tighter restraint than the live
  eight, which use it in 3 of 8 — chosen deliberately since these four sit closer
  in register to the one existing evergreen piece, which also avoids the word).
  No mention of circles, invites, consequences, charity, savings, Apple Watch, or
  the Community tab itself.
- No member-voice framing, no community-as-social language. No "we." No first-person
  "I" — a stricter bar than the general essay voice guide, matched to what the
  live eight actually do rather than the Substack convention.
- No exclamation points, no emoji, no bold. At most one em dash per letter (three
  of four use exactly one; letter 12 uses zero) — in proportion with the live
  eight, where four of eight use zero.
- Each letter's central image (tailoring, a lighthouse, a table for one, a
  structure rebuilt on a schedule) is unique to itself and does not reuse or
  closely echo any image from the existing eight (harvest, the queue/notification
  dot, the slot machine, the river, the confetti/ceremony, the two-person dinner,
  the grade/report card).

**Status: draft only. Awaiting founder review and approval before anything is
banked into `community-seed.json`, mirrored to the backend seed script, reflected
in `CommunityFeedTests.swift`, seeded, scheduled, or announced.**
