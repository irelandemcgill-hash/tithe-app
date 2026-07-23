# App Store Listing — Draft

**DRAFT — FOUNDER REVIEW**

Prepared by tithe-cmo, 2026-07-23 evening. Task #49 (`YC-AND-LISTING-PLAN.md` Track B). Narrative spine shared with `YC-APPLICATION-DRAFT.md` (same night). Supersedes the marketing-copy fields (name, subtitle, keywords, promo text, description, what's-new) in `AppStoreMetadata.md`, in this file's own prior version (2026-06-05, "CMO Draft v2.0"), and in `.planning/brand/app-store/LISTING.md` (2026-07-06). All non-marketing fields in `AppStoreMetadata.md` — bundle ID, category, age rating, encryption compliance, URLs, review notes, demo instructions — are unchanged and not reproduced here. (Note on this file's path: this filename is case-insensitively the same file as the 2026-06-05 draft on disk; that draft's content is fully superseded below, and remains recoverable in git history.)

Register key: **WARM** = brand register (peer-level, observational, lightly playful). **CLEAR** = money/consequence/legal register (spare, plain, no wit). Every copy block below is labeled.

---

## 0. What changed since the last drafts, and why

Two things happened since the July 6 listing draft that make it materially wrong on two claims, both corrected here:

1. **Savings is dark at launch, not live.** On July 21, Dwolla (the ACH processor) returned enterprise-floor pricing (~$5k/mo minimum, six-figure processing-history requirement, reserve) that prices them out at this stage. The team's response was the self-transfer pivot (`FUTURE-PATH-SELF-TRANSFER.md`): the member moves their own money between their own accounts, and Tithe verifies it happened, read-only, via Plaid, after the fact. That activates in the weeks after launch, not at Aug 1/10. Every prior draft's description said "money moves to your own savings, Tithe never takes a cut" in the present tense — that's not true today, so I removed it. Charity (Every.org) and fitness (HealthKit) are unaffected and fully live.
2. **Community's aggregate presence count now ships at launch.** `COMMUNITY-SPEC-2026-07-23.md` (dated today) rules that "N people practicing this week" ships day one, small numbers displayed without apology. This reverses the July 19 demo brief's assumption that aggregate stats wait for post-launch. The peer-to-peer circle/invite layer is still post-launch, density-permitting — so the listing below describes Community as editorial-plus-aggregate-count only, and does not claim an in-app friend-invite feature exists yet. (The July 6 draft's own screenshot flag had already caught a related risk here — an "Invite-only" claim App Review could test and downloaders could feel misled by — this draft resolves it by simply not making the claim, rather than by wordsmithing around it.)

Everything else (locked name, pricing, trial length, voice-register discipline) carries forward from the July 6 draft, which did excellent work on keyword strategy and register discipline that I kept largely intact.

---

## 1. App name (locked, no change)

> **Tithe: Own Your Attention**

25 characters — confirmed against the trademark phrase per `LISTING.md`'s July 6 note; not reopened here per the founder's lock.

---

## 2. Subtitle (30 characters max) — resolves the open HOLD

**Status this resolves:** the subtitle sat on a founder HOLD since 2026-07-06 (`LISTING.md` §2 — three candidates were left live, with "You set the stake. It holds." recorded only as a CMO-blessed working pick, founder sign-off still outstanding). Below are three fresh options plus a recommendation, so this can close tonight.

One research finding changed my approach from the July 6 candidates: the competitive-intelligence brief's behavioral-economics review (`COMPETITIVE-INTELLIGENCE-BRIEF.md` §5, citing Halpern) found that penalty-forward framing suppresses adoption roughly 6x versus authorship-forward framing — the brief calls this "load-bearing," and names it as the reason the tagline order is sovereignty first, consequence second. All three options below lead with the member's agency ("you") before naming the mechanism, for that reason. I also avoided the bare word "stake" in all three — Forfeit already owns that word in this category, and Forfeit's stakes are losses to a company, the exact opposite of what Tithe does; "stake" alone in a subtitle risks a half-second misread before the description clarifies it.

**Option A — recommended**
> You set the price. It holds.

28 characters. Verified: Y-o-u(3) sp(1)=4 s-e-t(3)=7 sp(1)=8 t-h-e(3)=11 sp(1)=12 p-r-i-c-e(5)=17 .(1)=18 sp(1)=19 I-t(2)=21 sp(1)=22 h-o-l-d-s(5)=27 .(1)=28.

Why this is the recommendation: it's the tightest possible compression of the already-approved tagline (`04_execution_doc.md` §III, "voice in practice" table: *"Your attention has a price. For once, you get to set it."*) rather than new, untested vocabulary. "It holds" carries two meanings at once — the app holds you to your word, and (once savings activates) the money holds, it doesn't leave your life. Doesn't repeat any word from the locked name.

**Option B**
> You set it. Real consequences.

30 characters exactly. Verified: Y-o-u(3) sp=4 s-e-t(3)=7 sp=8 i-t(2)=10 .(1)=11 sp=12 R-e-a-l(4)=16 sp=17 c-o-n-s-e-q-u-e-n-c-e-s(12)=29 .(1)=30.

Leans into "consequence" as the unowned category word the intelligence briefs flag (`2026-07-23-brief.md` §4: *"'Consequence' is not yet widely used as a consumer product descriptor. This is a gap Tithe can move into."*). Plainer, more search-legible than Option A, at the cost of sounding slightly more like a category claim than a brand line.

**Option C**
> You decide what it costs you.

29 characters. Verified: Y-o-u(3) sp=4 d-e-c-i-d-e(6)=10 sp=11 w-h-a-t(4)=15 sp=16 i-t(2)=18 sp=19 c-o-s-t-s(5)=24 sp=25 y-o-u(3)=28 .(1)=29.

Most conversational of the three, leans on "costs" rather than "price" or "consequence" — a genuine third register if the other two feel too declarative sitting next to the name.

**All three:** standard capitalization, no em dash, no exclamation, no emoji, no repeats of "Tithe / Own / Your / Attention" (already indexed via the name field), don't overclaim a specific mechanism (safe regardless of savings being dark), and cross-checked clean against the recommended keyword field in §4 (zero word overlap with any of the three, so this pick doesn't force a keyword rewrite).

