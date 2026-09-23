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

| P | Where | Option A | Option B |
|---|---|---|---|
| P-69 | headline | Community, soon. | Bring someone. |
| P-70 | sub line | Members will share where their attention went. Until then, bring someone. | The shared space opens in a later update. Until then, one friend who keeps their sessions. |
| P-71 | CTA | Invite a friend | Invite a friend |
| P-72 | share sheet line | Join me on Tithe. takeyourtithe.com | same |

Voice check: no exclamation, no em dash, no emoji, no urgency, no feature bullets, sentence-case
quiet headline with a full stop (the tab's own house style: "Members, this week.").

## Build shape (no gated file, no new `#if`)

`RedesignCommunityTab` gains a `.placeholder` state that draws a new `RedesignCommunityPlaceholder`
block inside the existing screen chrome (tab bar, ground, grain), with the feed never fetched in that
state. Pins: the four strings, the state, and that the feed service is not loaded. Captures before
landing: simulator, Debug, text size large, in-shell.

Grant wording: "Community option A with P-69 to P-72" or "Community option B with P-69 to P-72", or
her own edits to any line.
