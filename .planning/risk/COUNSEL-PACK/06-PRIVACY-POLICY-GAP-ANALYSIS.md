# Privacy Policy Gap Analysis — Litigation & Enforcement Exposure

**Second-pass engineering diligence, prepared for the founder ahead of outside counsel's (Evan's) Monday review.**

---

## This is not legal advice

I am not a licensed attorney. Nothing in this document is legal advice, and nothing in it may be
relied on as a compliance verdict. This is a diligence pass performed by reading the live legal
documents against the shipped code and against publicly available statutes/regulations, intended
to make Evan's Monday review **sharper and faster** — not to substitute for it. Every finding below
states a requirement, the evidence for the gap, why it creates exposure, and who must confirm it.
**Every item in this document needs Evan's sign-off before any conclusion here is acted on.** Where
I am uncertain about a law's applicability or its current effective date, I say so explicitly rather
than asserting it — those items are flagged "verify with counsel" and should be treated as open
questions, not conclusions.

This document supplements, and does not replace, the existing counsel pack
(`00-INDEX.md` through `05-SELF-TRANSFER-TECHNICAL-SUMMARY.md`). Known-tracked items are noted as
such, not re-reported as new findings, per instruction. Where I found a genuinely new angle on a
tracked item, I say so explicitly and explain what is new about it.

---

## Scope and method

Reviewed today (2026-07-24), against the live artifacts as of today:

- `backend/public/privacy/index.html` — the live Privacy Policy, **effective July 24, 2026 (today)**.
- `backend/public/terms/index.html` — the live Terms of Service, **effective July 24, 2026 (today)**.
- `.planning/risk/COUNSEL-PACK/00-INDEX.md`, `01-PRIVACY-POLICY-DRAFT.md`, `02-COMPLIANCE-MATRIX.md`,
  `04-COUNSEL-QUESTIONS.md`, `05-SELF-TRANSFER-TECHNICAL-SUMMARY.md` — the existing pack.
- `AppStoreMetadata.md` — App Store listing and reviewer-notes draft.
- Code: `Tithe/Screens/Screen9A_KYCCollection.swift`, `Screen9B_LinkAccounts.swift`,
  `Tithe/Services/{AuthService,BankConnectionService,SavingsConsequenceService,ConsequenceService,
  ConsequenceTelemetry,CommunityService,CommunityFeedService,HealthKitService,CalendarService,
  GoogleCalendarService,DonationService,LinkedAccountStore,AuditService,PatternsEngine,
  LaunchConfigService}.swift`, `Tithe/OnboardingContainerView.swift`, `Tithe/OnboardingState.swift`,
  `Tithe/Screens/Screen6_Redirect.swift`, `Tithe/RedesignRootTabView.swift`,
  `Tithe/Views/{LegalConsentView,TermsOfServiceView,PrivacyPolicyView,LegalWebView}.swift`,
  `backend/functions/index.js` (full function inventory + targeted reads), `backend/firestore.rules`.
- External law verified today via web search (not from memory alone): Washington My Health My Data
  Act, Nevada SB 370, twelve-state Global Privacy Control / universal-opt-out requirement, CPRA
  automated-decision-making-technology (ADMT) regulations, GDPR Article 3/27, current effective
  dates for VA/CO/CT/UT/TX/OR/MT/DE/IA/NE/NH/NJ comprehensive privacy statutes. Citations and
  sources are given inline; where I could not verify a pinpoint statutory subsection with
  confidence, I say so and flag it for counsel rather than asserting a citation I have not checked.