---

## 3. Promotional text (170 characters max)

Rotates without a new build, so it's the cheapest field to keep current — I used it to state exactly what's live today rather than gesture at the fuller vision, and I'll flag when it should update once savings activates.

**Recommended — WARM**
> Before temptation arrives, you already priced it. Break the session, and something real happens: a donation moves, or a workout gets verified.

142 characters (counted by hand in 10-character groups; comfortably under 170).

Deliberately mentions only the two consequences live today (charity, fitness) — no savings claim, so nothing here needs to change at submission and nothing here needs a rewrite the day savings activates; it just gets a third clause added then.

**Alternate, for later rotation once savings is live**
> Focus apps track and nag. Tithe prices your attention instead: a real donation, a real workout, a consequence you set before you begin.

135 characters. Kept in reserve rather than used now — "focus apps track and nag" reads slightly sharper once there are three consequence paths to point at, not two.

---

## 4. Keywords (100 characters max, comma-separated)

> `savings,charity,commitment,accountability,stakes,session,algorithm,audit,willpower,goals,redirect`

**97 characters.** Counted word by word: savings(7) charity(7) commitment(10) accountability(14) stakes(6) session(7) algorithm(9) audit(5) willpower(9) goals(5) redirect(8) = 87 letters + 10 commas = 97.

