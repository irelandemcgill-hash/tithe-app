# Tithe — Counsel Review Packet: The Witness, member-facing language

**Date:** August 28, 2026 (rev. 2 — supersedes the Aug 24 packet in full)
**From:** Ireland McGill, founder
**Re:** Follow-up to the 25-question clearance of August 16, 2026 (Plaid
Transactions + Refresh Transactions scope). The mechanic cleared in principle
is now built and in TestFlight (build 29). This packet asks for review of the
**member-facing language** that implements it, plus one finding on the public
privacy policy.

Every quoted string below is verbatim from the shipped build.

---

## 1. Background — what the app now does (unchanged in scope since Aug 16)

Tithe never initiates, transmits, holds, or instructs the movement of money.
When a member ends a focus session early, the app records that the member
**owes their own commitment**: moving a chosen amount from their own checking
account to their own savings or brokerage account. The member makes that
transfer themselves, at their bank. Tithe then **verifies it happened** —
read-only, via Plaid Transactions on the destination account the member
linked — and marks the obligation settled. Where the connected institution
structurally cannot be observed, the member may instead confirm on their own
word; such confirmations are permanently marked unverified and are never
counted in any aggregate figure.

Until the obligation is settled or confirmed, the member cannot start a new
focus session. No fee, penalty, or payment to Tithe is involved at any point.

## 2. The commitment (replaces the former ACH debit authorization)

Shown at account-linking, with an unchecked checkbox the member must tick.
It is a first-person statement of the member's own intent — not an
authorization granting Tithe any power. **Revised Aug 28** (a design-language
review retired several terms and finalized the wording); one universal
sentence, no amount or deadline inside the pledge:

> "I will move the money myself when a Tithe is due."

Displayed alongside it, describing what Tithe does and cannot do:

> "Tithe watches for the transfer and records it when it arrives. It cannot
> move money on your behalf."

The 7-day verification window is no longer part of the pledge sentence; it
remains a disclosed product fact (the linking screen's "We look back 30
days…" disclosure, and the in-app line "The 7 days passed. The transfer
hasn't moved." when a window closes unmatched).

- Stored on acceptance: the exact text plus a timestamp, locally and in our
  backend under consent type `commitment`. The former `ach_authorization`
  consent type is no longer written or read anywhere in the app.

**Ask 2a:** Is the universal pledge acceptable given the amount and timing
now live in surrounding disclosures rather than the pledge itself? If you
prefer the amount or the 7-day figure inside the sentence, say so — either
lands as a single text substitution.

## 3. The consent moment (previously reviewed copy, unchanged — for context)

Shown before the destination account is linked:

> **"Tithe looks. It never touches."**
> "Tithe gets read-only access to the financial account you link."
> "We look back 30 days to verify your transfer. We cannot move your money,
> and we do not keep your transaction history."
> "Once the transfer is matched, we keep that match and discard the rest."
> Button: "Link savings or brokerage account"

## 4. New member-facing surfaces (built Aug 23–24, in build 29)

**The moment a session is ended early** (confirmation screen), savings path:

> "Your Tithe is due" · "Into your savings, moved by you. Carried until you
> deliver it." · button: "Move it and step away"

(Replaces a legacy sentence — "Settles to your linked account in 1 to 3
business days" — that described the discontinued money-movement design and
was inaccurate under the current one.)

**The home-screen obligation card**, by state:

| State | Language |
|---|---|
| Outstanding (linked) | "Put $25 from checking into your savings." — button: "I've made the transfer" |
| Outstanding (no account linked) | "Link the account you put it into, so Tithe can see it arrive." — button: "Link account" |
| Outstanding (charity method) | "Give $25 to [cause] within 7 days." — button: "Give now" |
| Window passed unverified | "The 7 days passed. The transfer hasn't moved." |
| Claimed, verification pending | Label "TRANSFER PENDING" — "Tithe is watching for it." |
| Bank reversed a matched transfer | "Your bank reversed the transfer. It stays open until you move it." |
| Verified | "reached savings" / "reached investments" — shown only after Plaid verification |
| Confirmed on the member's word | "on your word" |

**The self-confirmation path** (only offered when verification is
structurally impossible for the connected institution):

> Explanatory lines by cause: "Tithe isn't allowed to look yet." /
> "Your bank doesn't let Tithe look right away." / "No account to watch." /
> "Your bank disconnected."
> Button: "Confirm on my word"

The offer is decided by a fresh capability check at the moment of the tap;
it is structurally impossible for the app to offer self-confirmation for an
account the verification system can observe.

**Ask 4a:** Any of the above lines you would change before public release?
**Ask 4b:** Comfort check on "Tithe is watching for it." and "reached
savings" — the app never claims funds "reached" a destination without a
Plaid-verified transaction behind the claim.

## 5. Finding — the public privacy policy contradicts the current app

The live page at takeyourtithe.com/privacy (effective July 24, 2026):

- References **Dwolla** and **Social Security number** collection four
  times. The Dwolla integration was removed August 6; the app collects no
  SSN and moves no money.
- Does **not** describe the Plaid **Transactions** access the app now uses
  (read-only transaction history on the linked destination account, 30-day
  look-back, match-and-discard retention).

App Review compares the linked policy against observed app behavior, and the
policy is also our public representation to members. We have held off
publishing any rewrite so counsel sees it first.

**Ask 5a:** Please review a rewrite that (i) removes Dwolla/SSN, (ii) adds
the Transactions collection and its retention posture (match kept, remainder
discarded, no transaction history stored), (iii) keeps everything else. We
can draft it for your markup or work from yours — whichever is faster.
**Ask 5b:** Does the effective-date change require member notice under our
current terms?

## 6. Timeline context

TestFlight cycle 1 is live now (Plaid sandbox). We intend to submit for App
Review around **September 18** targeting an **October 1** release. To hold
that, we would need your responses on Asks 2a and 5a by **~September 7**, and
final sign-off by **~September 15**. Please tell us if that is unrealistic.

---

*Reference:* the August 16 clearance is memorialized in our internal
`DECISION-2026-08-16-counsel-cleared.md`; screenshots of every screen quoted
above are available on request.