**Important finding about the pack itself, stated up front:** `01-PRIVACY-POLICY-DRAFT.md` and
`00-INDEX.md` were assembled against the live policy **as it existed on 2026-05-13** (both documents
say so explicitly: `01` line 4, `00` line 9). The live policy and ToS have since been substantially
rewritten — the effective date on both is now today, 2026-07-24. This rewrite is not documented
anywhere in the counsel pack's correction log. Some of `01`'s recommendations were adopted (the
Google Calendar section is now published, essentially matching `01`'s draft). Its single
most-flagged recommendation — disclosing the SSN/Dwolla data flow with careful `[COUNSEL]` framing
— was **not** adopted; the live policy went the opposite direction and now denies collecting this
data at all, which does not match the shipped app. This is the basis for Finding C1 below and is
the most important orientation fact in this whole document: **`01-PRIVACY-POLICY-DRAFT.md` is stale
against today's live site and should not be handed to Evan as "the draft to approve" without
reconciling it against what actually publishes today.**

---

## Severity-ranked findings

| ID | Severity | Gap | Primary law |
|---|---|---|---|
| C1 | CRITICAL | Live payments/KYC code contradicts the currently published Privacy Policy and ToS | FTC Act §5; NY GBL §349; CCPA notice-at-collection; contract/misrepresentation |
| C2 | CRITICAL | Washington MHMDA / Nevada SB 370 — consumer health data — entirely unaddressed | RCW 19.373; NRS 603A |
| H1 | HIGH | GDPR/UK GDPR posture undecided and undocumented; no geo-restriction confirmed | GDPR Art. 3, 27 |
| H2 | HIGH | No Global Privacy Control / universal opt-out signal statement, amid active multistate enforcement sweep | Cal. Civ. Code §1798.135; Colo. Rev. Stat. §6-1-1313; Conn. Gen. Stat. §42-520 |
| H3 | HIGH | App Store age rating (4+) contradicts ToS 18+ eligibility requirement for a real-money app | App Store Review Guideline 5.1.1/2.3; adjacent to tracked Q24 |
| H4 | HIGH | The counsel pack's own staged privacy-policy draft (`01`) is stale against today's live text | Process/coordination risk — see C1 |
| H5 | HIGH | ToS's third-party vendor list and liability-disclaimer section dropped Dwolla-specific language although Dwolla remains the only live transfer rail | Contract completeness; Reg E (already tracked, Q11) |
| H6 | HIGH (tracked) | CCPA/CPRA: retention period/criteria not stated per category; SPI right-to-limit mechanism absent; no verification/response-timeline/appeals/authorized-agent language | Cal. Civ. Code §§1798.100, 1798.130, 1798.121 |
| M1 | MEDIUM | Patterns engine, predictive-friction risk scoring, and Algorithm Audit are undisclosed automated processing | CPRA ADMT regs (eff. Jan 1, 2026); Colo./Conn./Va. profiling provisions |
| M2 | MEDIUM | "Diagnostics" bullet does not disclose that crash reports are tied to a persistent user ID | CCPA accuracy of notice |
| M3 | MEDIUM (tracked) | GLBA Safeguards Rule question unchanged, but the descriptive security narrative counsel would have reviewed has since been shortened | GLBA (already tracked, Q12) |
| M4 | MEDIUM | No breach-notification commitment anywhere in the policy, notable given SSN sits in the data flow whenever the Dwolla path is reachable | State breach-notification statutes (all 50 states, separate from comprehensive privacy acts) |
| L1 | LOW | No evidence of bulk marketing-email infrastructure; policy silent on marketing email | CAN-SPAM, 15 U.S.C. §7701 et seq. |
| L2 | LOW | ToS contains no arbitration clause or class-action waiver | Noted per task instruction, not a policy gap |
| L3 | LOW | Legal entity name — now consistent in both live documents | Already tracked (Q19) — status update |
| L4 | LOW | Dormant Community friends/search code confirmed unreachable today | Forward-looking reminder only |

Full detail follows, grouped by severity. Each entry: the gap, the specific law, why it creates
exposure, and draft replacement language where a drafting fix is the right kind of fix (several of
these are not fixable by copy alone — see each entry).

---

### CRITICAL

#### C1. The live Privacy Policy and ToS describe a money-movement architecture the shipped code does not implement

**This is the most important finding in this document. It is a "policy says X, code does Y"
finding; full evidence is in the dedicated section below (Mismatch MM-1/MM-2). This entry states
the legal exposure; that section states the file:line proof.**

**The gap.** The live Privacy Policy (`backend/public/privacy/index.html` lines 214–221) and ToS
(`backend/public/terms/index.html` lines 184–190) affirmatively promise, as the design of the
savings consequence: the member links accounts via Plaid; **the member moves the money themselves,
using their own bank**; and **"Tithe does not initiate, transmit, hold, or control any transfer,
and takes no fee of any kind."** No Social Security number, date of birth, or identity verification
is described anywhere in either document — the Privacy Policy states affirmatively, without
qualification, **"Tithe does not perform identity verification and does not ask for these"**
(line 207).

The only code that exists today for the savings consequence does the opposite of all three of
those promises: it collects SSN-last-4, date of birth, and a legal address
(`Tithe/Screens/Screen9A_KYCCollection.swift`); it captures a debit authorization reading **"I
authorize Tithe to debit [source] $[amount]... and to transfer that amount"**
(`Tithe/Screens/Screen9B_LinkAccounts.swift` line 318); and it moves money by calling a live
`initiateDwollaTransfer` Cloud Function that Dwolla actually executes
(`Tithe/Services/SavingsConsequenceService.swift` line 98; `backend/functions/index.js` line 662).
This is not a legacy code path scheduled for deletion — it is the only implementation that exists.
The self-transfer/attestation model the public documents describe is, per
`05-SELF-TRANSFER-TECHNICAL-SUMMARY.md` itself, a target design that "activates weeks after
launch" — i.e., it is not yet built.

Reachability of the KYC/debit screens is controlled by a single Firestore flag
(`config/launch.savingsEnabled`) that **fails open on both the client and the server**: an absent
document, a malformed payload, or a network error all default to "enabled," by the code's own
documented design (`Tithe/Services/LaunchConfigService.swift` lines 32–36; `backend/functions/
index.js` lines 48–58, code comment: *"Fail open: the switch exists to hold savings dark by
CHOICE, not to take the rail down on a Firestore read blip"*). Whether a real user can reach the
SSN-collection screen right now depends on the current value of a Firestore document I cannot read
from source code, and that document has no engineered guarantee of staying `false` until the
self-transfer code is actually built.

**Why this creates exposure.** If `savingsEnabled` is ever `true` — by deliberate launch decision,
by misconfiguration, or by the fail-open default before `config/launch` is ever written — a real
member will be asked to supply their SSN and accept a debit authorization, in direct contradiction
of a public legal document dated today that says Tithe does not do either. This is the fact pattern
underlying a large body of FTC privacy-promise enforcement actions (unfair-or-deceptive practices
under Section 5, 15 U.S.C. §45(a): a company's data practices do not match its stated privacy
promises). Because Take Your Tithe LLC is a New York entity and the ToS selects New York law, New
York General Business Law §349 (deceptive acts or practices) is also a plausible vector, and any
individual member who read the ToS/policy before linking a bank account has a colorable
misrepresentation/breach-of-contract theory independent of any regulator's involvement. This is not
a hypothetical: it is the specific, direct, currently-live-and-reachable(-if-flagged)
consequence of two engineering artifacts (the code, and the flag default) not being told about the
legal-document rewrite, or vice versa.

**Direct answer to the task's question about the forward-looking savings section:** the section is
**not adequate as currently written to go live**, and it is not simply "incomplete" — it describes
a mechanism that is the opposite of what the only existing code does. It must be rewritten (or the
code must be rewritten) **before `savingsEnabled` is ever allowed to become `true`**, not before
some later, looser deadline. Given the fail-open default, the practical fix has two independent
parts, both necessary:
1. A product decision on which architecture actually ships first (Dwolla-debit, matching the code
   that exists today, or self-transfer, matching the text that publishes today), with the losing
   side's code or text brought into alignment before launch of that path — not after.
2. An engineering fix to the fail-open default so that the absence of an explicit `config/launch`
   document (or a read failure) **cannot** silently enable a path whose legal text does not match
   its code. A flag that is safe to fail open only holds if someone is actively maintaining the
   correspondence between the flag and the currently-true legal text; right now nothing enforces
   that correspondence.

**Draft replacement language:** none — this is not a copy problem. The fix is a product/engineering
sequencing decision, not a sentence. Once the founder and Evan pick which architecture ships, the
matching half of the counsel pack (`01-PRIVACY-POLICY-DRAFT.md`'s Dwolla/SSN section if Dwolla
ships, or a from-scratch attestation-model section if self-transfer ships — nothing currently
describes that model's data handling in reviewable, `[COUNSEL]`-tagged form) needs to be written
and published in lockstep with the code, not on a separate timeline.

**Owner:** counsel (confirm the exposure framing and the "must be resolved before flag flip, not
before some later date" recommendation) + founder (make the architecture decision) + engineering
(fix the fail-open default; align whichever text is not chosen).

---

#### C2. Washington My Health My Data Act (RCW 19.373) and Nevada SB 370 (NRS 603A) — consumer health data — not assessed anywhere in this pack

The task asked me to assess this rigorously as the top litigation vector. Here is the structured
analysis. **I am not concluding MHMDA applies or does not apply — that is a determination only
counsel should make. I am identifying that the question has never been asked, and laying out why
the answer is genuinely uncertain rather than obviously "no."**

**What Tithe does today.** For the fitness/"Wellbeing" consequence, the app reads step count,
active minutes, and active energy from Apple HealthKit
(`Tithe/Services/HealthKitService.swift`) to evaluate whether a goal was met
(`Tithe/Services/FitnessConsequenceService.swift` lines 387–391 read `stepsToday`,
`activeCaloriesToday`, `exerciseMinutesToday` from the service). I found no evidence in the files
reviewed of any HealthKit-derived value being written to Firestore, logged, or otherwise
transmitted off-device — the read/evaluate logic in `HealthKitService.swift` and
`FitnessConsequenceService.swift` stays local, and the privacy policy's claim (line 175: *"Health
data is read on your device and is never transmitted to our servers, never stored by us, and never
shared with anyone"*) is consistent with what I read. I did **not** perform an exhaustive,
codebase-wide search for every possible leak point (telemetry payloads, error-reporting SDKs,
crash-report breadcrumbs); that would be a reasonable final check before Evan's review, and I flag
its absence here rather than asserting a guarantee I have not fully verified.

**Question 1 — does reading HealthKit data on-device, without transmission, constitute "collection"
under MHMDA?** MHMDA defines "collect" broadly: to "buy, rent, access, retain, receive, acquire,
infer, derive, or otherwise process consumer health data in any manner" (RCW 19.373.010 — confirm
exact subsection numbering with counsel; the statute's collection concept is understood by
practitioners to be deliberately technology-agnostic). Reading a HealthKit value via API to compute
whether a goal is met is plausibly "accessing" and "processing" consumer health data even though it
never leaves the device. On-device-only architecture is a genuine, meaningful privacy-by-design
choice and a strong mitigating fact for damages and for reasonableness arguments, but it is not
self-evidently a full defense to the statute's "collection" trigger, because MHMDA was written to
reach exactly this kind of health-adjacent processing regardless of where it physically occurs.
This is a real, contested legal question, not a formality — **flag as verify with counsel,
explicitly.**

**Question 2 — does step count / active minutes / active energy meet the definition of "consumer
health data"?** RCW 19.373.010's definition centers on data that "identifies the consumer's past,
present, or future physical or mental health status," with a non-exhaustive illustrative list
(health conditions, diagnoses, treatment, biometric data, bodily functions, vital signs, and more).
Basic activity metrics (steps, active minutes) are a closer call than an explicitly enumerated
category like a diagnosis, but multiple law-firm client alerts published since MHMDA took effect
have specifically warned fitness- and wellness-adjacent apps that the definition's breadth is
intentional and that plaintiffs' counsel has targeted exactly this ambiguity. **This is genuinely
unsettled and should not be assumed away — flag as verify with counsel.**

**Question 3 — does Tithe's own framing create exposure independent of the HealthKit read itself?**
The app markets and structures an entire consequence path around a "fitness goal," which is itself
a statement about the user's health/activity status, regardless of the underlying HealthKit
mechanics. Even setting aside the on-device question, the product's own description of what it does
("a movement goal you must meet," per the ToS) is evidence a plaintiff could point to that Tithe
"determines the purposes and means" of processing data related to physical health status — one of
MHMDA's threshold "regulated entity" tests. Flag for counsel's independent read.

**If MHMDA applies (or if a precautionary posture is adopted regardless of the Question 1/2
answer), the current policy is missing all of the following, none of which exist today in any
form:**
- A **separate, distinctly-titled "Consumer Health Data Privacy Policy"** — MHMDA requires this to
  be a standalone document/link, not folded into the general privacy policy (RCW 19.373.020).
  Simply adding a paragraph to the existing page would likely not satisfy this structural
  requirement — confirm with counsel.
- Disclosure of the categories of consumer health data collected, the purpose of collection, and
  any third parties/affiliates with whom it is shared.
- **Opt-in, affirmative, freely-given consent** captured separately from a general ToS acceptance,
  before any collection or sharing beyond what is strictly necessary to provide a requested product
  or service — not inferable from continued use, and not obtainable via a dark pattern.
- A **right to withdraw consent** at any time, with data use ceasing on withdrawal.
- A **right to deletion** that cascades to processors/affiliates within a reasonable, specified
  time.
- A statement of whether Tithe geofences around health-care facilities (it does not, on the
  evidence reviewed — this is a point of adequacy, not a gap, once stated).

**Why this is CRITICAL and not just HIGH.** Unlike most items in this document, Washington's
statute carries a **private right of action** — any violation is a per se violation of the
Washington Consumer Protection Act (RCW 19.86), enforceable by individual plaintiffs, not only the
Attorney General. This is not theoretical: the statute's private right of action produced its first
class actions in 2025 (against Amazon, filed February 2025, and against a Washington cannabis
retailer, filed November 2025), more than a year after the March 31, 2024 effective date — meaning
plaintiffs' firms are actively litigating this exact statute right now, in the exact window Tithe
is preparing to launch a real-money, health-adjacent app. Plaintiffs must show damages (MHMDA does
not provide statutory damages), which narrows but does not eliminate exposure.

**Nevada SB 370 (NRS 603A)**, by contrast, imposes substantively similar duties (affirmative
consent before collection/sharing of consumer health data) but has **no private right of action** —
it is enforced exclusively by the Nevada Attorney General under Nevada's deceptive-trade-practices
framework, with civil penalties up to $5,000 per violation. This is real regulatory exposure but a
materially lower acute-litigation risk than Washington's regime. Flag both, but weight Washington
higher.

**Draft replacement language:** I am not drafting MHMDA-specific consent/notice language here. Given
the structural requirement for a separate document and the unresolved applicability question, any
draft would risk creating a false sense of completeness before counsel decides whether MHMDA even
applies. The immediate, safe, zero-cost action is to **add this question to Monday's agenda by
name** — nothing in the existing pack (`00`–`05`) mentions Washington, Nevada, or any
consumer-health-data statute anywhere, so without this document it would not have surfaced before
counsel's review.

**Owner:** counsel — this is the single most important open legal question this review surfaced.

---

### HIGH

#### H1. GDPR / UK GDPR — no documented decision, no geo-restriction confirmed, no minimal-compliance posture built

**The gap.** The Privacy Policy states only *"Tithe is operated from the United States, and
information is processed and stored in the United States"* (line 263). Nothing states the app is
unavailable to, or not directed at, EU/UK/Swiss residents. The App Store distributes to roughly 175
territories by default unless a developer explicitly restricts availability, and nothing in
`AppStoreMetadata.md` documents a territory restriction being configured.

**The law.** GDPR Article 3 applies extraterritorially on two independent bases: establishment
(Art. 3(1) — not applicable; Tithe has no EU/UK establishment) and targeting/monitoring (Art. 3(2)
— applies where a controller offers goods or services to, or monitors the behavior of, individuals
in the EU). The Article 3(2) test looks at the totality of circumstances — currency, language,
delivery, marketing directed at EU markets — not merely "was the app technically downloadable by
someone physically in the EU." A US-only entity, USD-only pricing, English-only, US-focused
marketing, with no deliberate EU outreach, is a reasonably strong (though not automatically
dispositive) position that Article 3(2) does not apply. If Article 3(2) genuinely does not apply,
the Article 27 EU-representative requirement does not apply either, since it is triggered by the
same test.

**Why this still creates exposure as currently postured.** The position above is a defensible
argument, not a documented decision. Nobody in this codebase or pack has recorded that this analysis
was performed, and nothing confirms the App Store territory list is actually restricted (an
un-configured "worldwide" default, combined with any EU-resident downloads, weakens the "we do not
target the EU" argument the longer it goes unaddressed and undocumented). A supervisory authority
or claimant does not need certainty to open an inquiry — an app that plainly collects account data,
runs behavioral analytics-adjacent telemetry (see M1, M2), and is available for download EU-wide
with zero EU-facing disclosure is a plausible complaint target even if the ultimate merits favor
Tithe.

**Recommendation (the task asked for a clear one): geo-restrict, do not attempt minimal GDPR
compliance at this stage.** Formally restrict App Store availability to the United States (and any
other non-GDPR/UK-GDPR territories the business actually wants) in App Store Connect's territory
settings, and add one sentence to the Privacy Policy stating the app is not offered to, and is not
directed at, residents of the EU, UK, or Switzerland. This is materially cheaper and faster than
building controller documentation, a legal-basis map, DSR tooling, an EU Article 27 representative
and (separately) a UK GDPR representative, and cross-border transfer mechanics — none of which
should be undertaken casually alongside an August 1 App Review submission. If the founder wants to
serve EU/UK users deliberately at some point, that is a real, scoped project for later, not a
same-launch add-on.

**Draft replacement language** (pending counsel confirmation and pending confirmation that App
Store Connect territories are actually restricted to match):
> Tithe is offered only to residents of the United States and is not directed to, marketed to, or
> knowingly made available to residents of the European Union, the United Kingdom, or Switzerland.

**Owner:** counsel (confirm the Article 3(2) analysis and the adequacy of geo-restriction as the
chosen posture) + founder/engineering (confirm and lock the App Store Connect territory
configuration — this is outside the codebase and I could not verify it from source).

---

#### H2. No Global Privacy Control / universal opt-out signal statement, amid an active multistate enforcement sweep

**The gap.** The Privacy Policy states *"We do not sell or share personal information as those
terms are defined under California law"* (line 254) but says nothing about Global Privacy Control
(GPC) or any other universal opt-out signal, and nothing indicates the takeyourtithe.com pages
recognize or respond to one.

**The law, verified today.** As of January 1, 2026, twelve states require recognition of a
universal opt-out mechanism / opt-out preference signal: California, Colorado, Connecticut,
Delaware, Maryland, Minnesota, Montana, Nebraska, New Hampshire, New Jersey, Oregon, and Texas.
California, Colorado, and Connecticut have each confirmed GPC specifically qualifies, and — this is
the part that raises the priority here — **those three states have announced a joint investigative
enforcement sweep specifically targeting businesses that fail to honor GPC signals.** This is not a
future risk; it is a currently active, named enforcement priority as of this year.

**Why this is HIGH rather than CRITICAL.** Because the policy already represents "we do not sell or
share," the practical opt-out obligation for sale/sharing may be narrow — CPRA's implementing
regulations (Cal. Code Regs. tit. 11) permit a business that genuinely does not sell or share
personal information, and does not use sensitive personal information beyond the statute's
permitted purposes, to make a substitute statement instead of building opt-out-link infrastructure
(confirm current article/section numbering with counsel — this shifted with the regulations that
took effect January 1, 2026). Tithe's policy already makes half of that substitute statement (the
sale/share half) but not the sensitive-personal-information half (see H6). Given the active,
named, cross-state sweep specifically targeting exactly this gap, and given the low cost of closing
it, I rank this HIGH rather than MEDIUM.

**Draft replacement language:**
> We do not sell or share your personal information, and we do not use or disclose sensitive
> personal information for any purpose beyond what California law permits without a right to limit.
> Because we do not engage in either practice, there is no sale, sharing, or sensitive-information
> use for you to opt out of or limit — this statement is the mechanism California law allows us to
> provide instead of building an opt-out link. We recognize this representation is subject to
> Global Privacy Control and other recognized opt-out preference signals to the extent applicable
> law requires.

**Owner:** counsel (confirm the substitute-statement approach is available given Tithe's actual data
practices, and confirm the exact regulatory citation) + engineering (confirm whether
takeyourtithe.com's hosting layer needs to technically detect and log GPC signals, or whether the
substitute-statement approach removes that technical requirement).

---

#### H3. App Store age rating (4+) contradicts the ToS's 18-and-over eligibility requirement

**The gap.** `AppStoreMetadata.md` line 22 states the intended Age Rating is **"4+ (no objectionable
content)."** The ToS states, without qualification, **"You must be at least 18 years old to use
Tithe. By creating an account you confirm that you are"** (`backend/public/terms/index.html` line
158). These are two different public-facing representations about who the product is for, and they
directly contradict each other. Apple's own age-rating questionnaire and the resulting rating are
meant to tell parents and the App Store algorithm who a product is appropriate for; a 4+ rating on
an app that moves real money via ACH debit (when the savings path is live) and requires a legal
18+ attestation is a facial inconsistency that a journalist, regulator, or plaintiff's counsel needs
no special access to find — it is visible on the public App Store listing next to the ToS link.

**This is adjacent to, but distinct from, the already-tracked Q24** (`04-COUNSEL-QUESTIONS.md`),
which asks whether an in-app self-attestation checkbox is needed given there is currently no age
gate for charity/wellbeing-only members. Q24 is about the absence of an *attestation mechanism*.
This finding is about the *public metadata field itself* being inconsistent with the ToS — a
narrower, more concrete, and independently fixable problem that does not require resolving Q24
first.

**Why this creates exposure.** A financial product that Apple's own metadata tells parents is safe
for a 4-year-old, while the product's own contract requires the user to be an adult moving real
money, invites exactly the kind of "who is actually using this and did anyone check" scrutiny that
regulators apply to fintech-adjacent products. It also creates a practical age-verification gap: a
minor could plausibly download a 4+-rated app and reach the paywall and (if the savings path is
ever live) the KYC screen with no age check beyond a contractual assertion nobody enforces.

**Recommendation:** raise the App Store age rating to at minimum 17+ (Apple's rating tiers do not
have an exact "18+" option; 17+ is the closest available and is the tier Apple expects for apps
involving "unrestricted web access," financial services, or similar mature content/functionality),
consistent with the ToS's stated floor, and resolve this before the August 1 submission — it is a
metadata field, not a code change, and can be fixed independently of Q24's attestation-mechanism
question.

**Owner:** founder/App Store submission owner (change the metadata field) + counsel (confirm whether
17+ metadata plus a contractual 18+ representation is sufficient, or whether an in-app attestation
is also required — this folds into Q24).

---

#### H4. `01-PRIVACY-POLICY-DRAFT.md` is stale against today's live policy — a coordination risk, not a content risk

**The gap.** As described in the scope note above: `01-PRIVACY-POLICY-DRAFT.md` was assembled
against the privacy policy as it existed on 2026-05-13. The live policy has since been rewritten
(effective date now 2026-07-24) in ways that partially track `01`'s recommendations (Google Calendar
section, a brief CCPA nod) and partially move in the opposite direction from `01`'s central
recommendation (the SSN/Dwolla disclosure `01` carefully drafted was not published; instead the
live policy now denies collecting that data). Nothing in the counsel pack's own correction log
(`00-INDEX.md`) documents this rewrite or reconciles `01` against it.

