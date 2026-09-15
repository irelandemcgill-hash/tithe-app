# S6 — the three tabs (Schedule, Clarity, Community) — loved-products scorecard (pass 1, 2026-09-15)

## Surface as read

Three router-only visual screens plus their live seams. **Schedule** (`ScheduleScreen.swift`) is
one view in four states — a month label, a Day/Week/Month segment, a seven-day strip, a 308pt week
grid and a bottom agenda with a "Rules" row; live it draws the member's enabled `FocusSchedule`s
only, each named by derivation ("Monday morning", `ScheduleOverviewRow.swift:50-52`) and summarised
as "… are shielded automatically, every week." (`CopyBank.swift:1211-1217`). Empty draws "Nothing
scheduled." with no rules row and no CTA; permission is a full-screen takeover ("Calendar access\nis
off." / "Allow access", `ScheduleScreen.swift:413-415`). **Clarity** is a record column: sub-tabs
"The record" / "Days", scope chips AUGUST / ALL TIME, a lens card (Time / Sessions chips, a Bold-38
figure with the caption "reclaimed all time", a seven-bar row), two stat tiles, then the Worthy
Habits card (S8's), at most one insight sentence, and The Audit card with a "Retake" button. Live,
the figure and tiles are real session sums, the bars are *this* week, the splits module is absent
(FD-48), and every chip is static text. Empty says "Your first session starts the record." with
"Start reclaiming"; unreadable says "We can't read your Tithe history right now. / Nothing is lost.
It just can't be shown yet." **Community** is eyebrow "This week", headline "Members, this week.",
a presence cell ("3" + "reclaiming right now"), a photo feed, and a "Show where yours went." /
"Share" row (inert, FD-52); quiet swaps the headline to "Quiet, so far." and empties the feed. Live
the feed is the eight Tithe-authored editorial pieces of `community-seed.json`, ordered by weekday
anchor (`CommunityFeedService.swift:205-235`), each cell drawing a photograph and the body's first
sentence with no title, no byline (T8) and no date; a tap pushes the shipped reader
(`CommunityPieceReaderView.swift`), which does show the title and the full body.

## Scorecard

| Q | Score | Evidence (file:line) | One-line reason |
|---|---|---|---|
| Q1 The cue | **At** | `ScheduleScreen.swift:195-220`, `:340-367`; `ScheduleOverviewRow.swift:50-52`; `CopyBank.swift:1211-1217`, `:1053`, `:1057-1064`; `RedesignScheduleTab.swift:16-18` | The Schedule *shows* when better than anything else in the app, and the app already owns a "when" question ("When does your attention slip most?" + Mornings/During the workday/Evenings/Late at night) — but this tab asks nothing (no add affordance, FD-45) and neither vocabulary reaches habits. |
| Q2 Nothing contingent | **Ahead** | `CommunityScreen.swift:233-251`; `ClarityScreen.swift:454-466`; `RedesignClarityTab.swift:129` | No status, no rank, no reaction count, nothing withheld; the hero figure is a monotone all-time sum. |
| Q3 The lapse is not a wound | **Ahead** | `RedesignClarityMapping.swift:97-105`; `ClarityScreen.swift:494-496`; `ScheduleScreen.swift:308-332`; `RedesignCommunityMapping.swift:40-44` | A silent day is a 4pt `TitheDark.track`, never a zero bar and never a broken chain; the empty board omits its rules row rather than zero-filling; the quiet feed puts nothing in the feed's place. |
| Q4 Value before the ask | **Behind** | `RedesignScheduleMapping.swift:83-90`; `ScheduleScreen.swift:86-92`; vs shipped `ScheduleMonthView.swift:145-162` | The permission takeover ranks above `empty` and replaces a board that needs no calendar access at all; the shipped board keeps the board intact under a banner "not a calendar demand instead of it". Ruled FD-9. |
| Q5 Friction tells the truth | **Behind** | `CommunityScreen.swift:261` vs `CommunityFeedService.swift:137-144` + `CommunityModels.swift:61-80` + `CopyBank.swift:706-712`; `RedesignClarityTab.swift:146-157` | The presence number is a trailing-week rollup drawn as "reclaiming right now"; the record stacks three different windows (AUGUST chip, all-time figure, this-week bars) with no window label on the bars. |
| Q6 Timing handed to the member | **Behind** | `CommunityFeedService.swift:205-235`; `CommunityScreen.swift:256-259`; `NotificationService.swift` (no community identifier — grep, 0 hits) | A real Monday-to-Sunday editorial cadence exists in code and is stated nowhere: no cadence line, no date on a piece, no push. The gift is on a schedule the member cannot anticipate. |
| Q7 Quiet, immediate acknowledgement | **Behind** | grep `TitheHaptics` across the three screens, three containers and the reader — 0 hits, against 5 other `Screens/Redesign/Integration` files; `RedesignClarityTab.swift:209-214` → `HomeView.swift:775-778` | No act on these tabs is acknowledged in any register but navigation, and "Start reclaiming" is discarded silently when Home is not idle. |
| Q8 An artefact | **Behind** | `ClarityScreen.swift:408-418`, `:424-432`, `:437-449`, `:489-503`; `RedesignClarityTab.swift:146-174` | The substance is real (a live all-time figure, a real record) but drawn as an instrument whose every control is static text; no range, no "since", nothing to keep. PC-11/FD-65 lands here. |
| Q9 A published refusal | **Missing** | `CommunityScreen.swift:9-10` (a code comment), `:233`; P-20 places the no-list in Settings and the listing | Community *enacts* the category's strongest refusal — no likes, no comments, no counts, no ranking — and says so only in a source comment. |
| Q10 The end is the memory | **At** | `CommunityPieceReaderView.swift:79-104`; `ClarityScreen.swift:146-159` | The reader ends on the last line of the essay with a bottom spacer, one quiet toolbar glyph, no next-piece rail and no CTA; the degraded states end on a fact, not an apology. No closing beat names the cadence (Q6). |

## Findings

- **F1 · high · `CommunityScreen.swift:261`, `CommunityFeedService.swift:137-144`,
  `CommunityModels.swift:61-80`, `CopyBank.swift:706-712` · Q5, Q9 · NEW.** *Verified.* The presence
  figure reads Firestore `stats/global.practicingThisWeek` — the shipped surface labels it
  "Practicing This Week" and `CommunityPresence`'s own staleness rule says a day-old stamp means the
  number "can no longer be called 'this week' in good faith". The redesign draws the same integer
  under **"reclaiming right now"**. A member sees a weekly count presented as a live one. What they
  experience: the single number on the Community tab is the one thing there that is not true, on the
  surface whose whole argument is that it does not perform. Fixed: the app's only presence claim
  becomes checkable. Cost: trivial in code (one string), but it is a member-facing string — a
  founder P-item. **New.**

- **F2 · high · `CommunityFeedService.swift:205-235`, `CommunityScreen.swift:256-259`,
  `community-seed.json`, `NotificationService.swift` (no community string) · Q6 · NEW.** *Verified.*
  The editorial corpus is anchored Monday→Sunday, today's piece leads, and a first-ever visit leads
  with the evergreen premise piece. None of that is visible: the eyebrow is "This week", the headline
  is "Members, this week." (which labels Tithe-authored essays as members' posts), bundled pieces
  carry no `publishedAt` so the reader shows no date (`CommunityPieceReaderView.swift:34-37`), and
  nothing is ever sent. The member experiences a feed of eight things that silently reshuffles
  between visits and never says a new one is due — the opposite of Reformation's announced drop or
  Aman's postcard, which is the exact mechanism `gap-analysis.md` §2 Q6 credits. Fixed: the cadence
  becomes a promise the member can hold the product to, which is the cheapest Q6 win in the app.
  Cost: low-medium (one cadence line on the header, plus the day named; a push is optional and would
  ride the P-22 "one line on Sundays" settlement, not add a second channel). Adjacent to FD-51
  (byline) but distinct — that ruling is about the author, this is about the schedule and the
  headline. **New.**

- **F3 · medium-high · `RedesignCommunityMapping.swift:58-64`, `CommunityScreen.swift:172-198`,
  `:229-230` · Q8, Q6 · NEW.** *Verified.* The live mapping puts the piece's **title** into `alt`
  (the photograph's accessibility label only) and the body's first sentence into the drawn line.
  So on the feed each editorial piece has no title, no author and no date — a photograph over an
  orphan sentence, in a cell whose fixture copy is a member's one-line share ("Six mornings off the
  feed, and the court by seven."). The member cannot tell an essay from a member's note, cannot name
  a piece they liked, and sighted readers get less than VoiceOver does. Fixed: the pieces read as
  Tithe's gift rather than as anonymous fragments — the precondition for Q6 and for an artefact
  worth returning to. Cost: low (the title exists on `CommunityPost`; the cell needs one drawn line,
  a design draw, and it interacts with FD-51's byline question). **New.**

- **F4 · medium-high · `RedesignScheduleMapping.swift:83-90`, `ScheduleScreen.swift:86-92` vs
  `ScheduleMonthView.swift:145-162` · Q4, Q3 · already RULED as FD-9; re-raised, not re-proposed.**
  *Verified.* The redesign resolver ranks `permission` above `empty`, so a lapsed calendar grant
  replaces the whole board with an ask — while the shipped board deliberately keeps the board intact
  under a banner, its own comment reading "not a calendar demand instead of it". The board draws
  `FocusSchedule` rules only (ruling T3), so nothing on it needs calendar access. The member
  experiences their own shielded time disappearing behind a permission they revoked for an unrelated
  feature. FD-9 ruled "takeover stands as drawn (design authority)"; the Q4 evidence in
  `gap-analysis.md` §2 post-dates that ruling, which is the only reason it is listed here. Cost of a
  rescope: one condition. **Ruled — for the founder's re-examination list beside FD-67, not a new
  proposal.**

- **F5 · medium · `RedesignClarityTab.swift:146-157`, `ClarityScreen.swift:454-466`, `:489-503`,
  `RedesignClarityMapping.swift:97-105` · Q5, Q8 · partly FD-53, the bar row is NEW.** *Verified.*
  One card stacks three windows: the scope chip says AUGUST (FD-53), the figure says "reclaimed all
  time", and the bars below are *this* week — and the bar row carries no caption of its own, only
  "SMTWTFS". The heights are normalised against that week's own maximum, so a week containing one
  20-minute session draws the same 88pt bar as a week containing one eight-hour session. The member
  experiences a chart that cannot be read for magnitude and is not labelled for period. Fixed: the
  record becomes legible, which is what Q8 rests on. Cost: low-medium (a caption is a founder string;
  the scale is an eng/design draw). FD-53 covers the chip and the lens; **the bar row's window and
  scale are new.**

- **F6 · medium · `ClarityScreen.swift:408-418` · Q8 · NEW (same class as FD-47 / FD-53).**
  *Verified.* "The record" / "Days" are drawn as two sub-tabs and are plain `Text` with no gesture —
  the Days view does not exist. With the scope chips and the lens chips (FD-53) that is three rows of
  inert controls above a live figure. The member experiences a dashboard that ignores them. Not
  registered anywhere: FD-47 covers Schedule's segment and rows, FD-53 covers Clarity's scope and
  lens, neither covers the sub-tabs. Cost: trivial to rule (fold into FD-53), medium to build.
  **New.**

- **F7 · medium · `RedesignClarityTab.swift:209-214` → `HomeView.swift:775-778`; plus 0 `TitheHaptics`
  calls on this surface · Q7 · NEW.** *Verified.* `clarEmpty` is reachable while a member's first
  session is still running (a `SchemaV4.FocusSession` row is written only at a terminal phase,
  `TitheApp.swift:1098`), so `hasAnySession` is false mid-session. Tapping "Start reclaiming" then
  writes the intent, switches to Home, and Home removes the key unconditionally but opens setup only
  `if case .idle` — the tap is swallowed and nothing at all happens. Separately, no act on these three
  tabs fires a haptic, where five other redesign integration files do. Fixed: the one CTA on the
  empty record stops being a coin flip. Cost: trivial (consume the intent only when it can be spent,
  or acknowledge it). **New.**

- **F8 · low-medium · `CopyBank.swift:1489-1501`, `RedesignClarityTab.swift:162`,
  `ClarityScreen.swift:316-337` · Q5 · covered by PC-13 / P-21, with one new fact.** *Verified.* The
  live insight is `weekdayPattern` — "Mondays are your most focused day." — carried in CopyBank under
  an explicit header: "treat as a draft needing a CMO pass … not brand-final". It is rendered at Bold
  20 as the only insight on the live record. P-21 is now FINAL ("Sundays are your most focused day.
  Room for Health and Movement."), so the remedy is already approved; the new fact is that **an
  unreviewed draft is what ships until P-21 lands**, which should move P-21 ahead of the optional
  items in its plan. (The weekday tie-break is filed; not re-reported.)

## Proposed changes (new findings only)

- **PC-S6-1 (F1) · founder P-item + one-line eng change.** The presence caption must name the window
  the number actually has. The shipped register already has the true form ("Practicing This Week",
  `CopyBank.swift:712`); the redesign's own vocabulary would give something like "reclaiming this
  week". Decision: **P** (member-facing string), then eng.
- **PC-S6-2 (F2) · founder P-item + design draw + plan 9.** State the editorial cadence on the
  Community header (what arrives, and when), and reconsider the headline "Members, this week." over
  Tithe-authored pieces. No second notification channel is proposed — P-22 already settles the
  Sunday line. Decision: **P** (two strings) and an **FD** on the headline, since it is prototype copy.
- **PC-S6-3 (F3) · design draw + eng.** Draw the piece's title in the feed cell (it already exists on
  the model and is currently spent on the image's alt text), and resolve it together with FD-51's
  byline question so the cell reads as one editorial object. Decision: **FD** (drawn with FD-51).
- **PC-S6-4 (F5) · FD-53 amendment + P-item.** Give the bar row a stated window, and decide whether
  its heights are absolute against the member's own standard or normalised (if normalised, say so).
  Decision: **FD-53 amendment**; the caption is **P**.
- **PC-S6-5 (F6) · FD-53 amendment.** Rule the "The record" / "Days" sub-tabs with the other inert
  Clarity chrome: build Days, or draw the record without a second sub-tab. Decision: **FD-53
  amendment**.
- **PC-S6-6 (F7) · eng, no decision.** Make the cross-tab start intent survive a non-idle Home
  (consume only when spendable), and add `TitheHaptics.tap()` to the tabs' own acts on the same terms
  PC-9 sets for a habit mark. Decision: **eng** (plan 9 or a fix round).
- **F4 and F8 carry no new proposal** — F4 is FD-9, listed for the founder's re-examination set;
  F8 is PC-13 / P-21 with a scheduling note.

## Not verified

- **Nothing was run.** Read-only per the brief: no build, no simulator, no screenshot. Every claim
  above is read from source at `8c50865`; layout claims (what actually lands above the fold on a
  live Clarity tab, whether the feed's photographs resolve for the eight live slugs) are **not
  verified** — `RedesignCommunityMapping.swift:52-61` falls back to the fixture's tennis photograph
  for any piece whose `community-<slug>` imageset is missing, and which of the eight resolve was not
  checked against the asset catalogue.
- **The shipped (non-flag) route** for these three tabs was read only where it was the comparison
  (`ScheduleMonthView`, `CommunityFeedView`, `CopyBank`); it was not scored.
- **Q1 cross-check, inferred not decided:** P-16 (FINAL) gives habits the cue list "After coffee /
  After lunch / After the session ends / Before bed", which does not reuse the app's existing
  `AttentionTiming` vocabulary ("Mornings / During the workday / Evenings / Late at night",
  `CopyBank.swift:1057-1064`) that the Schedule board's own names are derived from. Both will appear
  on the same Clarity card once the cue sub-line lands. Whether that is a divergence worth resolving
  is a founder judgement, not a finding — recorded, not proposed.
- **The presence pipeline** (`stats/global`, the 5-minute rollup) was read only through the client;
  whether the rollup is deployed and current was not checked (`backend/` not read).
