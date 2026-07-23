# Tithe — Community Tab Specification
**Decision record · July 23, 2026 · Pre-launch · v2 (final)**

This document is the canonical spec for the Community tab and circle layer. It records
what was decided and why. Anything not permitted here is not permitted. When
implementation pressure suggests an addition, check it against the Brand Law Additions
(§6) before writing code.

## 0. Governing principle

The Community tab's job is to make the practice feel legible and shared in the moments
between sessions — without ever becoming a destination the app drives traffic to. It is
measured by resonance (share-sheet sends, retention differential among readers), never
by visits or time-on-tab. A quiet tab is a working tab. The circle exists to join the
practice, never to witness it.

## 1. Editorial layer — DECIDED (launch identity)

**1.1 Corpus.** Eight Tithe-authored essays, presented as a shaped body of work with a
reading order — a finished small publication, not a backlog. Plus one typographic quote
card, rotating weekly.

**1.2 Cadence — publicly finite seasons.** Publishing runs in named, finite seasons:
Season One is twelve letters, then a pause. The eight launch essays plus four new pieces
complete the season, released weekly once announced. The pause between seasons is stated
up front and is itself on-brand — the growth-by-refusal company refusing to publish is
the most credible thing it can do. **Operational condition: do not announce Season One's
schedule until the remaining four essays are written and banked.** A finite, fully-banked
season cannot produce the missed-week brand event; an open-ended promise can. Future
seasons are commitments made one at a time, each announced only when banked.

**1.3 Availability without invitation.** Essays are never locked, including during
active sessions. No surface ever invites reading:
- Session screen: bare. No essay cards, no "while you focus," no content of any kind.
- Completion screen: bare. Never surfaces an essay. (Never, deliberately stronger than
  sparingly — "sparingly" is unenforceable against future growth pressure; "never" is
  enforceable.)
- The library is open; no librarian taps shoulders. A member whose session purpose is
  reading can navigate to Community mid-session and the app neither stops nor beckons her.

**1.4 Outbound.** The system share sheet is the only outbound action on essays and quote
cards. No in-app share-to-circle channel, ever — sharing to a person via the share sheet
is fine; a dedicated in-app sharing surface builds the banned feed one card at a time.

**1.5 No unread states.** No badge on the Community tab icon, no unread dots on essays,
no "new" pills, anywhere, ever. An unread indicator is a debt the member owes the app;
essays wait the way books wait.

**1.6 Measurement.** Share-sheet sends per essay; retention differential between members
who read and members who don't. If flat, the fix is better essays, not mechanics.

## 2. Presence layer — DECIDED (ships at launch)

**2.1** Aggregate presence ships at launch ("N people practicing this week"), presented
as a **state, not a metric**:
- No trend line, no history, no week-over-week comparison, no personal position within
  the number.
- Small numbers are displayed without apology — intimacy reads as authenticity at launch
  scale; forty other people practicing is a fact, not an embarrassment. The risk was
  never a small number but a visibly declining one, which the no-history rule removes.

**2.2 Succession.** Circles supersede aggregate presence once circle density arrives;
the two do not coexist long-term. **Ireland to set: the density threshold that triggers
the transition. Placeholder: ___% of members have ≥1 circle connection.** Without a
number the transition never happens.

## 3. Circle layer — DECIDED (post-launch, density permitting)

**3.1 Formation.** Intentional connections only — code or link, one person at a time.
No contact-list sync, ever. Circles are mutual to form.

**3.2 Visibility rule — "now and next, never before."** A circle member can see:
- Whether you are in a live session (present tense only), and
- Scheduled intentions ("Sarah is sitting down at 8pm").

A circle member can never see:
- Any session history, timestamps, or "last practiced" indicators,
- Whether an expired intention was kept — expired intentions vanish with no
  completed/missed signal. The gap between intention and follow-through belongs to the
  member alone.

Rationale: the 36-hour trail was rejected as a streak in disguise (a decaying badge
maintained through regular practice), a surveillance surface (absence displayed to
people who know you), and a variable-reward check-in loop ("is anyone lit?") — all three
named by Tithe's own Algorithm Audit.