**Why this matters as its own finding, separate from C1.** If Evan opens `01-PRIVACY-POLICY-DRAFT.md`
Monday expecting it to be "the draft awaiting my sign-off," he will be reviewing language that no
longer matches either the live public site or the live app. His time is best spent if he is told,
before he opens the file, that `01` needs to be re-diffed against today's live text first — the
`[COUNSEL]`-tagged questions inside `01` (retention-per-category, SPI right-to-limit, Dwolla/Plaid
CCPA classification, verification process) are still the right questions and still need his answers
(see H6), but the surrounding paragraphs they're embedded in are no longer what is published, so
approving `01` as-is would not fix the live site.

**Recommendation:** before Monday, someone (engineering or the founder) should produce a fresh diff
of `01-PRIVACY-POLICY-DRAFT.md` against today's live `backend/public/privacy/index.html`, so Evan
reviews one current document, not a five-week-old draft plus a live page that have quietly
diverged. This is a same-day mechanical task, not a legal judgment call.

**Owner:** founder/engineering (produce the diff before Monday) — no legal judgment required for
this specific action, though the underlying content questions inside `01` remain counsel's.

---

#### H5. The ToS's third-party vendor list and liability-disclaimer section no longer name Dwolla, although Dwolla remains the only live transfer rail

**The gap — see Mismatch MM-3 and MM-4 below for full evidence.** The live ToS's "Third-party
services" section (line 199) lists Apple, Google Firebase, Every.org, Plaid, and Google Calendar —
not Dwolla. The "Limitation of liability" section (lines 210–211) no longer contains any ACH-
transfer-specific disclaimer language. Both omissions appear to be side effects of the same rewrite
described in C1/H4, which assumed the self-transfer model. Meanwhilee, the only functioning transfer
code is Dwolla's, and it remains capable of executing a real ACH debit the moment `savingsEnabled`
allows it.

