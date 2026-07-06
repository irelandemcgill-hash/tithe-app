# CONSUMER BEHAVIOR — The Science Behind the Mechanic

*Track 3 research deliverable · 2026-07-06 · grounded against the North Star Vision and the GTM voice spec (04_execution_doc.md §III).*

**What this document does.** It tests Tithe's exact mechanic — commit to a focus session; break early and a self-set consequence fires (ACH transfer to your own savings/investments, a charity donation, or an Apple-Watch-verified workout) — against the commitment-device, attention-science, and motivation literatures. It says where the evidence is strong, where the mechanic risks backfiring, and where the honest answer is "we don't know yet." All mitigations proposed are framing, copy, or tuning of existing surfaces. No new features. Restraint is the law.

**How to read the citations.** Effect sizes are given where the literature supports them. Claims that could not be firmly grounded are marked ⚠ and collected in the Uncertainty Register at the end. Platform-reported data (stickK, Beeminder) is labeled as such — it is directionally useful and methodologically weak.

---

## 1. Where the science says the mechanic works

### 1.1 Losses loom larger than gains — the engine under the whole product

**Finding.** In prospect theory, losses are weighted roughly twice as heavily as equivalent gains. Tversky & Kahneman's (1992) canonical estimate of the loss-aversion coefficient is λ = 2.25 ([Journal of Risk and Uncertainty](https://metricgate.com/docs/cumulative-prospect-theory/)); a modern meta-analysis across 607 estimates puts the mean at λ ≈ 1.96, 95% CI [1.82, 2.10] ([Brown et al., meta-analysis of empirical loss-aversion estimates](https://economics.appstate.edu/sites/default/files/loss_aversion_meta-analysis_1.pdf)).

**Map to Tithe.** A $30 stake deters like a ~$60 reward would motivate. This is why the mechanic can stay *small and dignified*: modest, member-set stakes carry disproportionate behavioral weight, and Tithe never needs the escalating-jackpot logic of gamified apps. It also warns against over-stake framing — λ ≈ 2 cuts both ways, and a stake that maims rather than stings is cruelty, which the vision doc already forbids ("too low to sting and it's theater; too high and it's cruelty").