**3.3 Broken-session opacity.** If a member breaks a session early while visibly live,
her circle sees only the light go out — identical in every respect to completion. The
circle never learns how a session ended. The private consequence mechanic never leaks
into social space; no live session is performed under threat of visible failure.

**3.4 Per-session privacy toggle.** Any session can be run invisibly — the circle sees
nothing, not even live status. Chosen stakes, chosen witnesses, chosen every time.

**3.5 Join mechanics.** Joining a live or scheduled session means starting your own
session — your own duration, your own stakes — overlapping theirs. No inherited terms,
no shared failure. Co-presence is visible during overlap (names/avatars); the record
evaporates when sessions end. No "practiced with you Tuesday" — that is history, and
history is banned.

**3.6 Silent symmetric disconnection.** Either party can leave a circle without
notification to the other — no "removed you," no decrementing visible count. Circles
can be quietly pruned.

**3.7 Empty-circle state.** Pre-density, the circle surface does not assert itself: no
"grow your community" CTA, no illustration begging for connections. One quiet line
explaining circles, one unemphasized connect action, nothing more.

**3.8 Notifications.** None for live sessions, ever — a push saying someone started
focusing is notification re-entry aimed at people trying to quit it. Scheduled sessions
may carry an invitation only if: (a) member-initiated as a deliberate act, never
automatic on scheduling; (b) receivable only by circle members who opted in to
invitations; (c) default off. A member can go her entire Tithe life without receiving a
social notification.

## 4. Killed — do not revive

- **Letters to the editor / selective publication of member reflections.** Selective
  publication by an authority is a variable-ratio reward with a human in the loop; the
  possibility of publication converts the hour into performance, contradicting "quiet
  proof, not broadcast" at the level of member motivation.
- **Friends-as-feed / ambient social layer.** Any passive visibility of member activity
  beyond §3.2.
- **The 36-hour presence trail.** See §3.2.
- **In-app share-to-circle.** See §1.4.
- **Contact-list sync.** See §3.1.

## 5. Deferred — decide post-launch

- **Member contribution.** None at launch. Standing front-runner when revisited: the
  private mirror (member writes a line about her own session, surfaced back only to her
  in a periodic review — zero display, zero moderation, zero editorial labor, and it
  builds a consent-ready corpus if aggregate authorship is ever wanted). Also on file:
  aggregate authorship (unattributed weekly list of what members did with the hour) and
  private replies to Tithe. Both create weekly founder obligations and are deferred for
  that reason.
- **Shared hour** (synchronized all-member session at a fixed weekly time). The
  strongest belonging mechanic available under the brand law; revisit alongside the
  aggregate-presence data once live.

## 6. Brand Law Additions — ADOPTED

Append to the existing brand law:
1. No in-app share-to-circle channel.
2. The circle sees now and next, never before. No member history is ever visible to
   another member.
3. Session outcomes are never visible to anyone but the member. A broken session and a
   completed session are indistinguishable to observers.
4. No unread indicators anywhere in the product.
5. The session screen and completion screen carry no content.
6. Presence is a state, never a metric: no trends, no histories, no comparisons.
7. Any session may be practiced invisibly, at the member's sole discretion.
8. Departures are silent. No one is notified of being disconnected.

## 7. Decision history

For future revisiting, the contested calls and their resolutions:
- **Cadence:** weekly open-ended was chosen, then reversed to publicly finite seasons on
  July 23. Rationale: an open-ended weekly promise from a solo founder fails publicly at
  the first missed week; a banked finite season cannot.
- **Aggregate presence:** hold-until-density was chosen, then reversed to
  ship-at-launch as a state on July 23. Rationale: circles cannot reach density at
  dozens-to-hundreds of members, so holding aggregate left the presence layer dark
  indefinitely; aggregate is the launch-scale tool precisely because it pools everyone.
- **Completion screen:** "sparingly" was recommended; Ireland strengthened to "never."
  The stronger version is recorded as correct and enforced in §1.3.
- All six circle safeguards (§3.3–3.7, §1.5) proposed July 23 and adopted the same day.