**Why this creates exposure.** A vendor-disclosure list that omits a vendor currently positioned to
receive a member's SSN, date of birth, address, and bank account details (whenever the flag
permits) is an incomplete disclosure regardless of intent. Separately, and more concretely: the
prior version of the ToS apparently disclaimed liability for "failed or delayed ACH transfers due to
bank or payment processor issues" (per `02-COMPLIANCE-MATRIX.md`'s citation of the version that
existed when that document was written); that specific disclaimer is absent from today's live text.
If a Dwolla-executed transfer fails, is delayed, or is disputed while `savingsEnabled` is on,
Tithe's own contract no longer specifically addresses that risk — meaning **Tithe is currently
carrying more contractual liability exposure for the ACH mechanism it is actually running than the
document counsel previously reviewed contained**, at the same time as the underlying Reg E
applicability question (already tracked, Q11) remains unresolved.

**Draft replacement language:** none drafted here — this section should not be patched in isolation;
it should be rewritten as part of resolving C1 (whichever architecture is chosen determines whether
Dwolla belongs back in this list, or whether the list is correct as-is and the code needs to
change instead).

**Owner:** counsel (confirm the vendor-disclosure and liability-disclaimer adequacy once C1 is
resolved) — do not fix this section independently of C1.

---

#### H6. CCPA/CPRA: retention period/criteria not stated per category; sensitive-personal-information right-to-limit mechanism absent; no verification/response-timeline/appeals/authorized-agent language — ALREADY TRACKED, flagged here for completeness and one added observation

