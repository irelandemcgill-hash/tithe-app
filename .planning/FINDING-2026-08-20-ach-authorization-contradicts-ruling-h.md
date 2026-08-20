# Finding — the ACH authorization still authorizes Tithe to move money

**Found 2026-08-20** during the link-account comp implementation walk, one
screen after the consent moment. **Status: staged as evidence — money-path
copy, counsel-adjacent; founder converts.**

## The contradiction, verbatim

The consent step (comp, D2r2) promises:

> "We cannot move your money, and we do not keep your transaction history."

The very next screen (`completeContent`, Screen9B) asks the member to accept:

> "I authorize Tithe to debit [checking] $N each time I end a focus session
> early, and to transfer that amount to [savings]. This authorization stays
> in effect until I revoke it…"

Under Ruling H Tithe **never** debits, transfers, holds, or instructs. This
authorization is Dwolla-era (`achAuthorizationText`, Screen9B ~line 360;
written to `tithe.poa.authorizationText`, which SettlementService and
ConsequenceService still read). It authorizes an act the product no longer
performs and directly contradicts the consent copy one screen earlier — a
member reading both back-to-back sees Tithe claim it cannot move money and
then request authorization to move it.

## Also on that screen

"When focus breaks, $10 moves from checking to savings." — agentless
"moves"; under the witness model the MEMBER moves it. Needs the same
rewording pass.

## Why not fixed in this lane

The replacement wording is a founder + counsel call (it is the consequence
moment's legal text), and the `tithe.poa.authorizationText` key is consumed
by settlement plumbing — Slice 4's territory, where the witness replaces
that flow entirely. Recommend: fold the rewrite into Slice 4's spec as a
named task, with counsel's standing instruction (personal-information
protection, honest claims) applied to the new text.
