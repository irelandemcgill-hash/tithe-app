# What Makes a Product Loved Rather Than Merely Used

**Behavioural-science evidence review, applied to a calm iOS attention app with a habits layer**
Prepared 2026-09-15. Web research only; no repo files read, no repo files changed.

---

## How to read this document

Every claim carries a label:

- **[VERIFIED]** — traced to a named study, dataset or the author's own writing, with a URL and a date. Effect sizes and numbers quoted are as reported by the source I reached.
- **[ASSERTED]** — a claim made by a named party (a company blog, a practitioner) that I am quarantining as *their* number, not an independent finding.
- **[INFERRED]** — my reasoning from verified evidence to this product's specific design question. Not itself a finding.
- **[NOT CHECKED]** — I could not reach the primary source and am saying so.

Where a source was behind a paywall or a 403, I say so rather than paraphrasing an abstract I did not read. Three fetches failed this way (Annals of Internal Medicine, the IDB working-paper PDF, PubMed's cookie wall); in each case I report only what I could corroborate from two independent secondary summaries, and label it.

**The product under analysis.** A member sets a *Tithe* — money to their own savings, money to a charity, or a step target — against their own attention, shields apps for a session, and if they end early the Tithe is redirected. A *Worthy Habits* layer asks three questions (what matters, what weighs on you, your pace), proposes four to six small daily habits from a curated library, and lets the member mark them daily "on their word, never verified." Optionally the habits go "in the terms," and the shield holds up to ten minutes past the session end until they are marked.

**Brand law constrains the answer space.** No streaks, badges, celebration, nagging, guilt, exclamation points. Acknowledge the act, never judge the person. Empty states disappear rather than show zeros. Several findings below are in tension with that law; I flag each tension explicitly rather than resolving it silently, because in most cases the law is *closer* to the long-run evidence than the engagement-maximising alternative is — and in two cases (celebration, continuity) the law is costing something real that can be recovered by other means.

---

## 1. Self-determination theory in products

### 1.1 The three needs, and that they predict *enjoyment*, not just use

**[VERIFIED]** Ryan, Rigby and Przybylski (2006), *Motivation and Emotion* 30:347–363, ran four studies on computer-game play and found that in-game autonomy and competence predicted enjoyment, game preference, and pre-to-post changes in well-being — i.e. need satisfaction predicted the *affective* outcome, not merely continued play.
https://selfdeterminationtheory.org/SDT/documents/2006_RyanRigbyPrzybylski_MandE.pdf

**[VERIFIED]** Przybylski, Rigby and Ryan (2010), *Review of General Psychology*, formalised this as a motivational model: autonomy, competence and relatedness each independently predict enjoyment and future play.
https://selfdeterminationtheory.org/SDT/documents/2010_PrzybylskiRigbyRyan_ROGP.pdf

**[INFERRED]** This is the single most important structural point for a "loved not merely used" brief: SDT is one of the few frameworks in which *liking* and *returning* are measured as separate dependent variables. Engagement frameworks (hooks, variable reward) optimise the second and are silent on the first. A product that wants love must instrument enjoyment and volition, not only retention.

### 1.2 Autonomy support beats control in the health domain, where the analogy is closest

**[VERIFIED]** Ng, Ntoumanis, Thøgersen-Ntoumani, Deci, Ryan, Duda and Williams (2012), *Perspectives on Psychological Science* 7(4):325–340, meta-analysed 184 independent datasets in health care and health promotion: practitioner autonomy support predicts need satisfaction, which predicts autonomous motivation, which predicts mental and physical health outcomes. Their summary: behaviour change is more effective and lasting when it is autonomously motivated.
https://selfdeterminationtheory.org/SDT/documents/2012-NgNtoumanis_PPS.pdf

**[VERIFIED]** Ntoumanis et al. (2021), *Health Psychology Review*, meta-analysed SDT-*informed interventions* (not just correlations) in the health domain and found effects on motivation, health behaviour, and physical and psychological health.
https://selfdeterminationtheory.org/wp-content/uploads/2020/05/2020_NtoumanisEtAl_MetaAnalysisHealth.pdf

### 1.3 The controlling-features evidence: rewards undermine intrinsic motivation

**[VERIFIED]** Deci, Koestner and Ryan (1999), *Psychological Bulletin* 125(6):627–668, meta-analysed 128 experiments. Engagement-contingent rewards *d* = −0.40, completion-contingent *d* = −0.36, performance-contingent *d* = −0.28 on free-choice intrinsic motivation. All tangible rewards and all expected rewards undermined it.
https://home.ubalt.edu/tmitch/642/articles%20syllabus/Deci%20Koestner%20Ryan%20meta%20IM%20psy%20bull%2099.pdf

This is the canonical "controlling features raise compliance and lower attachment" result. Note the mechanism precisely: the undermining is on **free-choice persistence measured after the reward is withdrawn** — exactly the measurement a retention dashboard never takes.

### 1.4 The gamification evidence is weaker and more equivocal than either camp claims

**[VERIFIED]** Mekler, Brühlmann, Tuch and Opwis (2017), *Computers in Human Behavior* 71:525–534, tested points, levels and leaderboards individually against a control in an image-annotation task. Game elements **increased performance** (more tags) but did **not** significantly affect competence need satisfaction or intrinsic motivation. Their reading: points, levels and leaderboards by themselves neither make nor break intrinsic motivation in non-game contexts; they act as progress indicators.
https://www.sciencedirect.com/science/article/abs/pii/S0747563215301229

**[VERIFIED]** A 2023 meta-analysis and systematic review in *Educational Technology Research and Development* found gamification enhanced intrinsic motivation and perceptions of autonomy and relatedness but had minimal impact on competence — and specifically that gamified conditions did **not** satisfy competence needs better than non-gamified learning, despite leaderboards and badges being theorised to do so.
https://link.springer.com/article/10.1007/s11423-023-10337-7

**[VERIFIED]** Mekler and colleagues' earlier study design paper frames the live question correctly as *informational vs controlling* presentation of the same game element — the SDT prediction being that the same badge can support or thwart autonomy depending on how it is framed.
https://www.researchgate.net/publication/280826670_Informational_vs_Controlling_Gamification_A_Study_Design

**[INFERRED — important correction to the usual brief]** The honest state of the evidence is *not* "gamification destroys intrinsic motivation." It is: **tangible contingent rewards reliably undermine (1999, strong); game elements as such are motivationally near-neutral and mainly act as progress information (2017, 2023, moderate).** The damage in real products comes from the *contingency and the pressure*, not from the ornament. A calm app that refuses badges is refusing something with a near-zero average effect — the refusal is defensible on brand and coherence grounds but should not be defended as if the literature said badges are harmful. The thing actually worth refusing is contingency: "do this or lose that."

### 1.5 Monitoring and verification carry their own cost

**[VERIFIED]** Dickinson and Villeval, *Does Monitoring Decrease Work Effort?* (IZA DP 1222; later *Games and Economic Behavior*), documents the complementarity between agency and crowding-out: monitoring can reduce effort by crowding out intrinsic motivation, above a threshold of intensity.
https://docs.iza.org/dp1222.pdf

**[VERIFIED]** *Crowding Out Trust: The Adverse Effects of Verification* (Oxford Department of Economics WP 98) finds verification has a negative effect on the behaviour of *honest* individuals, who may punish or seek compensation from those who deprive them of the opportunity to be trusted.
https://ideas.repec.org/p/oxf/wpaper/98.html

**[VERIFIED]** *Punishing liars — how monitoring affects honesty and trust* (PLOS ONE, 2018) finds the monitoring–honesty relation is **non-linear**: moderate monitoring is *less* effective at producing honesty than either very low or very high monitoring.
https://journals.plos.org/plosone/article?id=10.1371%2Fjournal.pone.0205420

**[INFERRED]** These three together are the strongest available defence of "on your word, never verified" — see §5. The app's design sits at the "very low monitoring" end, which the PLOS result says is one of the two effective regions. Half-verification (spot checks, HealthKit cross-checks on *some* habits) would move it into the empirically worst middle.

---

## 2. Streaks specifically

### 2.1 The strongest evidence *for*

**[ASSERTED — Duolingo's own numbers, Anton Yu, 2020-11-19]** Learners who reach a 7-day streak are "2.4 times more likely" to continue the next day. Separating the streak from the daily goal (one lesson extends the streak, rather than hitting the full target) produced +3.3% 14-day retention, +1% DAU, +10.5% in daily learners holding streaks, +19% among new users; a year later "just over half" of daily learners held a 7-day-plus streak, up from about a third.
https://blog.duolingo.com/improving-the-streak/
The 2.4× figure is a **conditional correlation reported by an interested party**, not a causal estimate — people who reach day 7 differ from people who do not. The 3.3% figure is from their own A/B test and is the more credible of the two.

**[VERIFIED — the best independent causal evidence]** Aulagnon, Cristia, Cueto and Malamud (2025), *Economics of Education Review*, randomised ~60,000 Peruvian 4th–6th graders on an online maths platform to messages that (i) highlighted streaks, (ii) gave personalised reminders with positive reinforcement, (iii) gave generic reminders, or control. Streak-highlighting significantly increased platform use versus generic reminders and control, and improved maths achievement for the subsample who sat an endline test. Streaks worked on the **intensive** margin (more use by those already using); personalised reminders worked on the **extensive** margin (getting more people to use at all).
https://www.sciencedirect.com/science/article/abs/pii/S0272775725001013 · working paper: https://doi.org/10.2139/ssrn.4886487

**[VERIFIED]** Silverman and Barasch, "On or Off Track: How (Broken) Streaks Affect Consumer Decisions," *Journal of Consumer Research* 49(6):1095–1117 (online 2022-06-30, issue April 2023). Streaks are defined as behaviours performed consecutively three or more times. **Intact** logged streaks increase subsequent engagement relative to **broken** ones — and this depends on the *visual representation in the log*, independent of actual past performance.
https://academic.oup.com/jcr/article-abstract/49/6/1095/6623414

### 2.2 The strongest evidence *against*

**[VERIFIED]** The same Silverman and Barasch paper is the strongest evidence against, and it is the key citation for this whole brief: the effect is **amplified when the consumer attributes the break to themselves** and **attenuated when the streak can be repaired**. So the mechanism that makes an intact streak motivating is the same mechanism that makes a broken one demotivating, and it runs through *self-blame*. A design that cannot avoid breaks cannot avoid the self-blame.
Plain-language summary from the authors' institution (2023-04-20): https://www.colorado.edu/business/news/2023/04/20/research-streaks-marketing-tech-barasch

**[VERIFIED]** The "what-the-hell effect" is the older, general form: the abstinence-violation / disinhibition effect, first applied to eating by Janet Polivy and C. Peter Herman in the 1970s–80s. Once a self-imposed all-or-nothing rule is broken, the broken rule itself becomes a reason to abandon restraint further; documented beyond dieting in alcohol, smoking and drug use.
https://www.sciencedirect.com/topics/psychology/abstinence-violation · overview: https://en.wikiversity.org/wiki/Motivation_and_emotion/Book/2021/What_the_hell_effect
*(I did not reach Polivy & Herman's original papers; the construct and attribution are corroborated across independent sources, the specific 1970s experiments are [NOT CHECKED].)*

**[VERIFIED — registered, completed, results not yet posted]** The decisive trial for this exact design question has already been run. University of Pennsylvania (with NIA), NCT07220044: *Effects of Streak-Based Versus Tally-Based Feedback on Daily Lesson Completion During a 30-Day Digital Health Challenge.* Randomised, parallel, **n = 7,004**; arms are *Streaks* (consecutive days, "extend your streak") vs *Tally* (cumulative days, "extend your tally"); primary outcome total lessons completed over 30 days. Started 2025-09-23, completed 2026-01-21. **No results posted as of this review.**
https://clinicaltrials.gov/study/NCT07220044
**[INFERRED]** This is worth a calendar reminder. It is a direct, adequately powered test of the exact substitution this product needs (streak → tally), from a credible group, and its result should update the design either way.

**[VERIFIED — qualitative, mixed]** "Look, over there! A streaker!" (2024) is a qualitative study of run-streaking as a behaviour-change technique for habit formation in recreational runners — useful for the lived texture of both the commitment and the cost.
https://pmc.ncbi.nlm.nih.gov/articles/PMC11494719/

**[ASSERTED]** Duolingo's streak-freeze mechanic is widely described as having *increased* retention by reducing streak anxiety while retaining the loss-aversion core; practitioner accounts report experiments raising the freeze allowance from one to two or three improving DAU retention and return rates. I could not find Duolingo's own post documenting the freeze experiment; the streak-freeze numbers circulating are second-hand.
https://www.strivecloud.io/duolingo-gamification-explained

### 2.3 The practitioner positions

**[VERIFIED]** James Clear, *Atomic Habits* ch. 16 ("How to recover quickly when your habits break down"): "Missing once is an accident. Missing twice is the start of a new habit," hence the rule *never miss twice*. Clear's parallel essay framing: "One mistake is just an outlier. Two mistakes is the beginning of a pattern."
https://jamesclear.com/atomic-habits-summary
Note the structure: Clear's rule is explicitly a **streak-repair doctrine**, not a streak doctrine. It exists to defuse the what-the-hell effect. It is closer to this app's brand law than to Duolingo's.

**[VERIFIED]** BJ Fogg's position is that habits are created by **emotion**, not repetition — "Emotions create habits. Not repetition. Not frequency." (see §4.2). Consecutive-day counting is therefore not load-bearing in his model at all.
https://ideas.ted.com/how-you-can-use-the-power-of-celebration-to-make-new-habits-stick/ (2020-01-06, by BJ Fogg)

### 2.4 What a non-streak continuity device looks like

**[INFERRED, grounded in §2.1–2.3 and §4.3]** The evidence separates two things streaks bundle: **(a) a visible record of accumulated action**, which motivates, and **(b) a fragile consecutive-day constraint whose breakage causes self-blame**, which demotivates. Everything useful is in (a):

- **Tally / cumulative count** ("47 days reclaimed," not "47 days in a row"). This is literally the comparison arm of NCT07220044. It is monotone — it can never break — so the what-the-hell trigger has no surface to act on.
- **Tenure / membership date** ("with Tithe since March"). Monotone, identity-flavoured, and indifferent to any individual day. Pairs with §7's membership language.
- **Calendar or grid without chains.** Silverman and Barasch's finding is that the *visual representation in the log* drives the effect. A 12-week grid of marked days shows density and accumulation without drawing a chain whose links can be seen to be missing. Do not colour-code misses; absence should read as absence, not as a wound — which is the same principle as the brand law's "empty modules disappear."
- **Recent-window density instead of lifetime perfection** ("11 of the last 14"). Self-repairing by construction: a miss ages out of the window on its own, which is the "streak can be repaired" attenuation that Silverman and Barasch measured.
- **Best-ever as a floor, not a target.** Reporting a personal high without implying it must be beaten keeps the record informational rather than contingent (the informational/controlling distinction from §1.4).

Two things to avoid, both evidence-backed: never show *days since you last missed* (that is a streak wearing a disguise, with the break built into the label), and never notify about the record (that converts information into pressure — §6.3).

---

## 3. Loss aversion and commitment devices

### 3.1 Commitment contracts with money work — modestly, and durably

**[VERIFIED]** Giné, Karlan and Zinman (2010), "Put Your Money Where Your Butt Is: A Commitment Contract for Smoking Cessation," *American Economic Journal: Applied Economics* 2(4):213–235. Smokers deposited into a CARES account for six months and took a urine test; pass and the money returns, fail and it is forfeited to charity. **Take-up 11%.** Those randomly offered CARES were **3 percentage points more likely to pass the 6-month test** than control, and the effect persisted in **surprise tests at 12 months**.
https://www.aeaweb.org/articles?id=10.1257%2Fapp.2.4.213 · working paper PDF: https://poverty-action.org/sites/default/files/publications/put_your_money_where_your_butt_is.pdf
Read those two numbers together: **low take-up, real and durable effect among takers.** That is the signature of a commitment device — it is a minority product that works, not a majority product that works a little.

**[VERIFIED]** Royer, Stehr and Sydnor, *Incentives, Commitments and Habit Formation in Exercise* (NBER WP 18580). Incentives alone produced only ~0.14 extra gym visits per week; incentives **plus** a commitment device produced persistent elevated attendance long after payments stopped.
https://www.nber.org/system/files/working_papers/w18580/w18580.pdf
**[INFERRED]** The commitment structure, not the money size, is what persists. This matters for a product whose Tithe amounts are likely small.

**[VERIFIED — via two independent secondary summaries; the Annals full text returned HTTP 403 to me]** Patel, Asch, Volpp et al. (2016), "Framing Financial Incentives to Increase Physical Activity Among Overweight and Obese Adults," *Annals of Internal Medicine* 164(6):385–394 (published 2016-02-16). Mean proportion of participant-days achieving the step goal: control 0.30, gain-incentive 0.35, lottery 0.36, **loss-incentive 0.45**; only the loss arm differed significantly from control (adjusted difference 0.16, *P* = 0.001), and the adjusted difference in mean daily steps was **not** significant.
https://www.acpjournals.org/doi/10.7326/m15-1635 · https://pubmed.ncbi.nlm.nih.gov/26881417/
Two cautions the headline usually drops, both of which I verified from the reported figures: the effect is on *goal-day proportion*, not on *steps*; and the design is a loss frame over money the participant had been **given**, not money they had earned.

### 3.2 Where the forfeited money goes

**[VERIFIED]** "Association Between Monetary Deposits and Weight Loss in Online Commitment Contracts" (stickK data, 2016; PMC5316505). Weight change per week: **anti-charity −0.33%, charity −0.28%, friend −0.25%**, all greater than non-incentivised contracts.
https://pmc.ncbi.nlm.nih.gov/articles/PMC5316505/
The ordering is as behavioural theory predicts (aversiveness ranks anti-charity > charity > friend > none), but note the **spread is small** — anti-charity beats charity by 0.05 percentage points of body weight per week. The destination matters far less than the existence of the stake.

**[VERIFIED]** "Choosing more aggressive commitment contracts for others than for the self," *Judgment and Decision Making*. People select harsher commitment contracts for others than they accept for themselves, and anti-charity contracts are seen as both more effective **and less morally appropriate**.
https://www.cambridge.org/core/journals/judgment-and-decision-making/article/choosing-more-aggressive-commitment-contracts-for-others-than-for-the-self/C3F10EAADD79CA9212F03FA2924A6FDF
**[INFERRED]** This is a direct warning against a product designing the stake it thinks users *should* have. The efficacy-maximising stake is the one users rate as least morally appropriate — which is precisely the stake that generates resentment toward whoever imposed it.

### 3.3 Self-transfer specifically — the app's default

**[VERIFIED]** Ashraf, Karlan and Yin (2006), "Tying Odysseus to the Mast: Evidence from a Commitment Savings Product in the Philippines," *Quarterly Journal of Economics*. The SEED account let clients voluntarily restrict access to their **own** savings toward a self-chosen goal date or amount. Take-up **28.4%** (202 of 710 offered). After 12 months, treatment balances were **~80% higher** than control. Over ~2.5 years the effect decayed to ~33% and was no longer statistically significant. Side effect: more household decision-making power for women.
https://navaashraf.com/wp-content/uploads/2016/07/tyingodysseus_qje.pdf

**[INFERRED — the key applied conclusion of this section]** The self-transfer framing has the **best take-up-to-effect ratio in the literature I could reach**: 28.4% take-up (SEED, money to yourself) versus 11% (CARES, money forfeited to charity), with a large first-year effect. Self-transfer is not the *most aversive* option — it is the most *acceptable* one, and acceptability is what governs whether anyone opts in at all. For a product whose deciding constraint is voluntary adoption by people who must also not resent it, redirect-to-own-savings is the correct default and the evidence supports making it the default rather than an option. Note honestly what it costs: a redirect to your own savings is barely a loss at all in economic terms, so its power is symbolic and attentional rather than aversive, and the SEED decay curve suggests the effect fades without renewal.

### 3.4 Resentment vs pride — how members feel about the product

**[VERIFIED — the operator's own account, and the most candid source here]** Beeminder, "Paying Is Not Punishment" (2022-02-09, by dreev). They frame a derailment as a *price*, not a *failure* — "continue to do whatever you feel like doing, factoring in those prices." They acknowledge openly that **some users prefer to read derailments as punishment and lose motivation when a charge feels unfair**, that they have **no quantitative evidence** for their framing, and that anecdotally the non-punitive mindset "tends to correlate with greater user-awesomeness," though "sometimes it's the opposite."
https://blog.beeminder.com/depunish/

**[VERIFIED — community sentiment, treat as testimony not data]** Beeminder's own forum carries both the enthusiasm and the resentment, including threads titled to the effect that Beeminder is not in the business of helping users, alongside positive reviews of Forfeit ("complete your habits or lose money") as a gentler commitment device.
https://forum.beeminder.com/t/it-seems-to-me-like-beeminder-is-not-in-the-business-of-helping-users/12349 · https://forum.beeminder.com/t/review-forfeit-is-the-yoda-of-commitment-device-apps/11021 · Beeminder's own catalogue of reactions: https://blog.beeminder.com/reactions/

**[INFERRED]** The pattern across §3.1–3.4: the money *works*, and the **framing of the money determines whether the working is experienced as pride or as extortion**. The three framings that preserve pride are (a) the stake is self-chosen and self-directed, (b) the charge is a *price the member set*, never a *penalty the product levied*, and (c) the product never profits from the charge. The app's redirect-to-own-savings default satisfies all three more cleanly than any incumbent. The single highest-risk copy surface in the product is therefore the redirect moment: "Your Tithe went to your savings" (a transfer that happened, stated) versus anything that reads as "you lost."

---

## 4. Identity-based habits, the IKEA effect, and endowed progress

### 4.1 Identity framing

**[VERIFIED — as the author's own position, not as an experiment]** James Clear: "Every action you take is a vote for the type of person you wish to become. No single instance will transform your beliefs, but as the votes build up, so does the evidence of your new identity." The two-step is: decide the type of person, then prove it with small wins.
https://jamesclear.com/atomic-habits-summary
This is a well-constructed framing with **no controlled trial behind it that I found**. Its academic cousins are self-affirmation (§8.2) and self-brand integration (§7.1), both of which *are* evidenced. Treat identity framing as strongly theory-consistent and empirically indirect.

### 4.2 Fogg, celebration, and what the brand law actually forbids

**[VERIFIED — Fogg's own account, 2020-01-06]** Fogg's claim: "Emotions create habits. Not repetition. Not frequency." He names the target feeling **Shine** and prescribes celebration immediately after the behaviour as the wiring mechanism. His evidence in this piece is **autobiographical** (flossing one tooth, saying "Victory!" in the mirror) plus his programme's scale (his work is elsewhere described as drawing on 20 years of research and 40,000+ people).
https://ideas.ted.com/how-you-can-use-the-power-of-celebration-to-make-new-habits-stick/

**[VERIFIED — and this is the load-bearing detail for this product]** Fogg states explicitly that celebration **"does not have to be something you say out loud or even physically express."** Internal acknowledgement — thinking "good job," visualising success — counts equally.

**[INFERRED]** The brand law bans *the product celebrating the member*. Fogg's mechanism requires *the member feeling successful*. These are not the same thing, and the second survives the first intact. The restrained alternative the evidence permits:

- **The product states the act, accurately and immediately, and then stops.** "Marked." "7,000 of 10,000 steps delivered." The timing (immediate) is Fogg's actual requirement; the volume is not.
- **Let the interface do the celebrating in a register that is not speech.** A haptic tick, a settle of the type, a mark that lands. Amber Case's principle 5 — "technology can communicate, but doesn't need to speak" (§6.1) — is the exact permission slip here.
- **Never withhold acknowledgement to seem calm.** Silence after an act is not restraint, it is absence of feedback, and Fogg's model says that absence is where habits fail to form. Calm means *quiet acknowledgement*, not *no acknowledgement*.
- The dopamine/reward-prediction-error mechanism popularly attached to Fogg's celebration is **[NOT CHECKED]** — I did not find a primary neuroscience citation for it in his own writing.

### 4.3 The IKEA effect and endowed progress

**[VERIFIED]** Norton, Mochon and Ariely (2012), "The IKEA Effect: When Labor Leads to Love," *Journal of Consumer Psychology* 22(3):453–460. Four studies (IKEA boxes, origami, Lego): self-assembly raises valuation; participants valued their amateur creations near expert levels and expected others to agree. **Boundary condition: the effect requires successful completion** — it disappeared when participants destroyed their creations or failed to finish.
https://myscp.onlinelibrary.wiley.com/doi/abs/10.1016/j.jcps.2011.08.002

**[INFERRED]** Two direct consequences for the Worthy Habits layer. First, a habit the member **edited or wrote** should be valued above one that arrived from the library untouched — so the library should propose, and the member should be invited to change the wording, not merely accept. Second, the completion boundary means the **first day must end in a completed mark**: an onboarding that proposes six habits and ends without a single one marked has built the IKEA box and left it unassembled, which the study says yields no attachment premium at all.

**[VERIFIED]** Nunes and Drèze (2006), *Journal of Consumer Research* — the endowed-progress car-wash field experiment. 300 loyalty cards: an 8-stamp card requiring 8 washes versus a 10-stamp card with 2 pre-filled, requiring the same 8 washes. Completion over nine months: **19% vs 34%.**
Widely reported; see https://www.coglode.com/nuggets/endowed-progress-effect
*(Primary JCR article [NOT CHECKED]; the design and both percentages are consistent across multiple independent secondary sources.)*

**[VERIFIED]** Kivetz, Urminsky and Zheng (2006), "The Goal-Gradient Hypothesis Resurrected," *Journal of Marketing Research* 43(1):39–58. Café customers bought coffee more frequently as they neared a free one; web raters rated more and quit sessions less near the threshold; **illusory progress induced acceleration**; and engagement **dropped after the first reward** before re-accelerating toward the second (the post-reward reset).
https://home.uchicago.edu/ourminsky/Goal-Gradient_Illusionary_Goal_Progress.pdf

**[INFERRED — with a brand-law caution]** Endowed progress is genuinely available to this product without gamification: the three onboarding answers *are* progress and can be reflected as such ("you have already named what matters — three of five set up"). But the goal-gradient literature comes with the post-reward reset attached, and the car-wash effect is at heart a manufactured-obligation mechanic. A calm product should take the *head-start framing* (you have already begun) and refuse the *threshold* (N more to unlock) — the second is what creates the cliff.

---

## 5. Attested, unverified self-report

### 5.1 Does self-report tracking *work*?

**[VERIFIED]** Michie, Abraham, Whittington, McAteer and Gupta (2009), "Effective Techniques in Healthy Eating and Physical Activity Interventions: A Meta-Regression," *Health Psychology* 28(6):690–701. Interventions including **self-monitoring plus at least one other control-theory self-regulatory technique** (goal setting, feedback, review of goals, action planning) were significantly more effective than interventions without them, for both physical activity and healthy eating.
https://pubmed.ncbi.nlm.nih.gov/19916637/ · review record: https://www.ncbi.nlm.nih.gov/books/NBK77075/
This is the strongest single citation for the habits layer existing at all: **marking it counts, even unverified** — and it counts *more* when paired with the member's own goal and a review moment, both of which the app already has in the Tithe and the session.

**[VERIFIED]** Self-monitoring produces **reactivity** — the act of recording changes the recorded behaviour, typically in the direction of the goal — though accuracy degrades under concurrent task load and reactivity is not universal.
https://www.sciencedirect.com/science/article/abs/pii/S0005789475801882 · https://www.sciencedirect.com/topics/psychology/self-monitoring

### 5.2 Does it drift?

**[VERIFIED]** Yes, measurably, and in the flattering direction. Self-reported physical activity is systematically over-reported against accelerometry: in one young-adult study MVPA was 3.2 h/wk by accelerometer, 2.2 by one-week recall, and **13.7 by one-year recall**; another found overestimation averaging **42 min/day of moderate and 39 min/day of vigorous activity**, with sedentary time under-reported by 122 min/day. Social desirability is an established contributor, and **more active people over-report more**.
https://www.ncbi.nlm.nih.gov/pmc/articles/PMC3521871/ · https://www.ncbi.nlm.nih.gov/pmc/articles/PMC4889825/ · https://journals.plos.org/plosone/article?id=10.1371%2Fjournal.pone.0099636

**[INFERRED — the design conclusion]** Drift is real and is a function of **recall distance**, not of dishonesty: the one-week recall in that study was *more* accurate than the objective measure was generous, while the one-year recall was off by 4×. A daily same-day mark is at the accurate end of that curve. The design implication is therefore **not** to add verification; it is to keep the marking window short and same-day, never to let a member retro-fill a week, and never to display a self-reported number in a context that implies audited precision (no decimal points, no "verified" language, no leaderboards against other members' self-reports).

### 5.3 Does "on your word" feel respectful — and does trust earn anything back?

**[VERIFIED]** Verification has a cost paid by the honest: *Crowding Out Trust: The Adverse Effects of Verification* finds verification negatively affects honest individuals' behaviour, who may punish those who deprive them of the chance to be trusted.
https://ideas.repec.org/p/oxf/wpaper/98.html

**[VERIFIED]** The monitoring–honesty relation is non-linear; **moderate monitoring is less effective than very low or very high** (PLOS ONE 2018).
https://journals.plos.org/plosone/article?id=10.1371%2Fjournal.pone.0205420

**[VERIFIED — but genuinely contested]** Whether being trusted makes people trustworthier is **not settled**. Trust-game evidence is described in the literature as "surprisingly inconclusive," with one-shot studies finding trust does *not* beget trustworthiness and others finding that it does.
https://eric.ed.gov/?id=EJ890017 · https://www.researchgate.net/publication/347838622_Trust_Does_Beget_Trustworthiness_and_Also_Begets_Trust_in_Others

**[INFERRED]** The defensible version of the claim, and the one I would put in front of the founder: *"on your word, never verified" is well supported as a way to avoid a known harm (crowding out the honest, and sitting in the least-effective middle of the monitoring curve), and is not well supported as a way to actively produce honesty.* Do not claim the second. The honest framing is: the app does not check because checking would cost more than it buys, and because the member is the one the record is for. Also note §3 interacts here: because habits can sit "in the terms" with a shield consequence, an unverified mark carries a real incentive to mis-mark — which is exactly the case where I would keep the stake attached to the *session*, and the *habit mark* purely attested, rather than letting an unverified self-report gate money.

---

## 6. Calm technology and quiet products

### 6.1 The principles, from the source

**[VERIFIED]** "Calm technology" was coined in 1995 by Mark Weiser and John Seely Brown at PARC: technology "that informs but doesn't demand our focus or attention," residing mainly in the periphery.
https://en.wikipedia.org/wiki/Calm_technology

**[VERIFIED]** Amber Case (2015) turned it into design principles (full list as published on her site):
1. Technology should require the smallest possible amount of attention
2. Technology should inform and create calm
3. Technology should make use of the periphery
4. Technology should amplify the best of technology and the best of humanity
5. Technology can communicate, but doesn't need to speak
6. Technology should work even when it fails
7. The right amount of technology is the minimum needed to solve the problem
8. Technology should respect social norms
https://www.caseorganic.com/post/principles-of-calm-technology · book: *Calm Technology: Principles and Patterns for Non-Intrusive Design*, O'Reilly, 2015 · https://www.oreilly.com/content/principles-calm-technology-we-are-not-bad-at-technology-technology-is-bad-at-us/

**[INFERRED]** Principle 6 ("work even when it fails") is the one most often skipped and is directly relevant here: what does the shield do when Family Controls misbehaves, when the countdown restores from a stale `startedAt`, when a habit mark is made offline? A calm product's failure modes must also be calm — which, in brand-law terms, means a degraded state is *stated plainly and without alarm*, never as an error the member seems to have caused.

### 6.2 What actually reduces versus increases phone anxiety

**[VERIFIED — the single best-designed study for notification cadence]** Fitz, Kushlev, Jagannathan, Lewis, Paliwal and Ariely (2019), "Batching smartphone notifications can improve well-being," *Computers in Human Behavior*. Randomised field experiment, **n = 237**. Notifications batched **three times a day** produced greater attentiveness, productivity, mood and sense of phone control versus normal delivery. **Hourly batching did little.** Switching notifications **off entirely produced more anxiety and more FoMO.** Phone-related stress fell; general anxiety did not.
https://www.sciencedirect.com/science/article/abs/pii/S0747563219302596 · full text PDF: https://static1.squarespace.com/static/57a40c19414fb54f51f8095f/t/614a55faa7b89e25f4e48ad1/1632261627146/2019+Fitz+Batching.pdf

**[INFERRED — non-obvious and directly applicable]** "Off" is not the calm extreme; it is its own anxiety. An attention app that shields apps entirely is, for the duration, running the "off" condition that this study found *worse* than batching. Two mitigations follow from the finding rather than from taste: (a) the session should make its own boundedness legible at a glance — a countdown from persisted `startedAt` is precisely the periphery-resident reassurance Case's principle 3 describes, and it is doing anxiolytic work, not decorative work; (b) an escape valve that does not punish (the Tithe redirect *is* the escape valve, priced rather than forbidden — see §3.4) is what separates this from the anxiety-inducing "never" condition.

**[VERIFIED]** Dekker and Baumgartner (2024), "Is life brighter when your phone is not? The efficacy of a grayscale smartphone intervention addressing digital well-being," *Mobile Media & Communication* (SAGE). Grayscale cut daily screen time by ~20 minutes but **left the number of unlocks unchanged** — the checking habit survived the intervention untouched.
https://journals.sagepub.com/doi/10.1177/20501579231212062

**[VERIFIED]** Lyngs, Lukoff, Slovák, Binns, Slack, Inzlicht, Van Kleek and Shadbolt (2019), "Self-Control in Cyberspace: Applying Dual Systems Theory to a Review of Digital Self-Control Tools," CHI '19. Analysed **367** apps and browser extensions; the four recurring functionalities are **blocking distractions, self-tracking, goal advancement, and reward/punishment**. Their reading: users appreciate support that is not coercive but also cannot be trivially ignored or overridden.
https://dl.acm.org/doi/10.1145/3290605.3300361 · open text: https://arxiv.org/pdf/1902.00157

**[INFERRED]** That last sentence is close to a design brief for the shield-plus-priced-exit architecture, and the 367-tool census says this product's differentiation cannot be the block itself — three of the four functionalities are commodity. The differentiation is the fourth, where everyone else does punishment and this product does a priced, self-directed transfer.

### 6.3 Nagging

**[ASSERTED — practitioner and secondary sources; I found no single clean RCT]** The reactance account of digital-wellbeing tools — restrictions increasing the appeal of the restricted behaviour, timer overrides, guilt reports fragmenting attention and producing shame even for purposeful use — is widely reported but the sources I reached are secondary.
https://theconversation.com/when-mental-health-apps-become-worry-engines-how-digital-care-can-hijack-our-anxieties · https://www.ncbi.nlm.nih.gov/pmc/articles/PMC12310694/
Label this **[NOT CHECKED]** as a quantified effect. What *is* verified is the adjacent evidence that supports the same conclusion by a different route: rewards-contingency undermining (§1.3), verification crowding out honest behaviour (§1.5), and hourly notifications adding nothing over control (§6.2).

---

## 7. Pride and ownership in software

### 7.1 What "it feels like me" means, measured

**[VERIFIED]** Batra, Ahuvia and Bagozzi (2012), "Brand Love," *Journal of Marketing* 76(2):1–16. Grounded-theory work identifying seven elements of brand love: **self–brand integration**, passion-driven behaviours, positive emotional connection, long-term relationship, positive overall attitude valence, attitude certainty/confidence, and **anticipated separation distress**. Self–brand integration is the dominant dimension — loved brands express existing identity and enact desired identity.
https://journals.sagepub.com/doi/10.1509/jm.09.0339 · full text: https://thethingswelove.com/academic-papers/Ahuvia-Brand-Love-JM-2012.pdf

**[INFERRED]** "Anticipated separation distress" is the operational definition of love that a product team can actually design toward, and it is the metric this app is unusually well placed to earn: a member who has named what matters to them, written their own habits, and accumulated a record of attested days has an asset in the product that is *about them*. Retention questions should ask "would you mind losing this?" rather than "are you satisfied?".

### 7.2 Craft signals

**[VERIFIED]** The aesthetic-usability effect: Kurosu and Kashimura (1995, Hitachi Design Center) tested 26 ATM interface variants with 252 participants and found the correlation between rated aesthetic appeal and *perceived* ease of use exceeded that between appeal and *actual* ease of use. Tractinsky, Katz and Ikar (2000) replicated across cultures and found the beauty–usability correlation **strengthened after participants had used the system**.
https://www.nngroup.com/articles/aesthetic-usability-effect/ · https://www.semanticscholar.org/paper/536a5136eaf69bea96ba015d0a36b327c16909af
*(Primary 1995 and 2000 papers [NOT CHECKED] directly; design and findings corroborated across independent sources.)*

**[VERIFIED — the counterweight]** Tuch, Roth, Hornbæk, Opwis and Bargas-Avila (2012), "Is beautiful really usable?", *Computers in Human Behavior* — the relation between aesthetics, usability and affect is weaker and more conditional than the popular version of the effect implies.
https://cpb-us-e1.wpmucdn.com/wp.wwu.edu/dist/8/2868/files/2018/04/Tuch-et-al-2012-Is-Beautiful-Usable-2don1em.pdf

**[INFERRED]** Craft buys *perceived* competence and forgiveness, not actual usability — which is exactly what a product whose core promise is restraint needs, because restraint reads as absence unless the execution reads as deliberate. Typography with a real hierarchy (hero figures at 60–76pt against 17pt body), motion held to 140–420ms ease-out with no springs, and copy that never exclaims are all legible as *decisions*. The evidence does not say they make the app easier; it says they make it read as made by someone who cared, and that reading transfers to trust.

### 7.3 The peak–end rule, applied to a session

**[VERIFIED]** Kahneman and Fredrickson's peak–end rule with duration neglect: retrospective evaluation of an episode tracks the most intense moment and the final moment, and is nearly insensitive to duration. The canonical demonstration is Kahneman, Fredrickson, Schreiber and Redelmeier (1993), "When More Pain Is Preferred to Less: Adding a Better End" — participants preferred to repeat a *longer* cold-water trial that ended slightly warmer.
https://en.wikipedia.org/wiki/Peak%E2%80%93end_rule · https://www.behavioraleconomics.com/resources/mini-encyclopedia-of-be/peak-end-rule/
**[VERIFIED]** A 2022 *OBHDP* meta-analysis of the peak–end rule and duration neglect exists and should be read before leaning hard on the effect — the phenomenon is real but the moderators matter.
https://www.sciencedirect.com/science/article/abs/pii/S0749597822000334

**[INFERRED]** For this product the applied reading is blunt: **a 90-minute session and a 25-minute session will be remembered almost identically; what differs is how each ended.** That makes the end-of-session screen the highest-leverage surface in the app, and it makes the *early end* screen the highest-risk one — because for a member who ends early, that screen *is* the remembered session. The peak–end rule says a calm, non-judging redirect screen does not merely avoid harm, it rewrites the memory of the whole session. It also argues against the ten-minute habit-marking hold being the last thing a member experiences: whatever holds the shield past the end must not be the final emotional note.

### 7.4 First run and the "aha"

**[ASSERTED — practitioner literature only; no peer-reviewed source found]** Activation frameworks hold that users who reach a defined first-value moment early retain markedly better, with benchmarks like 30–40% reaching the aha within 7 days for B2B, and case figures such as Slack's "2,000 messages sent." These are vendor and consultancy claims.
https://www.intercom.com/blog/understanding-your-aha-moments-and-putting-them-to-work/ · https://userpilot.com/blog/aha-moment/
**[INFERRED]** The underlying idea is nonetheless supported from an independent direction by the IKEA effect's completion boundary (§4.3): value accrues only to labour that *finished*. The first run's job is therefore to end in one completed thing — one session run, or one habit marked — not in a fully configured account.

---

## 8. Values-based onboarding quizzes

### 8.1 Does eliciting values increase follow-through?

**[VERIFIED — the strongest effect in this entire document]** Gollwitzer and Sheeran (2006), "Implementation Intentions and Goal Achievement: A Meta-Analysis of Effects and Processes," *Advances in Experimental Social Psychology* 38:69–119. **94 independent tests, d = 0.65** on goal attainment. Implementation intentions specify the when, where and how in advance — "if situation Y, then I will do X" — and were effective at initiating goal striving, shielding ongoing pursuit, disengaging from failing courses, and conserving capacity.
https://www.socmot.uni-konstanz.de/publications/implementation-intentions-and-goal-achievement-meta-analysis-effects-and-processes · Gollwitzer chapter PDF: https://cancercontrol.cancer.gov/sites/default/files/2020-06/goal_intent_attain.pdf

**[INFERRED — and this is the single most actionable finding in the brief]** *Values* elicitation is the weaker intervention; **if-then specification is the strong one, and this app's onboarding asks for values but not for the if-then.** The third question ("your pace") is adjacent but is a frequency, not a cue. A habit stored as "after I make coffee, I will…" rather than "daily: …" is the difference between the d = 0.65 literature and ordinary goal-setting. This can be done entirely within brand law — it is a phrasing of the habit string, not a new mechanic, and it strengthens the IKEA effect (§4.3) because the member supplies the cue from their own day.

**[VERIFIED]** Self-affirmation (writing about core personal values) has real but **modest** effects. A meta-analysis pooling **129 independent tests across 67 studies, N > 17,700** found significant if modest improvements in self-perception, general and social well-being, and reduced anxiety and negative mood; effects in educational settings are small.
https://www.apa.org/pubs/journals/releases/amp-amp0001591.pdf · https://www.ncbi.nlm.nih.gov/pmc/articles/PMC10779329/

**[VERIFIED]** Cohen and Sherman (2014), "The Psychology of Change: Self-Affirmation and Social Psychological Intervention," *Annual Review of Psychology*. Mechanism: affirmation counters the narrowing of attention onto a threatened part of the self; it works best **for people under threat**, and it is not simple self-esteem boosting.
https://pubmed.ncbi.nlm.nih.gov/24405362/ · https://labs.psych.ucsb.edu/sherman/david/sites/labs.psych.ucsb.edu.sherman.david/files/pubs/sherman.lokande.muller.cohen_.2021.sa_.pdf

**[INFERRED]** The app's second question — "what weighs on you" — is a threat elicitation, and the affirmation literature says a threat named *next to* a value is the configuration where affirmation actually does work. That ordering (what matters → what weighs → your pace) is therefore evidence-consistent as written. The risk is the opposite one: a threat elicited and then left un-affirmed is the worst of both, so whatever the member names as weighing on them must be visibly answered by the habits that follow.

**[VERIFIED — but weak]** The Personal Values Card Sort is standard in motivational interviewing and is used in trials (e.g. MI Values for paediatric obesity), but the literature itself notes that relatively little is known about the content or mechanism of client responses to the task.
https://www.ncbi.nlm.nih.gov/pmc/articles/PMC3148306/ · https://pmc.ncbi.nlm.nih.gov/articles/PMC11390316/
Do not claim values elicitation is evidenced to the standard implementation intentions are. It is not.

### 8.2 Self-set goals

**[VERIFIED]** Locke and Latham's goal-setting theory holds that goals are effective from all three sources — assigned, jointly set, and self-set — with specificity, difficulty and feedback doing the work; self-set and participatory goals additionally carry commitment and autonomy benefits, and goal effects depend on commitment.
https://www-2.rotman.utoronto.ca/facbios/file/09%20-%20Locke%20&%20Latham%202002%20AP.pdf · https://home.ubalt.edu/tmitch/642/articles%20syllabus/locke%20latham%20new%20dir%20gs%20curr%20dir%20psy%20sci%202006.pdf

**[INFERRED]** A curated library that *proposes* and lets the member *edit and choose* is the joint-setting condition — better than assignment on commitment, better than a blank text field on specificity (a blank field reliably yields vague goals, which the theory says are the weak kind). The library's job is to supply specificity; the member's edit supplies ownership.

### 8.3 How many questions, and the seven-option multi-select risk

**[VERIFIED]** Iyengar and Lepper (2000), "When Choice is Demotivating: Can One Desire Too Much of a Good Thing?", *Journal of Personality and Social Psychology* — the jam study: 6 jams → 30% purchase, 24 jams → 3%.

**[VERIFIED — the essential correction]** Scheibehenne, Greifeneder and Todd (2010), *Journal of Consumer Research*, meta-analysed 50 experiments and found the **mean choice-overload effect near zero**. Chernev, Böckenholt and Goodman (2015), *Journal of Consumer Psychology*, recast it as strongly moderated: overload appears when options are **comparable and hard to differentiate**, when **stakes feel high**, when the chooser **lacks expertise or a clear preference**, and when the **choice set is large**.
https://chernev.com/wp-content/uploads/2017/02/ChoiceOverload_JCP_2015.pdf

**[INFERRED — the direct answer to the question asked]** A **seven-option multi-select is not a choice-overload risk** by the moderator profile: seven is small, the options are values (highly differentiated, and the member has a pre-existing preference), and multi-select removes the trade-off that drives overload in the first place — nobody has to give anything up. The meta-analytic mean effect is near zero and none of Chernev's four amplifiers are present. The real risks in this onboarding are different ones: **(a)** the *output* set — four to six proposed habits is fine, but a library browse of dozens would hit the amplifiers squarely (comparable options, no clear preference, and now a real trade-off); **(b)** length — the evidence base gives no optimal question count, but three questions is defensible as the minimum that supplies a value, a threat and a pace, which is exactly what §8.1's mechanisms require, and each added question costs completion with no evidenced motivational return. **[NOT CHECKED]:** I found no study establishing an optimal number of onboarding questions; anyone who cites one is citing a benchmark, not a finding.

---

## Ten design principles, ranked by strength of evidence

Ranked by the quality and directness of the supporting evidence, strongest first. Each is one sentence; each carries its strongest citation.

1. **Ask for the cue, not just the value — store every habit as "after X, I will Y."**
 *[VERIFIED]* Gollwitzer & Sheeran 2006, 94 tests, d = 0.65 — the largest, best-replicated effect in this review. https://www.socmot.uni-konstanz.de/publications/implementation-intentions-and-goal-achievement-meta-analysis-effects-and-processes

2. **Never make anything contingent on anything — no reward that can be withheld, no status that can be lost.**
 *[VERIFIED]* Deci, Koestner & Ryan 1999, 128 experiments, contingent rewards undermine free-choice motivation at d = −0.28 to −0.40. https://home.ubalt.edu/tmitch/642/articles%20syllabus/Deci%20Koestner%20Ryan%20meta%20IM%20psy%20bull%2099.pdf

3. **Replace the streak with a tally, and never display a count that can break.**
 *[VERIFIED]* Silverman & Barasch, JCR 49(6), 2023: the motivating effect of an intact logged streak and the demotivating effect of a broken one are the same mechanism, running through self-blame, and it is driven by the log's visual form rather than by actual behaviour. https://academic.oup.com/jcr/article-abstract/49/6/1095/6623414

4. **Keep the Tithe's default a transfer to the member's own savings — acceptability, not aversiveness, is what governs adoption.**
 *[VERIFIED]* Ashraf, Karlan & Yin (QJE): self-directed commitment savings took up at 28.4% with ~80% higher balances at 12 months, against 11% take-up for forfeit-to-charity in Giné, Karlan & Zinman (AEJ:Applied 2010). https://navaashraf.com/wp-content/uploads/2016/07/tyingodysseus_qje.pdf

5. **Design the end of the session, and above all the early-end screen, as the thing the member will remember — duration barely registers.**
 *[VERIFIED]* Kahneman & Fredrickson's peak–end rule with duration neglect; Kahneman, Fredrickson, Schreiber & Redelmeier 1993. https://www.behavioraleconomics.com/resources/mini-encyclopedia-of-be/peak-end-rule/

6. **Do not verify, and do not half-verify — spot-checking is the empirically worst position, while trusting fully is one of the two effective ones.**
 *[VERIFIED]* PLOS ONE 2018, the non-linear monitoring–honesty relation; Oxford WP 98 on verification crowding out honest behaviour. https://journals.plos.org/plosone/article?id=10.1371%2Fjournal.pone.0205420

7. **Acknowledge every act immediately and quietly — the member must feel successful even though the product never celebrates.**
 *[VERIFIED]* Fogg's own account that celebration "does not have to be something you say out loud or even physically express" and that emotion, not repetition, wires habits. https://ideas.ted.com/how-you-can-use-the-power-of-celebration-to-make-new-habits-stick/

8. **Make the member finish something on day one, and let them edit the words of their own habits.**
 *[VERIFIED]* Norton, Mochon & Ariely 2012 — labour raises valuation, but only when the labour is completed; the effect vanished for unfinished work. https://myscp.onlinelibrary.wiley.com/doi/abs/10.1016/j.jcps.2011.08.002

9. **Keep the shielded session visibly bounded and priced-exitable, because "off with no way out" is its own source of anxiety.**
 *[VERIFIED]* Fitz et al. 2019 (n = 237): batching three times daily improved well-being, hourly batching did nothing, and switching notifications off entirely *increased* anxiety and FoMO. https://www.sciencedirect.com/science/article/abs/pii/S0747563219302596

10. **Spend the craft budget on typography, motion restraint and copy, and measure love as "would you mind losing this."**
 *[VERIFIED, with a caveat]* Batra, Ahuvia & Bagozzi 2012 — self–brand integration and anticipated separation distress are the core of brand love; the aesthetic-usability effect (Kurosu & Kashimura 1995; Tractinsky et al. 2000) says craft buys perceived competence, though Tuch et al. 2012 finds the relation weaker than the popular version claims. https://journals.sagepub.com/doi/10.1509/jm.09.0339

---

## What I could not establish, stated plainly

- **No results yet from the one trial that directly tests this product's central substitution.** NCT07220044 (streaks vs tally, n = 7,004, Penn/NIA) completed 2026-01-21 with **no posted results**. Check again; it should update principle 3 in either direction. https://clinicaltrials.gov/study/NCT07220044
- **No clean RCT on nagging / reactance in digital-wellbeing apps.** The reactance account is repeated everywhere and evidenced nowhere I could reach at RCT quality (§6.3).
- **No evidence for an optimal onboarding question count.** Every number in circulation is a practitioner benchmark (§8.3).
- **No controlled evidence for identity-based habit framing as such** — Clear's formulation is theory-consistent and untested (§4.1).
- **No quantitative evidence on commitment-device resentment.** The best source is Beeminder's own admission that they have none (§3.4). https://blog.beeminder.com/depunish/
- **Three paywalled/blocked fetches** (Annals of Internal Medicine, the IDB streak working-paper PDF, PubMed's cookie wall); in each case the figures reported above were corroborated from two independent secondary summaries and are labelled accordingly.
- **Duolingo's streak-freeze numbers are second-hand.** I could not find Duolingo's own write-up of the freeze experiments; only the 2020 streak-separation post is a primary source. https://blog.duolingo.com/improving-the-streak/
- **Primary papers not read directly** (design and figures corroborated across independent secondary sources, but the originals are [NOT CHECKED]): Nunes & Drèze 2006; Kurosu & Kashimura 1995; Tractinsky et al. 2000; Polivy & Herman's original abstinence-violation experiments.
