# What's New and Support URL — PROPOSAL (2026-09-22), not approved, not submitted

Two of the three listing gaps the 2026-09-21 decision sheet found (the third, the description, is
P-63). Every fact below was verified on 2026-09-22 by the controller unless labelled otherwise.

## 1. Support URL (required by App Store Connect; no candidate existed anywhere)

**Facts.** The app already names one support address: `mailto:support@takeyourtithe.com`
(`Tithe/Views/ReceiptView.swift:199`). The site serves `/privacy` and `/terms` (HTTP 200, checked
2026-09-22) and does NOT serve `/support` (404). App Store Connect requires an `http(s)` URL, not a
`mailto:` link. *Not checked:* whether `support@takeyourtithe.com` is a working mailbox that someone
reads. That is the founder's to confirm; Apple and members will use it.

**Options, the founder's choice:**

| | URL to enter | What it needs | Recommendation |
|---|---|---|---|
| **S-1** | `https://takeyourtithe.com/support` | A `/support` page on the Canva site (website work: routes to the `tithe-website` agent, not this lane). One line of copy on it is enough, e.g. the support address; that copy is a website string, outside the app's copy register. | **Recommended** if the page can exist by Wednesday: it is the pattern `/privacy` and `/terms` already use, and it can hold the address, the FAQ later, and a deletion-request note (Guideline 5.1.1(v) reviewers look for one). |
| **S-2** | `https://takeyourtithe.com/` | Nothing; live today. | Acceptable fallback. Apple accepts a home page. Weak because the home page has no visible support contact (*not checked by eye this session*). |

Grant wording: "support url S-1" or "support url S-2". If S-1, also say "route the support page"
and the website agent gets a brief.

## 2. What's New (version 2.0, build 29; the field is required for every version)

**Facts.** This is the first App Store release, so there is no previous version to describe.
Apple's field still has to be filled. House law: no exclamation points, no urgency, no cliches, no
feature-benefit bullets, ownership language, plain sentences. The decision sheet excluded the old
"Version 1.0 (launch)" line from `LISTING.md` (STALE; uses the retired word "stake").

**Candidates, PROPOSED (P-67), each one line, none final:**

- **P-67a** "First release." (14 characters)
- **P-67b** "Tithe's first release. Choose the apps, the time, and your Tithe." (66 characters; every claim is the same one P-63 makes, already verified: `TITHE.md:14-16`)
- **P-67c** "The first release of Tithe." (27 characters)

Three-question test: all three say where the member is (a first release); none explains a
mechanic the listing does not already carry. Voice check on all three: no em dash, no exclamation,
no emoji, no urgency, standard capitalization; "your Tithe" in P-67b is the amount, per design law.

**Recommendation: P-67a.** It is true, it is quiet, and it will be replaced by real release notes
in the first update. P-67b is the choice if the founder wants the field to carry the pitch.

Grant wording: "P-67a" (or b, or c, or her own line).

## Not in this file

The description (P-63, waiting), the promotional text and keywords (both PASS on the decision
sheet, with the "savings" / Future claims now TRUE since the 2026-09-22 deploys and flag), and the
App Review notes (`2026-09-20-app-review-notes-DRAFT.md`, whose `[DEPENDS: …]` tags for the
functions deploy, the savings flag and FD-126 can now be stripped; the products and FD-130(c) tags
still stand).