What's deliberately excluded and why:
- **"tithe," "own," "your," "attention"** — already indexed via the locked name field; repeating them here wastes characters the field-independence design of Apple's search index doesn't need.
- **"price," "holds" / "consequence(s)" / "decide," "costs"** — whichever subtitle option (§2) the founder picks, none of these three collide with the keyword list above, so the keyword field doesn't need rework regardless of which subtitle wins.
- **"focus," "screen time," "mindfulness," "productivity," "presence," "deep work"** — saturated by Opal, Freedom, Headspace-adjacent apps (`ASO-TEARDOWN.md`); ranking against that volume is expensive, and per the brand's own positioning, wrong to compete on. Tithe isn't trying to win the "focus app" search; it's trying to win the "real consequence" search.
- **Provider names (Plaid, Dwolla, Every.org, ACH)** — compliance/internal vocabulary, not user search terms, and not something to surface in customer-facing ASO copy.
- **"invite"** — deliberately left out. The in-app peer-invite layer is post-launch (see §0); a keyword implying it exists today, even though keywords aren't a visible claim the way description prose is, is the kind of small inconsistency worth just not creating.

"Redirect" is the one addition versus the July 6 keyword field — core mechanic vocabulary ("priced attention... redirects") that wasn't previously used anywhere in the name, subtitle, or old keyword field.

---

## 5. Description (4000 characters max)