**Status: already tracked.** `01-PRIVACY-POLICY-DRAFT.md`'s "Data retention" section (which it
calls, in its own words, "the section that needs the most counsel attention of any section in the
draft") and its "California and CCPA/CPRA rights" section already identify essentially this entire
cluster of gaps, with better-researched draft language than I would produce fresh:
- Retention stated only as a single undifferentiated paragraph, not per category — `01` flags this
  and additionally identifies the deeper conflict (retention-period promises vs. `deleteAccount`'s
  unconditional purge) that a retention-per-category rewrite must resolve simultaneously.
- The sensitive-personal-information right-to-limit bullet is an explicit `[PLACEHOLDER]` in `01`,
  pending the SSN-classification question (`04-COUNSEL-QUESTIONS.md` Q7).
- Verification process, response timeline (45 days, extendable — Cal. Civ. Code §1798.130(a)(2)),
  and authorized-agent submission are addressed in `01`'s drafted "How to exercise" paragraph.
- Appeals: I did not find this specifically addressed in `01` — this is a genuinely additive point.
  Several of the newer state comprehensive privacy laws (Colorado's is the clearest example, C.R.S.
  §6-1-1306(1)(a)(IV) — confirm exact subsection with counsel) require a controller to provide a
  process for a consumer to **appeal a refusal to act on a rights request**, and, if the appeal is
  denied, to provide contact information for the state Attorney General. Nothing in `01` or the live
  policy addresses an appeals mechanic. This should be added to whichever document becomes the
  operative draft.

**What is genuinely new here, beyond "already tracked":** the reconciliation problem described in
H4 (this whole section lives in a stale draft) and the appeals-mechanism gap specifically. Everything
else in this entry is a pointer, not a rediscovery — Evan should read `01`'s Data Retention and
California/CCPA sections directly rather than this summary.

**Owner:** counsel (answer `01`'s existing `[COUNSEL]` flags; confirm whether an appeals mechanism
is required given Tithe's expected user base) + engineering (once counsel answers the
retention-vs.-deletion conflict, implement whichever side of it code needs to match).

---

### MEDIUM

#### M1. Undisclosed automated processing — Patterns engine, predictive-friction risk scoring, Algorithm Audit

**The gap.** `Tithe/Services/PatternsEngine.swift` computes, entirely on-device from the member's
own session history: time-of-day and day-of-week behavioral patterns (lines 51–120), and a
Laplace-smoothed probability of early exit for a given weekday/time-of-day context — a "break risk"
score with `.low`/`.moderate`/`.elevated` bands (lines 122–203) that can surface one line of copy
pre-session at the `.elevated` tier. `Tithe/Services/AuditService.swift` runs the "Algorithm Audit,"
a self-assessment the privacy policy already discloses is "stored to generate your results and
commitments" (privacy policy line 169) but does not describe as feeding any scoring/analysis engine.
None of this — the existence of a behavioral risk-scoring model, what it does, or that it exists —
is mentioned anywhere in the privacy policy.

**The law.** California's CPPA finalized regulations on automated decision-making technology (ADMT)
effective January 1, 2026 (verified today), requiring — for businesses using ADMT to make
"significant decisions" — a pre-use notice, an opt-out mechanism, and a risk assessment, with a
compliance deadline of January 1, 2027. Colorado, Connecticut, and Virginia's comprehensive privacy
laws separately regulate "profiling" in furtherance of decisions producing legal or similarly
significant effects (credit, employment, housing, healthcare, insurance, or similar), with an
associated opt-out right.

