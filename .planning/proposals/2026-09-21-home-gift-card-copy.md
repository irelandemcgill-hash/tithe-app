# Proposal — Home obligation cards, Philanthropy (gift) copy

**Date:** 2026-09-21
**Author:** tithe-copy (draft only — every string below is PROPOSED, not final)
**Defect:** verified-in-code by the controller, 2026-09-21. `ObligationSurface.resolve` admits
`.cause` records (`Tithe/Services/ObligationSurface.swift:21`), but the outstanding and settled
cards on the redesigned Home are written Future-only:
`Tithe/Screens/Redesign/HomeScreen.swift:534` (`Copy.toFuture`, "to Future"),
`:1072–1076` (`Copy.completeTransferNote`, second clause of `CopyBank.Obligation.refusalNotice`,
"Reclaiming starts again once you move it."), `:741` / `:1088` (`Copy.reachedFuture`, "reached
Future"). A member who owes a gift is told it is going "to Future" and offered "Complete
transfer." `RedesignHomeMapping.swift:156–166` confirms there is no `method` or cause-name branch
feeding these three lines today — this is a mapping gap, not a display bug, but that is
engineering's fix to scope; this proposal is copy only.

**Register precedent used:** on Home, the outstanding/settled cards name the *path*, not the
specific instance — "to Future" / "reached Future," never the linked account's own name (that
specificity lives one tap away, on the fulfil screen and the ledger: `RedesignObligationMapping
.ledgerLabel` reads "$N to <charity>," `CopyBank.Obligation.causeHeadline` reads "To <cause>,
given by you"). The candidates below hold that same line, because it also solves the layout
problem: a charity name is member-chosen and unbounded in length; the path name "Philanthropy"
is not.

**Verb precedent used:** the pre-release fixes (Hunt #20, `RedesignObligationMapping
.fulfillCopy:118–150`) already ruled that a Philanthropy record reads "give," never "move" or
"transfer" — `CopyBank.Obligation.giveCTA` ("Give now") and `giveInstruction` ("Give $N to
<cause>…") are both final. The blocking-note candidate below reuses that verb rather than
inventing a third one.

**FD-129(c) constraint honored:** `giveInstruction`'s "within N days" is a live, final,
*disputed* claim — the founder's own open-decisions register calls it false (gifts have no
deadline in code; "Give now" works forever). Nothing below repeats it. No new deadline language
is introduced anywhere in this proposal.

---

## Slot (a) — destination line under the amount, OUTSTANDING card

Future analog: `Copy.toFuture` = **"to Future"** (9 characters), `HomeScreen.swift:534`.

**Can an existing final string serve as-is?** No. `causeHeadline` ("To <cause>, given by you")
is a full sentence in a different register and would repeat the amount already on the card
("given by you" tells the member something they already know — they just set the amount). No
final string in `CopyBank.Obligation` is a bare two/three-word destination fragment for a gift.

**P-64a — "to Philanthropy"**
- 15 characters, fixed. A 30-character cause name changes nothing — the path name never varies.
- Three-question test: tells current state (where the outstanding amount is headed) in
  combination with the amount line above it; not inferable from the amount alone. Passes.
- Voice law: no em dash, no exclamation, no emoji, no urgency, no cliché. Capitalization matches
  the sibling final strings exactly — lowercase-initial fragment, capitalized proper path name,
  same convention as "to Future."
- 30-character-name behavior: no effect. The charity's own name never appears in this slot.

**P-64b — "to \<cause\>"** (fallback **"to your cause"**, the shipped fallback noun)
- "to your cause" (fallback) = 13 characters. With a real cause name, length is unbounded:
  "to " (3) + a 30-character name = 33 characters, roughly 3.7x "to Future"'s 9.
- Three-question test: tells current state, and is *more* specific than P-64a (names exactly
  where the money is going, which "to Philanthropy" does not) — stronger on the third question.
- Voice law: clean (same fragment convention as above); no violation from the variable name
  itself.
- 30-character-name behavior: near-certain wrap to a second line at the card's width (the `Text`
  views on this card carry no `lineLimit` or truncation today — confirmed by reading
  `HomeScreen.swift:527–544` — so it wraps rather than clips, but the card was built to this
  slot's 9–14 character ceiling and a wrapped destination line has not been visually verified
  against the reference).

**Recommendation: P-64a.** The tradeoff is real — P-64b is more informative in the one place a
member glances first, but it inherits a charity name's length with no ceiling, and Home has
already drawn its own line at the path-name level of abstraction for this exact slot (the
Future card doesn't name the specific linked account here either). P-64a is layout-safe by
construction and consistent with that existing precedent; the specific charity name is never
more than one tap away (fulfil screen headline, ledger row).

---

## Slot (b) — blocking note, OUTSTANDING card

Future analog: `Copy.completeTransferNote` = **"Reclaiming starts again once you move it."**
(drawn from `CopyBank.Obligation.refusalNotice`'s second clause, `HomeScreen.swift:1072–1076`).
No one-line ceiling applies here — the source clause is a full sentence and already wraps in the
shipped Future card at this width; character counts are given for reference, not a line budget.

**Can an existing final string serve as-is?** No. `refusalNotice`'s second clause is written for
a self-transfer ("move it"); no existing final string states the equivalent blocking fact for a
gift.

**P-65a — "Reclaiming starts again once you give it."**
- 43 characters. One word swapped from the shipped clause ("move" → "give"), both four letters —
  no length or wrap change versus the string it replaces.
- Three-question test: tells current state (reclaiming is blocked) and explains something not
  inferable from the interface (that the block is tied to this specific action). Passes — same
  basis the founder already accepted for the Future clause under ruling R-C13.
- Voice law: no em dash, no exclamation, no emoji, no urgency (no deadline language, honoring
  FD-129(c)), no cliché, standard capitalization.

**P-65b — "Reclaiming starts again once you give."**
- 40 characters. Drops the object ("it"), intransitive, matching `giveCTA`'s own standalone verb
  use ("Give now").
- Three-question test: same result as P-65a.
- Voice law: clean, same as above.

**Recommendation: P-65a.** "Give it" is the complete, natural construction and keeps exact
grammatical parallelism with the shipped "move it" — a member who has seen the Future card
before reads the same sentence shape with one word changed. P-65b's dropped object reads
slightly clipped in isolation; the tradeoff is two characters of economy the sentence doesn't
need (this line already wraps).

---

## Slot (c) — destination line under the figure, SETTLED card

Future analog: `Copy.reachedFuture` = **"reached Future"** (14 characters),
`HomeScreen.swift:741, :1088`.

**Can an existing final string serve as-is?** No. Same gap as slot (a): nothing in `CopyBank
.Obligation` is a short past-tense destination fragment for a settled gift.

**P-66a — "reached Philanthropy"**
- 20 characters, fixed regardless of cause name — same reasoning as P-64a.
- Three-question test: tells current state (this obligation is settled, and where it went) in
  combination with the figure and "Settled" line already on the card. Passes.
- Voice law: clean; lowercase-initial fragment + capitalized path name, matching "reached
  Future" exactly.
- 30-character-name behavior: no effect, the name never appears here.

**P-66b — "reached \<cause\>"** (fallback **"reached your cause"**)
- "reached your cause" (fallback) = 19 characters. With a real cause name: "reached " (8) + 30
  characters = 38 characters — the worst wrap risk of any candidate in this proposal, on a card
  that is otherwise the most compact one on Home (figure, one caption line, "Settled," Done).
- Three-question test: same as P-66a, more specific.
- Voice law: clean.

**Recommendation: P-66a.** Same tradeoff as (a), sharper here: the settled card is visually the
smallest of the three states and has the least room to absorb a wrapped line. Consistency with
P-64a also means the member sees the same word, "Philanthropy," at both the outstanding and the
settled stage of the same record — one fewer thing to parse.

---

## No new string needed

The pill CTA on the outstanding card is **"Give now"** — `CopyBank.Obligation.giveCTA`, already
final, already shipped on `HomeView.swift:1144` for exactly this case, and already reused
correctly by `RedesignObligationMapping.fulfillCopy` on the fulfil screen (Hunt #20). It should
route to the same place on Home. No copy work here — this is a wiring fix (the outstanding card
needs to select `giveCTA` over `completeTransferCTA` when `record.method == .cause`), which is
outside this proposal's scope.

---

## Grant wording the founder could use

> P-64a, P-65a, P-66a