**≈2,450 characters** (well under the limit — counted by hand, paragraph by paragraph; recommend a final paste-and-confirm in App Store Connect's live counter before submission, standard practice regardless of who drafts the copy, since ASC is the authoritative counter). The opening two sentences are written to stand completely alone, since that's roughly what shows before the "more" truncation on an iPhone product page.

Register tags are inline in brackets for the founder's and counsel's benefit; delete the bracketed tags before pasting into App Store Connect. The two CLEAR-register blocks (money mechanics; the legal/subscription block) are the ones that should get a compliance pass — everything else is WARM.

```
[WARM] Your attention is already going somewhere. Every app on your phone was built to take it before you notice it's gone. Tithe prices it instead. You decide what breaking your focus costs you, and the app holds you to it.

[WARM] This isn't a screen-time report or a lecture. It's a commitment you make to yourself, with a real cost attached, set before the moment you're tempted to break it.

How it works

[WARM] Before a session starts, you choose what a broken commitment costs: an amount, and where it goes.

[CLEAR] Two paths are live today. Break a session, and a donation reaches the charity you picked, through Every.org. Or a workout you complete gets verified through Apple Health. A third path is arriving soon: your own savings.

[WARM] You also choose which apps go quiet for the length of the session. Screen Time-level blocks activate on exactly what you flagged, and nothing else is touched.

[WARM] Before any of that, there's the Algorithm Audit: specific questions about the apps you already use, and how their feeds, streaks, and notifications are built to keep you inside them. It doesn't lecture. It's a mirror, and the discomfort is the point.

[WARM] Community is a small, Tithe-written collection on presence and attention, plus one line that shows how many people are practicing this week. No feed. No profiles. No comments. Everything here is written by Tithe, not by other members.

What this isn't

[WARM] There are no streaks. No score, no badge, no leaderboard, no weekly report with a smiley face. Tithe doesn't coach and it doesn't nudge. You already decided what your attention is worth. Tithe holds you to it.

Who this is for

[WARM] This isn't for everyone, and it doesn't try to be. It's for people who already know what an uninterrupted hour is worth to them, and are ready to put a real number on it.

[CLEAR] 14 days, full access, before anything is charged.

Tithe requires a subscription after the trial.
Annual: $79.99/year
Monthly: $9.99/month

Payment is charged to your Apple ID account at confirmation of purchase. Subscription automatically renews unless canceled at least 24 hours before the end of the current period. Your account will be charged for renewal within 24 hours prior to the end of the current period. You can manage and cancel your subscriptions in your Account Settings on the App Store after purchase.

Terms of Service: https://takeyourtithe.com/terms
Privacy Policy: https://takeyourtithe.com/privacy
```

**Notes on specific choices:**
- Pricing is annual-first per instruction (Annual line precedes Monthly), and the "(save 33%)" discount callout from the original `AppStoreMetadata.md` draft is removed — `ASO-TEARDOWN.md` §5 flags any percentage-off framing as the exact "Freedom anti-model" (perpetual-discount erosion) Tithe's pricing integrity is built to avoid, and the brief separately bans discount/urgency framing outright.
- The legal/subscription paragraph is preserved verbatim from `AppStoreMetadata.md` rather than rewritten for style — it's already-established compliance language and shouldn't get a copywriter's polish pass without a legal re-review.
- Zero em dashes anywhere in this document, per the voice guide's short-form-copy rule (em dashes are permitted in essays, absent from app copy) and `CopyBank.swift`'s header ("No em dashes, no exclamation points, no emoji, no bold").
- No mention of "Apple Watch" specifically — the brief's own framing is "HealthKit-verified movement," and HealthKit step data doesn't strictly require a Watch, so I used "Apple Health" rather than hard-coding hardware that might not be required.
- Nothing here names a competitor, per brand law (no feature-comparison framing) — "screen-time report," "a lecture," "no streaks," "no score" do the differentiation work without naming Opal, Forest, or anyone else.
- Banned-vocabulary sweep: no "intentional," "slow living," "anti-hustle," "digital detox," "co-pilot," "optimize," "unlock," "empower," "elevate," "curate," "level up," "supercharge," "disrupt," "innovate," "mission," "vision," "excited," "game-changer," "revolutionary," or "launch" anywhere in the copy.
- Deliberate divergence from `YC-APPLICATION-DRAFT.md`: that document describes the third consequence as "savings or investment account" (accurate to the fuller product vision, and fine in an investor-facing document). This listing says only "your own savings" — the July 6 draft's own Open Questions flagged "investment account" as an unresolved Guideline 3.2.1(viii) exposure; rather than carry an open legal question into a submission-facing document, I used the conservative option that was already on the table. Worth a line to counsel either way, but this draft doesn't need their answer to ship clean.

---

## 6. What's New (Version 1.0)

> Tithe is here. Set your first session. Choose what it costs you. Begin.

71 characters — well within the field's generous limit (not one of the tightly constrained fields, but printed for completeness). Matches the rhythm of every prior draft's 1.0 entry; kept deliberately spare rather than listing features, per "the first 90 days" doc's instruction that What's New is not a feature-bullet surface.

---

## 7. Out of scope for tonight

- **Screenshots.** Tracked separately per `YC-AND-LISTING-PLAN.md` Track B: capture window is July 24–28, deliberately scheduled *after* the presence-line build lands so the shots reflect final launch state. Not drafted here to avoid producing caption copy against a screen sequence that hasn't been shot yet. When that work starts, the six-to-eight-screenshot arc from `LISTING.md` §6 (thesis → commitment → shield → fork → ledger → membership) is the right starting structure, with two corrections carried forward: no screenshot should claim an "invite-only" community feature (still not live, see §0), and any consequence-preview screenshot showing a dollar amount and destination should stay CLEAR register, not WARM.
- **Category (Productivity / Lifestyle).** Unchanged from `AppStoreMetadata.md`; not reopened here since it wasn't part of tonight's ask.
- **Privacy labels.** Per the plan, unchanged for Aug 1 — the Transactions/Plaid expansion rides self-transfer activation post-launch, not the launch build.

---

## 8. Compliance checklist (self-audit against the brief's hard constraints)

- [x] Savings described as arriving/dark, not as a live transfer — §5, "How it works."
- [x] Community described as read-only editorial + aggregate count only, no claim of a live friend-invite or peer-presence feature — §5, and §0 explains the correction.
- [x] No user-generated content implied anywhere.
- [x] No banned vocabulary (list above, §5 notes).
- [x] No discount or urgency framing anywhere (subtitle, promo text, description, what's-new all swept).
- [x] Every claim traceable to a shipped, tested capability per `STATUS.md` and `DEMO-BRIEF-2026-07-21.md` — nothing describes a feature the app doesn't do.
- [x] Every constrained field character-counted and printed beside it (§2–§4, §6).
- [ ] **Still needs a pass from `tithe-legal-compliance`:** the CLEAR-register money paragraph in §5 and the subscription/legal block, per the same discipline the July 6 draft flagged and per the task's routing instruction — nothing here should be treated as cleared until that review lands.