**Why this is MEDIUM, not HIGH.** On the facts as coded, Tithe's engines score and reflect the
member's own behavior back to that same member, entirely on-device, with no third-party
eligibility, pricing, or access decision riding on the output — this is meaningfully different from
the "significant decision" fact patterns these laws target (loan denial, differential pricing,
adverse employment action). I am not concluding the threshold is met or unmet — that determination
is counsel's — but the facts as I found them support a real, defensible argument that it is not
"significant decision" profiling. Given that argument's strength, plus the approaching but not-yet-
binding CPRA ADMT compliance deadline (January 1, 2027), I rank this MEDIUM: worth a short, cheap
disclosure now rather than a compliance program.

**Draft replacement language** (a disclosure sentence, not an opt-out mechanism):
> We use information about your own past sessions — timing, completion, and consequence choices —
> to show patterns back to you inside the app, and to determine whether to surface one supportive
> message before a session based on your own history. This processing happens using only your own
> data, stays inside the app, and is never used to make any decision about your eligibility for a
> product, service, or price.

**Owner:** counsel (confirm the "not a significant decision" read, and confirm whether disclosure
alone is sufficient or whether an opt-out is also warranted given the approaching CPRA ADMT
deadline).

---

#### M2. "Diagnostics" bullet does not disclose that crash reports carry a persistent user identifier

**The gap — see Mismatch MM-5 below.** `Tithe/Services/AuthService.swift` line 50 tags every crash
report with the Firebase Auth UID: `Crashlytics.crashlytics().setUserID(user?.uid ?? "")`. The
privacy policy's "Diagnostics" bullet says only *"Crash reports and basic error diagnostics, used to
find and fix defects"* (line 202) — accurate as far as it goes, but it does not disclose that these
reports are linked to the same account identifier used everywhere else in the app, i.e., they are
not anonymous. The "Who your data reaches" section lists "Google Firebase (Google Cloud)" generally
as the backend/database recipient (line 236) without separately naming Firebase Crashlytics as a
distinct sub-product receiving UID-linked diagnostic data.

**Why this matters.** This is a precision gap, not a false statement — nothing in the policy claims
crash data is anonymous. But CCPA's accuracy standard for a notice at collection is about completeness
as much as truthfulness, and a policy that under-describes a real data flow is worse than one that
over-describes it, per the review brief for this task. This is a one-sentence fix.

**Draft replacement language:**
> Crash reports and basic error diagnostics, used to find and fix defects. Crash reports are
> associated with your account identifier so we can investigate issues specific to your account,
> but never include your session content, financial information, or health data.

**Owner:** engineering (ship the sentence) + counsel (confirm sufficiency).

---

#### M3. GLBA Safeguards Rule question unchanged, but the descriptive security narrative has been shortened — ALREADY TRACKED, status note

**Status: already tracked** (`02-COMPLIANCE-MATRIX.md` §9, `04-COUNSEL-QUESTIONS.md` Q12). The
underlying legal question — whether Tithe is a "financial institution" under GLBA and, if so,
whether a formal written information-security program is required beyond narrative description — is
unchanged and still fully open.

**What is new:** the narrative counsel would have reviewed for that question has shrunk. The ToS
previously had a "Security" section and the privacy policy previously had an "Organizational
security practices" section (per `02-COMPLIANCE-MATRIX.md`'s citation, describing access control,
zero-trust architecture, periodic reviews, EOL software monitoring, and vulnerability scanning).
Today's live ToS has **no Security section heading at all**, and the privacy policy's Security
section is now two sentences: TLS/encryption in transit and at rest, and server-side-only access
credentials (privacy policy lines 243–244). If GLBA or an equivalent state financial-privacy
safeguards obligation applies, today's live text is a weaker starting disclosure than what the pack
previously analyzed — worth flagging so counsel's answer accounts for the current text, not the
version already summarized in `02`.

**Owner:** counsel — same open question as before, now against a shorter live document.

---

#### M4. No breach-notification commitment anywhere in the policy

**The gap.** The Privacy Policy contains no statement of what happens, or what will be communicated
to members, in the event of a data breach. This is notable because SSN sits in the data flow
whenever the Dwolla/KYC path is reachable (see C1) — SSN plus name is the classic triggering
combination under essentially every state's separate breach-notification statute (these exist
independently of, and are not replaced by, the comprehensive privacy acts discussed elsewhere in
this document).

**Why this is MEDIUM and not higher.** Breach-notification statutes generally impose direct
statutory duties on a company at the time of an actual breach (notify affected individuals and, in
some states, the AG or credit bureaus, within a specified window) — they do not typically require a
pre-breach privacy-policy disclosure as an independent notice obligation. So the absence here is a
completeness/best-practice gap, not itself a standalone violation. It is still worth closing, given
this app's data includes SSN under one architecture path.

**Draft replacement language:**
> If we experience a security incident that affects your personal information, we will notify you
> and any relevant regulators as required by applicable law.

**Owner:** counsel (confirm whether more specific commitments — timeline, method of notice — should
be added, and whether this interacts with the underlying breach-notification statutes' own
requirements) + founder (confirm an actual incident-response plan exists to back the sentence, since
a breach-notification promise with no operational plan behind it is its own kind of exposure).

---

### LOW

#### L1. CAN-SPAM — no bulk marketing-email infrastructure found; informational only

No evidence of Mailchimp, Klaviyo, SendGrid, or any comparable marketing-email tool was found
anywhere in the app or backend code (matches were limited to planning/strategy documents discussing
future marketing, not shipped integrations). CAN-SPAM (15 U.S.C. §7701 et seq.) exposure is
accordingly low today. The privacy policy does not address marketing email practices at all; this
is fine while no such practice exists, but should be revisited the moment any bulk marketing-email
tool is added — do not let that ship without a policy update.

**Owner:** engineering/marketing (flag before adding any email-marketing tool) — no action needed
today.

---

#### L2. No arbitration clause or class-action waiver in the ToS

Noted per the task's instruction, not presented as a "gap" requiring a fix. The live ToS's dispute
section (`backend/public/terms/index.html` lines 222–223) sends disputes to New York state or
federal courts, with no arbitration requirement and no class-action waiver of any kind. This is a
business decision with real consequences: without an arbitration/class-waiver clause, Tithe has no
contractual shield against being sued as part of a class action (relevant directly to C1 and C2
above, both of which are exactly the kind of claim a class-action waiver is designed to blunt). This
is not something to fix silently — it is a deliberate choice only the founder and counsel should
make together, with eyes open to what it costs to have skipped it.

**Owner:** counsel + founder (a business decision, not an engineering one).

---

#### L3. Legal entity name — already tracked (Q19), status update: now consistent