**Caveat.** The 2.25 figure came from ~25 graduate students making hypothetical choices; estimates vary by method and population ([Atticus Li, replication review](https://atticusli.com/replication-crisis/loss-aversion/)). Treat "about 2×" as the defensible claim, not 2.25 as a constant of nature.

### 1.2 Loss-framed incentives outperform identical gain-framed ones

**Finding.** Patel et al. (2016) randomized 281 overweight adults to a 7,000-step goal with (a) $1.40/day gain, (b) daily lottery, or (c) $42 allocated up front with $1.40 *removed* per missed day — economically identical amounts. Only the loss-framed arm significantly beat control; gain and lottery arms did not ([Annals of Internal Medicine 164(6)](https://www.acpjournals.org/doi/10.7326/m15-1635); [CHIBE summary](https://chibe.upenn.edu/news/loss-incentive-motivates-employees-to-take-more-steps/)).

**Map to Tithe.** Tithe is structurally loss-framed: the stake is armed before the session and fires on the break. The literature says this is the *strong* side of the framing space — the same dollars deployed as a reward-for-focusing ("earn $1.40 per completed session") would predictably do less. The product's refusal of rewards is not just brand law; it is the empirically better design.

### 1.3 Deposit contracts produce real behavior change — among those who accept them

**Finding (smoking, money at stake).** In the CARES randomized trial in the Philippines (Giné, Karlan & Zinman 2010), smokers deposited their own money for six months, forfeit to charity on a failed urine test. Being *offered* the account raised 6-month quit rates by ~3–6 percentage points over control (a large relative effect given only 11% took up), and the effect persisted at *surprise* 12-month tests — evidence of durable cessation, not test-gaming ([AEJ: Applied 2(4): 213–35](https://www.aeaweb.org/articles?id=10.1257/app.2.4.213)).

**Finding (weight, deposit contracts).** Volpp et al. (2008): over 16 weeks, the deposit-contract arm lost 14.0 lb versus 3.9 lb for control; 47.4% of deposit-contract participants hit the 16-lb target versus 10.5% of controls ([JAMA / HBS copy](https://www.hbs.edu/ris/download.aspx?name=Volpp+et+al+2008+-+Financial+Incentive-Based+Approaches+for+Weight+Loss.pdf)). Weight regained after incentives were removed ([follow-up literature](https://pmc.ncbi.nlm.nih.gov/articles/PMC3101962/)) — see §2.5 on what happens when the scaffolding comes off.

**Finding (deposits vs. rewards, the cleanest comparison).** Halpern et al. (2015), N = 2,538 smokers: reward programs were accepted by 90% of those offered; deposit programs by only 13.7%. But *among acceptors*, deposits outperformed rewards by 13.2 percentage points in sustained abstinence ([NEJM 372:2108–17](https://www.nejm.org/doi/full/10.1056/nejmoa1414293)).

**Map to Tithe.** This is the single most load-bearing pattern for Tithe's business: **the self-selected minority who arm real stakes get outsized results, and the barrier is take-up, not efficacy.** Tithe's answer to the take-up problem is not to dilute the mechanic but to route around it with brand (feel → think → belong → act): membership is purchased as identity, and the stake is armed *after* belonging is established. The paywall filters for exactly the population in whom deposit contracts work. The vision doc's "consequence engagement" metric (§7) is the right one to watch — it is the per-protocol population from Halpern.

### 1.4 People will pre-commit to costly penalties on their own work — imperfectly

**Finding.** Ariely & Wertenbroch (2002): students voluntarily self-imposed earlier, grade-penalized deadlines (yes to willingness), the deadlines improved performance (yes to efficacy), but people set them suboptimally (no to calibration) ([Psychological Science 13(3)](https://journals.sagepub.com/doi/abs/10.1111/1467-9280.00441); [MIT PDF](https://web.mit.edu/ariely/www/MIT/Papers/deadlines.pdf)). ⚠ A 2024 replication of Study 2 did not reproduce the performance effect ([Hyndman & Bisin, SSRN](https://papers.ssrn.com/sol3/Delivery.cfm/5053636.pdf?abstractid=5053636&mirid=1&type=2)) — willingness to self-impose is the robust half of the result.

**Map to Tithe.** Members will genuinely choose to bind themselves — but they will not naturally set the *right* stake or session length. That is a copy problem, not a feature problem: the stake-setting moment can carry calibration guidance ("choose the amount you would actually mind") without any new mechanism. See Design Implication 4.

### 1.5 Commitment platforms in the wild: directionally consistent, methodologically weak

**Finding.** stickK's platform data (self-reported, non-randomized — treat accordingly): contracts with money at stake plus a referee report ~78% success versus ~35% with no stakes; no-penalty agreements succeed ~29% of the time ([stickK](https://www.stickk.com/aboutus); [Yale Daily News](https://yaledailynews.com/blog/2012/02/21/stickk-helps-the-irresolute/)). Analyses of stickK data find anti-charity stakes outperform charity/friend destinations by ~6 pp ([Making the stickK Stick, working paper](https://www.scribd.com/document/474666741/Making-the-Stickk-Stick)). Beeminder publishes its pledge mechanics ($5 → $810 exponential schedule) and openly discusses that its revenue comes from derailments; no independent efficacy research exists ([Beeminder blog](https://blog.beeminder.com/exponential/), [the "perverse incentives" paradox](https://blog.beeminder.com/perverse/)).

**Map to Tithe.** Two lessons. First, the *destination* of forfeited money modulates deterrence (anti-charity > charity > friend) — which matters directly for ranking Tithe's three consequences (§3). Second, Beeminder's structural conflict — the platform profits when the user fails — is precisely what Tithe's business model already refuses ("Tithe's revenue does not grow when members fail," North Star §7). That refusal is not just ethics; it is the answer to the gambling-adjacency question (§2.6).

### 1.6 Naming the intention works — the "why" and the ceremony are evidence-backed

**Finding.** Implementation intentions ("if situation X, then I will Y") improve goal attainment with a medium-to-large effect, d = 0.65 across 94 independent tests (Gollwitzer & Sheeran 2006, [meta-analysis](https://www.researchgate.net/publication/37367696_Implementation_Intentions_and_Goal_Achievement_A_Meta-Analysis_of_Effects_and_Processes)). Effects include shielding ongoing goal pursuit from distraction — the exact job of a focus session.

**Map to Tithe.** The commitment ceremony (Signature Moment 1: "you name what this hour is for and what it's worth") is a working implementation intention, not decoration. The session intent field and the pre-session consequence preview ("$30 moves to your savings if you break early" — already canonical clear-register copy) together form the if-then structure the literature rewards. The "why" journal accreting in the Mirror is longitudinal implementation-intention practice.

### 1.7 The phone itself taxes cognition; interruption has a real price

**Finding (mere presence).** Ward, Duke, Gneezy & Bos (2017): one's own smartphone visible on the desk reduced available working-memory capacity and fluid intelligence versus phone-in-another-room, *even when silenced and face-down*, with the largest costs among the most dependent users ([JACR 2(2):140–54](https://www.journals.uchicago.edu/doi/full/10.1086/691462)). ⚠ A 2023 meta-analysis found the pooled mere-presence effect fragile and often nonsignificant across replications ([PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC10525686/)) — hold this claim gently.

**Finding (interruption).** Gloria Mark's field studies: interrupted work is resumed after ~23 minutes on average, via ~two intervening tasks, and interruption raises stress and frustration even when total work gets done ([Mark, CHI 2008](https://ics.uci.edu/~gmark/chi08-mark.pdf)). ⚠ The famous "23 minutes 15 seconds" figure traces to Mark's interviews rather than a primary table ([provenance analysis](https://blog.oberien.de/2023/11/05/23-minutes-15-seconds.html)); her 2023 work reports median screen attention has fallen to ~47 seconds. Use "roughly 20 minutes to fully resettle" in any member-facing claim, not the false-precision number.

**Map to Tithe.** This is the honest economic argument for the product: one break does not cost one glance, it costs the resettling. A 25-minute session broken at minute 10 loses most of its value — which is why the consequence attaches to the *break*, not to some engagement metric. It also grounds a copy opportunity that requires no feature: the session-setup surface can suggest the phone go in another room (§5, Implication 9).

### 1.8 Habit forms on the timescale of months, and one miss does not break it

**Finding.** Lally et al. (2010): automaticity for a new daily behavior plateaued at a median of 66 days, range 18–254; missing a single day did not measurably derail the curve ([EJSP 40(6):998–1009](https://onlinelibrary.wiley.com/doi/abs/10.1002/ejsp.674); [UCL summary](https://www.ucl.ac.uk/news/2009/aug/how-long-does-it-take-form-habit)).

**Map to Tithe.** Two consequences. First, retention economics: the product's value compounds over months, which matches the membership model and the annual-plan preference — Tithe is selling the 66-to-254-day arc, not a 7-day trial thrill. Second, failure framing: "a single miss doesn't break the curve" is the scientifically accurate anti-shame line after a fired consequence (§2.3, §5 Implication 5). No streaks needed — which is convenient, because streaks are banned. The evidence here is that *streak integrity was never the active ingredient*; repetition in a stable context was.

### 1.9 The anti-gamification stance is scientifically respectable, not just aesthetic

**Finding.** The variable-reward loop canonized by Eyal's *Hooked* (2014) — trigger, action, variable reward, investment — is the mechanism Tithe indicts. The backlash literature converges on two critiques: the personal-responsibility defense of habit-forming design echoes the tobacco playbook ([Wikipedia summary of critiques](https://en.wikipedia.org/wiki/Nir_Eyal)), and even on its own terms the model is unreliable — major products succeed by *reducing* reward variability ([Big Think review](https://bigthink.com/wikimind/an-incomplete-loop-a-review-of-hooked-by-nir-eyal/)). Eyal's own follow-up, *Indistractable* (2019), pivoted to user defense.

**Map to Tithe.** Tithe's refusals (no streaks, no variable rewards, no engagement mechanics) place it on the defensible side of a live ethical argument, and the Algorithm Audit's content — feed mechanics, streaks, variable reinforcement — is a fair description of the mechanisms in the critical literature. The brand can state this plainly without naming competitors: the product's absence of hooks *is* the evidence of whose side it is on.

---

## 2. Where it risks backfiring

Each risk below ends with the mitigation *the framing can provide*. None require features.

### 2.1 "A fine is a price" — paying can license the behavior

**Risk.** Gneezy & Rustichini (2000): when Haifa daycares introduced a small fine for late pickup, lateness roughly doubled — and stayed elevated after the fine was removed. The fine converted a moral obligation into a purchasable service ([Journal of Legal Studies PDF](https://www.ius.uzh.ch/dam/jcr:ed3f9a0b-ab68-4cf6-a18c-a480b33c9456/Gneezy%20et%20al%20A%20Fine%20is%20a%20Price.pdf)). ⚠ Later survey-based replications are mixed ([Alabama working paper](https://scholarship.law.ua.edu/cgi/viewcontent.cgi?article=1729&context=fac_working_papers)), but the mechanism — prices crowd out norms — is well-theorized (Gneezy, Meier & Rey-Biel 2011, [JEP 25(4):191–210](https://www.aeaweb.org/articles?id=10.1257%2Fjep.25.4.191)).

**Tithe's exposure.** A member could learn to read the consequence as an exit fee: "$30 and I'm free." Worst case for the flagship consequence: "I broke early, but the money went to my own savings — I basically win either way." That reframe converts the stake from a promise into a menu price, and the deterrent decays with each purchase.

**Framing mitigation.** The daycare fine was *imposed by the institution and priced by the institution*. Tithe's consequence is authored by the member — and the copy must never let that authorship blur. The fork's canonical line ("you set this consequence — we're just keeping your word") is exactly the correct counter-spell: it re-attaches the moment to the promise, not to a transaction. Reinforcements: never use fee/fine/penalty/charge language anywhere near the consequence; never present the consequence as an option *at the fork* in a way that resembles a checkout ("Pay $30 to end session" is brand death); the settlement copy should complete the word-keeping frame ("Your tithe is due. $30, to your savings.") rather than a receipt frame. The name of the product is the mitigation — a tithe is given to something you believe in, not paid to escape something.

### 2.2 Extrinsic consequences can crowd out intrinsic motivation

**Risk.** Deci, Koestner & Ryan (1999), 128 experiments: expected, tangible rewards undermine intrinsic motivation (free-choice effect sizes −0.28 to −0.40) ([Psychological Bulletin 125(6):627–68](https://home.ubalt.edu/tmitch/642/articles%20syllabus/Deci%20Koestner%20Ryan%20meta%20IM%20psy%20bull%2099.pdf)). Gneezy, Meier & Rey-Biel (2011) generalize: incentives change what the task *means*, and short-run compliance can purchase long-run motivational damage.

**Tithe's exposure.** If focusing comes to mean "avoiding the stake," the member's relationship to her own attention becomes instrumental — and if she ever disarms the stake, focus may collapse below baseline (the undermining effect is measured precisely in the post-incentive free-choice period).

**Why the exposure is smaller than it looks — with evidence.** Self-determination theory's undermining effect is driven by rewards experienced as *external control*. Tithe's mechanic is self-authored on every axis the theory cares about: the member sets the amount, the destination, the session, and the why. Autonomy-supportive structure does not show the undermining pattern; controlling structure does (Deci et al. 2001, [Review of Educational Research](https://www.selfdeterminationtheory.org/SDT/documents/2001_DeciKoestnerRyan.pdf)). The vision's own north star — the member for whom "the consequence stopped firing because it stopped being needed" (§ Who the member becomes) — is the SDT-correct outcome: scaffold, then internalize, then the scaffold goes quiet.

**Framing mitigation.** Copy must always locate the agency in the member: "you decided," "your word," "your price" — never "Tithe kept you focused." The Ledger surfaces *reclaimed life*, not stakes avoided; the accumulation framing rewards competence and autonomy (the two SDT nutrients) rather than compliance. And marketing should never promise "Tithe makes you focus" — the accurate and safer claim is "Tithe holds your word."

### 2.3 Shame spirals and the abstinence violation effect — the post-failure cliff

**Risk.** Tangney's program of research distinguishes guilt ("I *did* something bad" → repair, approach) from shame ("I *am* bad" → withdrawal, hiding), with shame-proneness predicting depression, anxiety, and avoidance ([Tangney 1995](http://www.rpforschools.net/articles/ASP/Tangney%201995%20Constructive%20and%20Destructive%20Aspects%20of%20Shame%20and%20Guilt.pdf); [review](https://pmc.ncbi.nlm.nih.gov/articles/PMC6143989/)). Marlatt's abstinence violation effect shows how one lapse becomes collapse: an internal, global attribution ("this proves what I am") plus shame converts a single failure into abandonment of the goal — the "what-the-hell" cascade ([Larimer, Palmer & Marlatt, relapse-prevention overview](https://pmc.ncbi.nlm.nih.gov/articles/PMC6760427/)).

**Tithe's exposure.** The fired consequence is the highest-churn moment in the product. A member who breaks, pays, and feels *judged* has every AVE ingredient: money moved (salient), a "failure" recorded (attributable), an app that witnessed it (audience). If the settlement reads as verdict, she deletes the app to delete the witness.

**Framing mitigation.** Every string at the fork and settlement must be behavior-attributed and situation-permitting, never self-attributed: "the session ended early" (event), never "you failed" (identity). The settlement is the system *working* — her word was kept, the money is in her savings, the account is square — not a debt of character. Lally gives the factually true consolation: one miss does not break the curve. And the clear register is itself the anti-shame device: shame lives in editorializing, and the clear register's refusal to editorialize ("$30, to your savings.") is dignity by subtraction. The voice spec already encodes this ("never punishment-coded"); this section is the scientific reason it is load-bearing rather than tonal preference.

### 2.4 The take-up paradox — most people will not arm the stake

**Risk.** Demand for commitment is chronically low: take-up runs ~10–30% across savings, smoking, exercise, and work contexts ([review](https://www.sciencedirect.com/science/article/abs/pii/S0167268124003706)); Ericson & Laibson flag the low willingness-to-pay for commitment as a standing open question ([NBER w26161](https://www.nber.org/system/files/working_papers/w26161/w26161.pdf)). Worse, commitment can *harm* the wrong customers: in Anett John's field experiment, naive present-biased individuals took up commitment contracts, failed them, and paid penalties without changing behavior — welfare-negative take-up ([When Commitment Fails](https://economics.yale.edu/sites/default/files/john_when_commitment_fails_march2018.pdf)).

**Tithe's exposure.** Two-sided. (a) Conversion: most downloads will hesitate at arming a real stake — if the funnel demands it early, the funnel dies. (b) Ethics and churn: the members most eager to set large stakes may be the miscalibrated ones who fail repeatedly, bleed money into their own savings (best case) or to charity (real loss), and churn resentful.

**Framing mitigation.** The brand already solves (a) correctly: the feel → think → belong → act sequence means the stake is armed after identity is established, not at first launch — and Halpern's 90%-vs-14% acceptance gap shows how much *presentation* of the same economics moves take-up. For (b), stake-setting copy should coach calibration downward-first ("start with an amount you would actually mind, not the amount that would impress you") and treat repeated firings as information: the Mirror can *say* (it already has Patterns) that a consequence firing weekly is a stake that isn't working, in observational register, without any new mechanism. The fitness consequence is the natural on-ramp — real cost, zero dollars — and copy can present it as the honorable starting point rather than the lesser option.

### 2.5 Behavior reverts when scaffolding is removed — the regain problem

**Risk.** Volpp's weight cohorts regained after incentives ended ([PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC3101962/)); SEED's savings effect decayed from +81% at one year to a nonsignificant +33% at 2.5 years ([J-PAL](https://www.povertyactionlab.org/evaluation/commitment-savings-products-philippines)). Incentive effects are strongest while the incentive is live.

**Tithe's exposure.** Mild, because Tithe is a *standing* commitment device, not a 16-week program — the scaffold doesn't expire unless the member disarms it. The real exposure is narrative: if members expect the mechanic to "cure" them and graduate, decay after disarming will read as product failure.

**Framing mitigation.** Never promise cure; promise practice. The correct long-arc story is the one the vision already tells: the consequence goes quiet because it stopped being needed *while membership continues* — the room, not the mechanic, is what she stays for. Marketing that frames Tithe as a 30-day fix would set up the exact regain disappointment the literature predicts.

### 2.6 The gambling-adjacency line

**Risk.** Stake-escalation mechanics, house-profits-from-failure models, and variable outcomes are the anatomy of gambling products. Beeminder's own writing acknowledges the "perverse incentive" of profiting from derailments ([Beeminder](https://blog.beeminder.com/perverse/)). A consequence app drifts toward gambling-adjacency when (a) the platform's revenue rises with user failure, (b) stakes escalate automatically, (c) outcomes are uncertain or variable, or (d) the user chases losses.

**Tithe's position — structurally clean, and the framing must keep it legible.** No house edge: consequence money is never Tithe's ("not revenue, not float, and never Tithe's to touch," North Star §7). No escalation schedule: the stake is flat and member-set. No variable outcome: the consequence is deterministic and previewed in exact dollars before the session. No win state: there is nothing to chase — you cannot "win back" a fired tithe. That is four-for-four against the gambling anatomy. ⚠ This is an ethics analysis, not a legal opinion; anything regulatory routes to tithe-legal-compliance.

**Framing mitigation.** Keep the determinism visible (the exact-dollar preview is doing ethical work, not just UX work), and never borrow casino grammar — no "double or nothing," no "raise the stakes" prompts, no celebratory language when a consequence is avoided. Restraint here is a compliance posture as much as a taste.

### 2.7 Populations this product should not be sold to

The mechanic is safe for the financially cushioned and psychologically sturdy — the actual target. The framing must not let it reach:

- **The financially fragile.** Scarcity itself taxes cognitive bandwidth and impairs exactly the executive function the product demands (Mullainathan & Shafir, *Scarcity*, 2013; [review](https://link.springer.com/article/10.1007/s11238-021-09802-7)). For someone juggling overdrafts, a $30 liquidity hit is not a sting, it is harm — and the NSF/insufficient-funds path ("Your account can't cover this right now. Nothing moved.") already encodes the right behavior: fail safe, no debt, no retry pressure. Marketing filter: price and brand already select against this population; performance-marketing tactics (discounting, urgency) that would reach past that filter are banned anyway. The filter is the mitigation.
- **Compulsive or chasing patterns.** Anyone who relates to stakes the way problem gamblers relate to losses — re-arming bigger after each firing. The product's flat, member-set stake and the absence of any win state give this pattern nothing to feed on, and stake-setting copy that coaches *downward* (§2.4) is the framing backstop.
- **Compulsive exercisers, for the workout consequence.** An Apple-Watch-verified workout is a humane consequence for the sedentary-leaning member and a harmful one for someone with compulsive-exercise or eating-disorder patterns. Consequence-selection copy should frame the workout as *movement owed to your wellbeing*, never as burn-off or penance — penance framing is precisely the ED-adjacent script. ⚠ No direct literature on exercise-as-consequence apps was found; this is flagged as a precaution from the adjacent clinical literature, not a cited finding.
- **The clinically shame-prone.** Tangney's work says shame-prone individuals metabolize any failure event as identity verdict (§2.3). Tithe cannot screen for this, but its universal anti-shame register is the population-level mitigation — the copy that protects the sturdy member's dignity is the same copy that fails safest for the fragile one.

---

## 3. The self-transfer question — does money-to-your-own-savings sting enough?

The flagship consequence moves the member's money from her checking account to her *own* savings or investments. Net worth unchanged. Is that a consequence at all? The honest answer: **theory says yes, moderately; direct evidence says nothing yet; and the destination ranking almost certainly runs charity > self-transfer for deterrence, with self-transfer winning on ethics, brand, and repeat-arming.**

### The case that it stings

1. **Mental accounting makes it a real loss.** Money is not psychologically fungible; people code outcomes against reference points within labeled accounts (Thaler 1985, [Marketing Science](https://www.behavioraleconomics.com/resources/mini-encyclopedia-of-be/mental-accounting/); Thaler 1999, ["Mental Accounting Matters," JBDM](https://people.bath.ac.uk/mnsrf/Teaching%202011/Thaler-99.pdf)). The transfer debits the *spendable-money* account — the one the present self lives out of — and books the credit to an account (future/savings) the present self systematically undervalues. Within the accounting frame that actually governs in-the-moment behavior, $30 left the room.
2. **The present-biased self values liquidity above all.** The entire commitment-savings literature works by restricting access to one's *own* money: SEED members accepted pure illiquidity — no interest premium, no match — and it raised savings 81% in a year ([Ashraf, Karlan & Yin 2006, via J-PAL](https://www.povertyactionlab.org/evaluation/commitment-savings-products-philippines)). If losing liquidity over one's own money were behaviorally inert, commitment savings accounts would not work at all. The break-moment self wants the feed *now*; the transfer takes spending power *now*. To the self that matters at the fork, it is a loss.
3. **The transaction itself is aversive.** The "pain of paying" attaches to the act of parting with money, partially independent of net-worth math (Prelec & Loewenstein 1998, "The Red and the Black," *Marketing Science* 17(1):4–28). An ACH debit you watch happen — visible, traceable, in exact dollars — carries transactional sting even when the beneficiary is future-you.
4. **Loss-framing worked in Patel with money that was arguably never the participants'.** The $42 upfront "allocation" was endowed on paper and clawed back per missed day — and it beat identical gain framing ([Annals 164(6)](https://www.acpjournals.org/doi/10.7326/m15-1635)). Psychological ownership, not legal title, drives the sting. The member's checking balance is maximally owned; the debit is maximally felt.
5. **Earmarking evidence says the destination stays sticky.** Labeled, partitioned savings resist raiding: partitioning earmarked savings into two envelopes raised savings 72% among Indian day laborers, and a photo of one's children on the envelope raised it further (Soman & Cheema 2011, [JMR 48(SPL)](https://journals.sagepub.com/doi/10.1509/jmkr.48.SPL.S14)). Mapped to Tithe: a fired transfer into a *named* destination ("your future," a named goal) is less likely to be quietly re-withdrawn — which protects the sting from being undone an hour later.

### The case that it doesn't sting enough

1. **No study tests this destination.** Every strong deterrence result in the deposit-contract literature involves true forfeiture — CARES money went to charity on failure; Volpp deposits were lost; stickK money leaves. ⚠ No RCT of transfer-to-own-savings as a behavioral penalty was found. This is a genuine evidence gap, not a nuance.
2. **Destination aversiveness appears to scale deterrence.** stickK's data ranks anti-charity above charity above friend (~6 pp; [working paper](https://www.scribd.com/document/474666741/Making-the-Stickk-Stick)). Self-transfer sits below "friend" on any aversiveness scale — extrapolation predicts it is the *weakest* deterrent destination in Tithe's lineup. ⚠ Extrapolation, platform data.
3. **The licensing reframe is most seductive here.** "I saved money by failing" is a coherent story a clever member can tell herself (§2.1). Charity money is gone; self-transfer money is arguably *improved*. A member optimizing for self-regard can rationalize the flagship consequence in a way she cannot rationalize the other two.
4. **Habituation.** The pain of paying dulls with repetition, and a transfer that lands in your own account may dull faster — the tenth firing books as "auto-save" rather than "broken word." ⚠ Inference from the pain-of-paying and adaptation literatures; not directly measured.

### The honest synthesis

Self-transfer is best understood as a **soft commitment device** in the Ashraf-Karlan-Yin sense — real behavioral force through liquidity restriction and mental accounting, weaker than hard forfeiture, with the enormous compensating virtues that it is *ethically unimpeachable* (no one is harmed, including the member), *brand-perfect* (redirect, not restrict; devotion, not punishment), and *re-armable without resentment* (a member who loses $30 to charity five times may quit; a member who moves $150 to her own savings five times has $150 in savings and a lesson). The take-up paradox (§2.4) also cuts in its favor: the least aversive stake is the one members will actually arm, and an armed soft stake beats an unarmed hard one every time — Halpern's whole result in one sentence.

**What would strengthen it within brand law (framing only):**

- **Let the member name the destination.** "Your savings" is weak earmarking; "the Lisbon fund," "the house," "your future self" is strong earmarking (Soman & Cheema). The destination label already exists in setup; the copy should invite a *name*, and the fork line should use it: "$30, to the house." Specificity is the sting-preserver.
- **Make the settlement felt, not celebrated and not hidden.** The transfer should be witnessed in clear register — exact amount, exact destination, the word "moved" — because the pain of paying requires the payment to be *seen*. Burying it in a summary would anesthetize the mechanic; dressing it up would gamify it.
- **Calibrate at setup with one honest question.** The copy can ask, in warm register, the discriminating question: "Choose the consequence you'd actually mind." A member who knows self-transfer won't deter her is thereby pointed at charity or the workout — self-selection doing the work an algorithm shouldn't.
- **Never market self-transfer as "you win either way."** That line will tempt every growth-marketing instinct, and it is the licensing reframe (§2.1) said out loud. The correct claim is narrower and stronger: *nothing is wasted, but your word still has a price.*
- **Preserve the asymmetry between arming and firing.** Before the session, the stake framed as promise; at the fork, as word-keeping; at settlement, as fact. Three registers of the same $30, none of them "purchase."

---

## 4. Margot — what the research supports about the psychographic

The strategy docs define Margot as the archetype who "already lives this way... she validates the product's taste level by choosing it anyway," with revenue from the aspiration layer who buy Tithe "the way they buy The Row or Diptyque" (04_execution_doc.md §I). The consumer literature supports more of this than one might expect — with one structural tension worth naming.

**Quiet signals are real, and they are hers.** Berger & Ward (2010): high-cultural-capital insiders prefer subtle, low-prominence markers legible only to other insiders, precisely *because* the mainstream cannot decode them ([JCR](https://papers.ssrn.com/sol3/papers.cfm?abstract_id=1242282)). Eckhardt, Belk & Wilson formalize the shift: "inconspicuousness is the new conspicuousness" ([The Rise of Inconspicuous Consumption](https://www.researchgate.net/publication/269635436_The_Rise_of_Inconspicuous_Consumption)). Han, Nunes & Drèze's typology puts Margot in the "patrician" quadrant — high wealth, low need for status, quiet-branded goods that whisper to peers ([Signaling Status with Luxury Goods, J. Marketing 2010](https://www.researchgate.net/publication/227631662_Subtle_Signals_of_Inconspicuous_Consumption)). Tithe's signal design — the lamb with no wordmark, the behavioral tell ("hers is the phone you have never actually seen at dinner") — is a textbook patrician signal: invisible to the mainstream, unmistakable to the room.

**The named tension.** In the Han-Nunes-Drèze typology, the *aspiration layer* — high need for status, building wealth — typically prefers *louder* signals ("parvenus"). Tithe asks the aspiration layer to adopt patrician signaling before they are patricians. The literature says this works only when the quiet signal has a decoding community attached — which is exactly what the invite-gated community and the shared vocabulary (the essays) provide. The brand architecture is, perhaps unknowingly, the published solution to its own typology problem: the essays teach the code, the room supplies the audience who can read it.

**Disconnection is already a status good.** The emerging disconnection literature documents "conspicuous disengagement" — deliberate non-use of technology performed as taste and distinction ([The Analogue Idyll, ch. 5](https://bristoluniversitypressdigital.com/edcollchap/book/9781529233728/ch005.xml)), and a growing commodification of disconnection marketed to precisely this demographic ([commodified digital disconnection discourse](https://www.researchgate.net/publication/375101337_Who_cares_about_digital_disconnection_Exploring_commodified_digital_disconnection_discourse_through_a_relational_lens)). The luxury press now frames the ability to be unreachable as the marker of "financial and emotional freedom" ([LUXUO](https://www.luxuo.com/style/opinion-digital-detoxes-have-become-the-ultimate-status-symbol-in-a-hyperconnected-age.html)). ⚠ This literature is young, largely qualitative, and partly trade-press; directionally strong, effect sizes nonexistent.

**Paying for absence has an evidence base.** Whillans et al. (2017), N = 6,271 across four countries: spending money on time-saving services predicts higher life satisfaction, and experimentally, time-saving purchases beat material purchases for same-day wellbeing — a buffer against "time famine" ([PNAS 114(32):8523–27](https://www.pnas.org/doi/10.1073/pnas.1706541114)). Notably, only ~2% of adults spontaneously spend a windfall on buying time — the willingness-to-pay exists but the category is under-purchased, which is what an early category (the "intention economy") should look like. Tithe extends the logic one step: from buying time back from *chores* to buying attention back from *feeds*. ⚠ That extension is an argument, not a finding.

**Wellness-as-status supports the price point, weakly-sourced but directionally clear.** The wellness economy is valued at $5.6T (Global Wellness Institute, via [Fitt Insider](https://insider.fitt.co/wellness-is-the-new-luxury-gen-z-status-symbol/)); industry surveys report large majorities treating wellness signaling as being "dialed in mentally, physically, and culturally," and health/discipline displacing goods as the elite status marker ([Luxury Society](https://luxurysociety.com/en/health-and-wellness-is-luxurys-new-favourite-marketing-tool-heres-why/)). ⚠ Industry-grade sources; use for narrative confidence, never in member-facing claims.

**On high-achieving women and productivity tooling specifically, the academic literature is thin.** Clinical and practitioner writing describes the "productivity trap" — high-achieving women reporting guilt at rest, perfectionism as anxiety, a nervous system that "never fully powers down" ([practitioner literature](https://www.climbinghillscounseling.com/blog-therapy-for-women-south-carolina-north-carolina-florida/the-productivity-trap-why-high-achieving-women-feel-guilty-resting-and-how-to-break-free)), and the tracking literature warns that *excessive self-quantification can itself produce anxiety* — over-tracking worsening what it measures. ⚠ No peer-reviewed effect sizes found for this population-product fit. But note the design consequence: the warning about tracking-induced anxiety is an argument *for* Tithe's restraint — a Margot-shaped member is plausibly over-tracked already, and a product that measures one honest number (reclaimed hours) instead of forty is the therapeutic counter-position. Tithe should be the app that asks less of her, and the research on tracking fatigue quietly supports that as the differentiator.

**Willingness to pay, synthesized.** The pricing doc's own observation stands: $9.99/month is mass-premium, priced for signal propagation, with "the consequence as the real price." The consumer literature adds one refinement — for patrician-signal goods, *price is not the signal; fluency in the code is.* The subscription buys entry; the visible behavioral change (the unseen phone) is the status good; the community is where it gets decoded. That stack is coherent with everything above.

---

## 5. Design implications — framing, copy, and tuning only

No new features. Each implication names its evidence.

1. **The fork's line is load-bearing — protect it like the logo.** "You set this consequence — we're just keeping your word" is the precise counter-measure to fine-is-a-price licensing (Gneezy & Rustichini). Every future rewrite of the fork must preserve authorship-attribution ("you set") and promise-framing ("your word"). Banned vocabulary within this surface: fee, fine, penalty, charge, pay to, unlock, cancel fee.

2. **Attribute failure to the event, never the self.** All post-break copy uses behavior/event grammar ("the session ended early," "your tithe is due") and never identity grammar ("you failed," "you gave in"). This is the Tangney guilt-not-shame distinction and the Marlatt AVE firewall, rendered as a copy rule. The clear register's refusal to editorialize is itself the anti-shame mechanism — resist any future warm-register creep into the settlement.

3. **Close every settlement with the account square.** The final beat of the consequence flow should establish completeness: the word was kept, the money moved (exact amount, named destination), nothing is owed, the next session is unremarked-upon but available. AVE research says the lapse-to-relapse slide feeds on unresolved failure affect; a settled ledger is the framing that ends the episode. ("Made honest, not punished" — the vision already has the phrase; the copy just has to obey it.)

4. **Coach the stake downward at setup.** Ariely & Wertenbroch: people self-impose commitment willingly but calibrate badly. Beeminder's operational learning: stakes set too high never get armed. Setup copy should anchor modest and honest — "choose an amount you'd actually mind, not one that would impress anyone" — and let loss aversion's 2× multiplier do the heavy lifting. A $25 stake that gets armed beats a $200 stake that doesn't (Halpern's acceptance-vs-efficacy lesson in miniature).

5. **Normalize the single miss with Lally's fact.** Somewhere quiet after a fired consequence — not a consolation card, a single line — the truth that one miss does not break the arc: "One early exit doesn't undo the hours." This is scientifically accurate (Lally et al. 2010: missing one day did not derail automaticity) and is the anti-churn framing at the highest-churn moment. It also demonstrates *why* no streaks: the streak was never the active ingredient.

6. **Invite a name for the savings destination.** Earmarking with specific, personal labels measurably hardens savings against raiding and raises commitment (Soman & Cheema 2011; Thaler's mental accounting). The destination field already exists; the copy should invite a name ("What is this for?") and reuse it verbatim at the preview, fork, and settlement: "$30, to the house." One noun, three surfaces, no feature.

7. **Ask the discriminating question at consequence selection.** "Choose the one you'd actually mind." This single warm-register line routes members honestly among the three consequences (charity for those who'd shrug off self-transfer, the workout for the money-numb, savings for the liquidity-sensitive), implements Halpern-style self-selection, and is Tithe's answer to the soft-vs-hard commitment gap without adding anything.

8. **Frame the workout as movement owed to wellbeing, never as penance.** The vocabulary "burn it off," "earn it back," or any exchange-rate between failure and exertion is both ED-adjacent (§2.7) and punishment-coded (banned). Correct register: the consequence is a gift of movement to yourself that your watch witnesses. Same mechanic, opposite meaning.

9. **Put the mere-presence finding to work in session-setup copy.** Ward et al. (2017): the phone's visible presence taxes working memory even when unused (held gently — the meta-analytic picture is mixed). A single optional suggestion at session start — "It works better in another room" — extends the product's effect beyond app-blocking at zero feature cost, and is the kind of observational, trusting line the voice spec wants.

10. **Marketing leads with authorship, never with the penalty.** The take-up paradox says penalty-forward framing suppresses adoption 6× (90% vs 14%, Halpern). The tagline already leads correctly ("Your attention has a price. For once, you get to set it" — sovereignty, not consequence). Hold that order everywhere: authorship first, mechanism second, dollar amounts only in clear-register product surfaces. And never advertise the self-transfer as "win either way" — that sentence is the licensing effect in copy form.

---

## 6. Uncertainty register

Every claim in this document that could not be firmly grounded, in one place:

| # | Claim | Status |
|---|---|---|
| 1 | Ariely & Wertenbroch's *performance* benefit of self-imposed deadlines | Study 2 failed a 2024 replication ([Hyndman & Bisin](https://papers.ssrn.com/sol3/Delivery.cfm/5053636.pdf?abstractid=5053636&mirid=1&type=2)); the *willingness to self-impose costly commitment* result stands. |
| 2 | Smartphone mere-presence "brain drain" (Ward et al. 2017) | A 2023 [meta-analysis](https://pmc.ncbi.nlm.nih.gov/articles/PMC10525686/) found the pooled effect nonsignificant across replications. Use as "suggestive," never as a member-facing fact. |
| 3 | "23 minutes 15 seconds" interruption-recovery figure | Traces to Gloria Mark's interviews, not a primary published table ([provenance](https://blog.oberien.de/2023/11/05/23-minutes-15-seconds.html)). The [CHI 2008 paper](https://ics.uci.edu/~gmark/chi08-mark.pdf) supports "interruption carries real resumption and stress costs" — use that, not the precise number. |
| 4 | Gneezy-Rustichini daycare effect | Landmark original; later survey-based replications [mixed](https://scholarship.law.ua.edu/cgi/viewcontent.cgi?article=1729&context=fac_working_papers). The crowding-out *mechanism* remains well-supported (JEP 2011). |
| 5 | stickK success rates (78% vs 35%) and anti-charity ranking (~6 pp) | Platform-reported, self-selected, self-reported outcomes. Directional only. |
| 6 | A claimed 2024 RCT showing anti-charity stakes +34% | Found only in blog aggregation; primary source not located. Not relied upon anywhere above. |
| 7 | Transfer-to-own-savings as a behavioral deterrent | **No direct RCT exists.** §3 is built from adjacent evidence (mental accounting, SEED illiquidity, pain of paying, loss framing, earmarking). This is the single most valuable thing Tithe's own retention/consequence-engagement data will eventually establish. |
| 8 | Habituation of the self-transfer sting with repeated firings | Inference from pain-of-paying and hedonic-adaptation literatures; unmeasured. |
| 9 | SEED take-up (~28%) | J-PAL-reported figure; cited from summary, not the QJE table directly. |
| 10 | Marlatt AVE "60% of lapses become relapse within a month" | Appears in treatment-industry sources only; not used above. The AVE mechanism itself is well-established ([overview](https://pmc.ncbi.nlm.nih.gov/articles/PMC6760427/)). |
| 11 | Wellness-as-status statistics (74% "dialed in," spend intentions) | Industry surveys (Fitt Insider, Luxury Society, professional-beauty trade press). Narrative confidence only. |
| 12 | Digital disconnection as class distinction | Young, qualitative, partly trade-press literature. Directionally consistent; no effect sizes. |
| 13 | High-income women × productivity tooling | Academic literature thin; practitioner/clinical sources only. The "over-tracking causes anxiety" point is the best-supported fragment and happens to argue for Tithe's minimal-measurement posture. |
| 14 | Extension of Whillans "buying time" to "buying attention back from feeds" | Argument by analogy, not a finding. |
| 15 | Exercise-as-consequence safety for compulsive-exercise populations | Precautionary reasoning from adjacent clinical literature; no direct studies found. |
| 16 | Gambling-adjacency analysis (§2.6) | Structural/ethical analysis, not a legal opinion. Regulatory questions route to legal counsel. |

---

## Sources

Core cited literature, for the shelf:

- Tversky & Kahneman (1992), *J. Risk and Uncertainty* 5:297–323 — cumulative prospect theory, λ ≈ 2.25. [Meta-analysis: Brown et al.](https://economics.appstate.edu/sites/default/files/loss_aversion_meta-analysis_1.pdf)
- [Ariely & Wertenbroch (2002), *Psychological Science* 13(3)](https://journals.sagepub.com/doi/abs/10.1111/1467-9280.00441) — self-imposed deadlines.
- [Giné, Karlan & Zinman (2010), *AEJ: Applied* 2(4):213–35](https://www.aeaweb.org/articles?id=10.1257/app.2.4.213) — CARES.
- [Volpp et al. (2008), *JAMA* 300(22)](https://www.hbs.edu/ris/download.aspx?name=Volpp+et+al+2008+-+Financial+Incentive-Based+Approaches+for+Weight+Loss.pdf) — deposit contracts, weight.
- [Halpern et al. (2015), *NEJM* 372:2108–17](https://www.nejm.org/doi/full/10.1056/nejmoa1414293) — rewards vs. deposits.
- [Ashraf, Karlan & Yin (2006), *QJE* 121(2), via J-PAL](https://www.povertyactionlab.org/evaluation/commitment-savings-products-philippines) — SEED.
- [John (2020), "When Commitment Fails," *Management Science*](https://economics.yale.edu/sites/default/files/john_when_commitment_fails_march2018.pdf) — welfare-negative commitment take-up.
- [Ericson & Laibson (2019) / NBER w26161](https://www.nber.org/system/files/working_papers/w26161/w26161.pdf) — who chooses commitment.
- [Patel et al. (2016), *Annals of Internal Medicine* 164(6)](https://www.acpjournals.org/doi/10.7326/m15-1635) — loss-framed incentives.
- [Gneezy & Rustichini (2000), *J. Legal Studies* 29(1)](https://www.ius.uzh.ch/dam/jcr:ed3f9a0b-ab68-4cf6-a18c-a480b33c9456/Gneezy%20et%20al%20A%20Fine%20is%20a%20Price.pdf) — a fine is a price.
- [Gneezy, Meier & Rey-Biel (2011), *JEP* 25(4):191–210](https://www.aeaweb.org/articles?id=10.1257%2Fjep.25.4.191) — when incentives (don't) work.
- [Deci, Koestner & Ryan (1999), *Psychological Bulletin* 125(6):627–68](https://home.ubalt.edu/tmitch/642/articles%20syllabus/Deci%20Koestner%20Ryan%20meta%20IM%20psy%20bull%2099.pdf) — undermining effect; [2001 follow-up](https://www.selfdeterminationtheory.org/SDT/documents/2001_DeciKoestnerRyan.pdf).
- [Tangney (1995)](http://www.rpforschools.net/articles/ASP/Tangney%201995%20Constructive%20and%20Destructive%20Aspects%20of%20Shame%20and%20Guilt.pdf); [shame/guilt review](https://pmc.ncbi.nlm.nih.gov/articles/PMC6143989/) — shame vs. guilt.
- [Larimer, Palmer & Marlatt, relapse prevention overview](https://pmc.ncbi.nlm.nih.gov/articles/PMC6760427/) — abstinence violation effect.
- [Gollwitzer & Sheeran (2006), *Advances in Experimental Social Psychology* 38](https://www.researchgate.net/publication/37367696_Implementation_Intentions_and_Goal_Achievement_A_Meta-Analysis_of_Effects_and_Processes) — implementation intentions, d = 0.65.
- [Lally et al. (2010), *EJSP* 40(6):998–1009](https://onlinelibrary.wiley.com/doi/abs/10.1002/ejsp.674) — habit formation, 66 days.
- [Ward, Duke, Gneezy & Bos (2017), *JACR* 2(2):140–54](https://www.journals.uchicago.edu/doi/full/10.1086/691462) — brain drain; [2023 meta-analysis](https://pmc.ncbi.nlm.nih.gov/articles/PMC10525686/).
- [Mark et al. (2008), CHI](https://ics.uci.edu/~gmark/chi08-mark.pdf) — cost of interrupted work.
- Thaler (1985), *Marketing Science* 4(3); [Thaler (1999), *JBDM* 12(3):183–206](https://people.bath.ac.uk/mnsrf/Teaching%202011/Thaler-99.pdf) — mental accounting.
- Prelec & Loewenstein (1998), *Marketing Science* 17(1):4–28 — pain of paying.
- [Soman & Cheema (2011), *JMR* 48(SPL):S14–S22](https://journals.sagepub.com/doi/10.1509/jmkr.48.SPL.S14) — earmarking and partitioning.
- Mullainathan & Shafir (2013), *Scarcity*; [scarcity-theory review](https://link.springer.com/article/10.1007/s11238-021-09802-7) — bandwidth tax.
- [Berger & Ward (2010), *JCR*](https://papers.ssrn.com/sol3/papers.cfm?abstract_id=1242282); [Eckhardt, Belk & Wilson](https://www.researchgate.net/publication/269635436_The_Rise_of_Inconspicuous_Consumption); Han, Nunes & Drèze (2010), *J. Marketing* 74(4) — quiet luxury and brand prominence.
- [Whillans et al. (2017), *PNAS* 114(32):8523–27](https://www.pnas.org/doi/10.1073/pnas.1706541114) — buying time promotes happiness.
- [The Analogue Idyll, ch. 5, Bristol UP](https://bristoluniversitypressdigital.com/edcollchap/book/9781529233728/ch005.xml); [commodified disconnection](https://www.researchgate.net/publication/375101337_Who_cares_about_digital_disconnection_Exploring_commodified_digital_disconnection_discourse_through_a_relational_lens) — disconnection as distinction.
- [Beeminder blog](https://blog.beeminder.com/perverse/); [stickK](https://www.stickk.com/aboutus) — platform mechanics and platform-reported data.
- Eyal, *Hooked* (2014) and *Indistractable* (2019); [critique summary](https://en.wikipedia.org/wiki/Nir_Eyal) — variable-reward model and backlash.

*End of document. No implementation proposals were made; all implications are framing, copy, or tuning of existing surfaces.*
