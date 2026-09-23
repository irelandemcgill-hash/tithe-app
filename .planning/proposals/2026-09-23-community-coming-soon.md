# Community tab: hidden contents, "coming soon", invite CTA (PROPOSAL, 2026-09-23)

Founder, verbatim (walking build 30): "I want to keep the community tab on for now, but I want the
contents to be hidden. Whenever a user clicks on the community tab, it should just say something along
the lines of "Community coming soon" and then also have a CTA area for them to invite a friend to join
them."

## What the tab does today (verified in code)

- `TitheApp.swift:700-712`: the tab mounts `RedesignCommunityTab`, the Tithe-authored editorial feed
  (Decision #17, founder GO 2026-07-15), which REPLACED an earlier coming-soon state (task #91).
- The V2 social layer (`CommunityView`, `FriendsListView`, `InviteLinkView`) never mounts; invite deep
  links are parked (`TitheApp.swift:719-724`: the token stays in UserDefaults unconsumed).
- `InviteLinkView` generates a tokened link through `CommunityService` against a per-member invite cap
  and the `resolveInviteToken` callable. Its copy ("Invite to Your Table", …) is pre-redesign and not
  in the register as final for this surface.

## Two ways to build it

**A. Her words as given.** Headline "Community, soon." plus one sub line, then the invite CTA.
Risk to name out loud: App Review Guideline 2.1 (completeness) lists placeholder content, and a tab
whose whole surface says "coming soon" is the textbook example. Not a certainty, but a real reason
for a rejection on the first submission.

**B. Invite-first (recommended).** The tab becomes an invite surface: headline about bringing
someone, one sub line that says the shared space opens in a later update, the same CTA. Same intent,
no placeholder wall for a reviewer to point at.

## The CTA, both options

"Invite a friend" opens the iOS share sheet with one line and `https://takeyourtithe.com`. No token,
no invite cap, no backend call: the parked V2 machinery stays parked, and nothing new needs a deploy.
When the App Store link exists it replaces the site link (one constant).

## Proposed copy (P-items; none final until she says so)

REVISED 2026-09-23 against `Tithe Verbal Identity, Brand Voice` (founder's file, same day). The first
draft's "Invite a friend" and "Join me on Tithe" failed its test 4 (could belong to any app), and
"Community, soon." said nothing. The revision leads with an observation (principle 2), keeps the
system state plain (principle 6), and uses Member, never user.

| P | Where | Line | Why this line |
|---|---|---|---|
| P-69 | headline | An hour is easier to keep with company. | An observation with a real idea; concrete unit (hour); no instruction, no identity claim |
| P-70 | sub line, plain state | This space opens in a later update. | System state, fewest words, no promise beyond what the code will do |
| P-71 | CTA | Bring someone. | Ownership language, one verb; matches the house CTAs ("Give now", "Start reclaiming") |
| P-72 | share sheet line | Decide where your attention goes, and what it's worth. I'm on Tithe. takeyourtithe.com | The brand's own sticky line plus one first-person sentence the Member can edit before sending |

Option A (a bare "coming soon" headline) is withdrawn: it fails the voice test and is the placeholder
case App Review names. If the founder wants the words "coming soon" somewhere, P-70 can read
"Coming in a later update." without changing anything else.

Voice check against the verbal identity: recognition before persuasion (P-69); observation before
instruction (P-69 precedes P-71); no motivation, no urgency, no exclamation, no "friend" as a
generic app noun; clarity rises with consequence (P-70 is the plainest line). Retired-word sweep:
none of owed, window, streak, discipline, focus, goal, user appear.

## Build shape (no gated file, no new `#if`)

`RedesignCommunityTab` gains a `.placeholder` state that draws a new `RedesignCommunityPlaceholder`
block inside the existing screen chrome (tab bar, ground, grain), with the feed never fetched in that
state. Pins: the four strings, the state, and that the feed service is not loaded. Captures before
landing: simulator, Debug, text size large, in-shell.

Grant wording: "Community with P-69 to P-72", or her own edits to any line.