**Status: already tracked** (`04-COUNSEL-QUESTIONS.md` Q19; `01-PRIVACY-POLICY-DRAFT.md` lines
64–70 flag the same historical inconsistency). **New status confirmation:** both live documents, as
of today, consistently read **"Take Your Tithe LLC, a New York limited liability company"** — privacy
policy line 154, ToS line 151. The inconsistency Q19 was written against (some documents said "Tithe
LLC," others "Take Your Tithe LLC") appears resolved in the two documents under review here. This is
not confirmed against the actual formation documents, which only counsel/the founder can do — flag
for a final confirmation, not a fix.

**Owner:** founder (confirm against formation documents) — likely a five-minute item, not a legal
judgment call.

---

#### L4. Dormant Community "friends" infrastructure — confirmed not reachable today; forward-looking reminder only

`Tithe/Services/CommunityService.swift` contains a fully built friends/connections/invite-token/
username-search/live-presence system, including `searchUsers(query:currentUID:)` (lines 428–452),
which — if reachable — would let one authenticated member query other members' display names and
live in-session status. I confirmed this is **not** a live risk today, through two independent,
mutually reinforcing facts:

1. **The current live tab root does not mount the screen that uses it.** `Tithe/RedesignRootTabView.swift`
   (lines 95–104) documents directly: the live app's Community tab hosts `CommunityFeedView` (the
   read-only editorial feed), not `CommunityView` (the friends/search screen) — "the existing
   CommunityView... remains untouched and code-complete; swapping it in is still the V2 cutover."
2. **Even if it were reached, the Firestore security rules independently block the cross-user
   read.** `backend/firestore.rules` lines 5–23 restrict `/users/{uid}` reads to the owner only,
   with a code comment explicitly documenting this exact concern and confirming it as a "pre-launch
   fix, July 2026": *"The only client surfaces that performed cross-user reads (CommunityView's
   per-friend isInSession listeners and CommunityService.searchUsers) are unreachable in V1."*

This is genuinely solid defense-in-depth, and it is consistent with, and directly supports, the
privacy policy's Community section ("no profiles... no member's activity is visible to any other
member," line 192) and `AppStoreMetadata.md`'s claim (line 276) that friends/invites are not part of
this release. **The only action item is forward-looking:** when the "V2 cutover" the code comment
describes eventually happens, the Privacy Policy's Community section must be rewritten *before* that
cutover ships, not after — this is the same category of risk as C1 (legal text and code
diverging), just lower urgency today because, unlike the savings flag, mounting the real
`CommunityView` requires an actual app-binary change and a Firestore-rules change together, not a
single silent config flip.

**Owner:** engineering (remember to update the policy before any future Community V2 cutover) — no
action needed today.

---

## Policy says X, code does Y — the mismatches, with file:line evidence

These are the most dangerous findings because they make the published policy affirmatively false,
not merely incomplete. Several are detailed above; this section is the consolidated, evidence-first
list.

**MM-1 (= C1). Architecture.** Policy/ToS: member-executed self-transfer, Tithe "does not initiate,
transmit, hold, or control any transfer" (privacy policy line 219; ToS line 188). Code: Tithe-
initiated Dwolla ACH debit is the only implementation that exists (`SavingsConsequenceService.swift`
line 98 → `backend/functions/index.js` line 662 `initiateDwollaTransfer`).

**MM-2 (= C1). SSN/DOB collection.** Policy: *"Tithe does not perform identity verification and does
not ask for these [SSN, DOB]"* — unconditional, no "currently" qualifier (`backend/public/privacy/
index.html` line 207). Code: `Tithe/Screens/Screen9A_KYCCollection.swift` is a live, shipped screen
with an SSN-last-4 `SecureField` (line 134–141) and a date-of-birth `DatePicker` (line 123–133),
wired into the onboarding state machine at `Tithe/OnboardingContainerView.swift` lines 42–44 and
routed to whenever a member selects the "Future" consequence, per `Tithe/OnboardingState.swift`
lines 78–79, 463–471. Reachability is gated only by `Tithe/Screens/Screen6_Redirect.swift` line 32's
card filter on `LaunchConfigService.shared.savingsEnabled`, which fails open by design (see C1).

**MM-3 (= H5). Vendor disclosure.** ToS's "Third-party services" list names Apple, Google Firebase,
Every.org, Plaid, and Google Calendar (`backend/public/terms/index.html` line 199) — no Dwolla.
Code: Dwolla remains fully wired server-side (`backend/functions/index.js`: `dwollaClient`
configuration lines 105–109, `createDwollaCustomer` line 436, `createDwollaFundingSource` line 543,
`initiateDwollaTransfer` line 662, `getDwollaTransferStatus` line 1107, `dwollaWebhook` line 2481)
and client-side (`Screen9A_KYCCollection.swift`'s Dwolla ToS/Privacy consent capture, lines 155–176).

**MM-4 (= H5). Liability disclaimer.** Today's live ToS "Limitation of liability" section (lines
210–211) contains no ACH-transfer-specific disclaimer language. The Dwolla ACH rail remains the only
live transfer mechanism (see MM-1), and the Reg E applicability question for that exact mechanism is
still entirely unresolved (already tracked, Q11).

**MM-5 (= M2). Diagnostics precision.** Policy's "Diagnostics" bullet (line 202) does not disclose
that crash reports carry a persistent user identifier. Code: `Tithe/Services/AuthService.swift` line
50, `Crashlytics.crashlytics().setUserID(user?.uid ?? "")`, tags every crash report with the
Firebase Auth UID on every auth-state change.

**MM-6 (minor, informational — not a hard mismatch).** The privacy policy's Community section
emphasizes only the single anonymous aggregate figure (line 192). `Tithe/Services/
ConsequenceTelemetry.swift` (whole file, esp. lines 97–109) and `CommunityFeedTelemetry` (inside
`Tithe/Services/CommunityFeedService.swift`, lines 246–278) mirror per-user engagement counters
(consequence method armed/fired/rearmed; feed-view counts) to each member's own Firestore document.
This is arguably within the scope of the already-disclosed "session and app activity" bucket (the
underlying facts — which method was chosen, whether a session ended early — are already disclosed;
these counters re-aggregate exactly that data, nothing new is collected). Flagged for completeness,
not as a hard contradiction, consistent with the instruction that under-description is worse than
over-description: if this is added to the policy, a single sentence in "How we use what we collect"
covering first-party product-usage counters would close it.

---

## Status updates — items the counsel pack lists as open that today's live text has since resolved (or partially resolved)

Distinct from "already adequate" below: these are specific items `02-COMPLIANCE-MATRIX.md` or
`04-COUNSEL-QUESTIONS.md` currently list as **OPEN**, where my read of today's live artifacts found
the underlying issue **closed**. Flagging so counsel does not spend time re-diagnosing something
already fixed.

1. **Google Calendar Limited Use disclosure** — `02-COMPLIANCE-MATRIX.md` §8 and `04-COUNSEL-
   QUESTIONS.md`'s framing describe this as unpublished. It is now published: the live privacy
   policy has a full Google Calendar section (line 181) closely matching what
   `01-PRIVACY-POLICY-DRAFT.md` drafted, including the Limited Use language and a link to Google's
   API Services User Data Policy. The underlying sufficiency question is still open (that is
   counsel's to confirm), but the publication gap itself is closed.
2. **`deleteAccount`'s `integrations` subcollection purge gap** (the Google Calendar token half of
   Q2) — confirmed fixed in code. `backend/functions/index.js` lines 1883–1886 include
   `"integrations"` in the purge list, with a code comment dating the fix to 2026-07-06. This
   status is already noted in `00-INDEX.md`'s own correction log, so it is not new information, but
   I independently re-verified it against the live file.
3. **Legal entity name** (Q19) — see L3 above. Both live documents now consistently say "Take Your
   Tithe LLC." Not previously noted as resolved anywhere in the pack's correction log.

---

## Already tracked — no new engineering finding, cross-reference only

Per instruction, these are not re-analyzed. Each is unchanged from the existing pack's framing,
except where a status update is noted above.

- Nacha WEB authorization-template sufficiency (Q9); Dwolla Platform Agreement consent-language,
  auditable-record, ToS-version-tracking, and SSN-transit-security confirmations (Q10) — moot in the
  near term only if the self-transfer architecture actually ships; still fully live and unresolved
  under the Dwolla-debit architecture that is the only code that currently exists (see C1).
- Reg E applicability and the ToS liability-waiver's enforceability (Q11) — unresolved; sharpened by
  H5's finding that the specific ACH-disclaimer language has since been dropped from the live ToS.
- GLBA Safeguards Rule applicability (Q12) — unresolved; status note at M3.
- 3-strike subscription-termination legality under auto-renewal/consumer-protection law (Q15).
- The full investment-destination question set (Q3–Q6, Q16–Q18) — unrelated to the privacy policy
  specifically; not re-examined here.
- Age floor with no in-app attestation (Q24) — unrelated in mechanism to H3 above, though both
  concern the same underlying 18+ requirement; H3 is additive, not a restatement.
- Every.org donor-data disclosure (Q25) — unchanged; the current live ToS/policy treatment of
  Every.org (privacy policy line 186; ToS line 180) is consistent with what Q25 already describes.
- Dwolla ToS incorporation-by-reference into Tithe's own ToS (Q21) — moot as currently drafted,
  since the live ToS no longer names Dwolla at all (see MM-3); will need to be re-asked once C1 is
  resolved in whichever direction keeps Dwolla in the picture.
- Plaid-credential exact-wording consistency (Q22) — unchanged; today's live privacy policy uses
  "We never see, store, or have access to your full account numbers, routing numbers, or bank login
  credentials" (line 168) and a second, related sentence in the Plaid discussion (line 218) — both
  consistent with what Q22 already flagged as needing a single canonical version.
- CCPA/CPRA retention-per-category, SPI right-to-limit, verification/response-timeline (Q7, Q8, and
  `01`'s Data Retention and California sections) — see H6 for the one additive point (appeals).

---

## Already adequate — what does not need Evan's time

- **Health data architecture.** No evidence found, in the files reviewed, of any HealthKit-derived
  value being transmitted off-device, logged, or persisted server-side. This supports the privacy
  policy's on-device-only claim (line 175). Caveat: this was not an exhaustive, codebase-wide search
  for every possible leak point (telemetry payloads, error-reporting breadcrumbs) — a final targeted
  grep before Evan's review would be cheap and would close this caveat, but nothing found today
  contradicts the claim.
- **SSN non-persistence, at the application-log level.** `createDwollaCustomer`'s `persist()` helper
  (`backend/functions/index.js` lines 469–473) writes only `dwollaCustomerUrl`, `dwollaCustomerStatus`,
  and `dwollaCustomerType` to Firestore — never the SSN, address, or date of birth. No `console.log`
  or `console.error` call site in the function logs these fields. (Platform-level Google Cloud
  infrastructure logging outside Tithe's own code remains an open question — already tracked.)
- **Consent UI mechanics.** `TitheConsentRow` (`Tithe/Views/LegalConsentView.swift`) is not
  pre-checked, presents clear plain-text disclosure, and gates the primary action — no dark-pattern
  indicators found in the specific consent surfaces reviewed (Screen9A, Screen9B).
- **In-app legal-document architecture.** `TermsOfServiceView.swift` and `PrivacyPolicyView.swift`
  both load the single canonical hosted URL via `LegalWebView.swift` (a `WKWebView` wrapper) rather
  than embedding a separate copy of the text — there is no risk of an in-app copy drifting out of
  sync with the published page, because there is only one copy.
- **Cross-user data exposure via the Community "friends" feature.** Confirmed closed at the
  Firestore-security-rules layer, independent of UI wiring — see L4.
- **`deleteAccount`'s Google Calendar token purge.** Confirmed fixed in code — see Status Updates.
- **CAN-SPAM.** No marketing-email infrastructure found — see L1.

---

## Needs licensed counsel

Every finding above is, by design, something this review can describe but not resolve. Consolidated,
in priority order:

1. **C1 — the architecture mismatch.** Which money-movement model actually ships, on what timeline,
   and whether the live legal text or the live code moves to match the other first. This is the
   single most urgent question in this document and gates real-money go-live entirely.
2. **C2 — Washington MHMDA / Nevada SB 370 applicability.** Whether Tithe's on-device HealthKit
   processing and fitness-goal framing trigger either statute, and if so, what a compliant
   consumer-health-data notice/consent/deletion regime requires. Nothing in the existing pack has
   ever addressed this.
3. **H1 — GDPR/UK GDPR posture.** Confirm the Article 3(2) non-targeting analysis and bless
   geo-restriction as the chosen path (or direct a different one), and confirm App Store Connect
   territory settings are actually configured to match once a decision is made.
4. **H2 — Global Privacy Control.** Confirm the substitute-statement approach is available given
   Tithe's actual practices and the exact current regulatory citation.
5. **H3 — App Store age rating.** Confirm whether 17+ metadata plus a contractual 18+ representation
   is sufficient, or whether an in-app attestation is also required (folds into Q24).
6. **H5 — vendor disclosure and liability-disclaimer adequacy**, once C1 is resolved.
7. **H6 — the full CCPA/CPRA cluster already staged in `01-PRIVACY-POLICY-DRAFT.md`** (retention per
   category, SPI right-to-limit, Dwolla/Plaid classification, verification process), plus the new
   appeals-mechanism question, **after `01` is reconciled against today's live text (H4)**.
8. **M1 — automated-processing disclosure sufficiency** for the Patterns/predictive-friction/
   Algorithm Audit features, and whether the "not a significant decision" read is one counsel is
   willing to stand behind given the January 1, 2027 CPRA ADMT compliance deadline.
9. **M3 — GLBA**, against today's shortened security narrative.
10. **M4 — breach-notification commitment**, and whether an operational incident-response plan needs
    to exist before the sentence is published.
11. **L2 — the business decision not to use arbitration/class-action-waiver language**, made with
    full awareness of C1 and C2's exposure profile.
12. Everything listed under "Already tracked" above remains open exactly as the existing pack
    describes it; this document does not change any of those answers.

**Restating the top-line disclaimer: nothing in this document is a compliance verdict. It is a map
of what to ask, where the evidence lives, and why each item matters, so that Monday's session with
Evan spends its time on judgment calls instead of re-discovering facts already sitting in the
codebase.**
