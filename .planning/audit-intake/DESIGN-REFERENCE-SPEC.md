# Design Reference Spec — "Tithe — All Screens" batch 1 (onboarding Acts 1–3)

**Source:** `Tithe - All Screens (offline).html` (designer's coded React canvas, received 2026-06-10).
13 screens + launch, built as JSX components on a 393×852pt artboard. Full component sources
extracted to `/tmp/tithe_screens/` (re-extractable from the original file at any time).
Brand-mark PNGs recovered to `design-assets/` (icon cream/ink 684×439, wordmark cream/rouge 861×151).
**Note:** the lockup PNG referenced by the Launch screen (668×568) is NOT embedded in this bundle — request from designer.

**Status: RULED 2026-06-10 — build proceeds on this basis:**
> **Copy: the LOCKED v2 copy doc wins over mockup copy everywhere it speaks** (founder ruling).
> Resolves F2 (doc wins), F3 (stat = 205), F4 ("I'm in" → "Continue"). F1 stands as previously
> ruled (sign-in stays just-in-time per the UX-best-practice decision; design predates it).
> F5: button becomes "Continue with Apple" (compliance-first; Apple-approved label).
> Where the doc is silent (Reclaim pills, sign-in micro, 05.5 micros, audit drafts): current
> CMO-approved app copy stays; design's alternates routed to CMO as options.
> Visual system (suede light retheme, type ramp, components, motion) = this design reference.

---

## THE BIG PICTURE — what this design direction changes

1. **Light "suede" retheme of onboarding.** Every current onboarding screen is dark espresso. The
   design moves Acts 1–3 to **textured light blue grounds** — powder `#C2D5E6` (Acts 1–2) shifting
   to wash `#D6E5F2` (Act 3) — with a 4-layer "suede" texture (cloud mottle + nap grain + sheen +
   vignette, SVG turbulence + blend modes). Espresso `#1E1515` becomes the TEXT color. Photo
   screens (Problem, Intent, Sign-in) are full-bleed photography + scrims. This is a major visual
   direction change, not a polish pass.
2. **Two-step photo Problem screen.** Problem becomes a tap-gated 2-beat sequence (indictment →
   stat + turn) over photography.
3. **New Launch screen** (lockup + "Attention, redirected") — doesn't exist in the app.
4. **Real brand assets arrived.** Icon + wordmark PNGs are in this bundle → `TitheLogo`'s text
   fallback can finally be replaced (asset catalog + Launch + Welcome + Problem + Sign-in usage).
5. **Heavier type ramp.** Figtree 700/800 dominate headlines (current app bundles only
   Figtree SemiBold 600 + Medium 500) → **must bundle Figtree-Bold + Figtree-ExtraBold** (and
   Inter 600 for CTA labels — already bundled). Tracked/uppercase Inter CTA labels (14.5/.16em).

## FLAGS — founder/CMO decisions needed before build

| # | Flag | Detail | Needs |
|---|------|--------|-------|
| F1 | **Sign-in placement conflict** | Design's Act 3 order: deal → audit → **sign-in** → permission → apps → tithe. Our LOCKED UX decision (2026-06-09, built + committed): … permission → apps → **sign-in** → tithe. Design predates/ignores the just-in-time deferral. | Founder: keep locked order (recommend) or adopt design order |
| F2 | **Copy conflicts vs LOCKED v2 copy doc** | 04 title "Here's how it works" + new intro/pill copy (vs locked "Your attention has always had a price…" + Save/Give/Move either-way pills) · 05 title "Choose your path" + "…change this later." (vs locked "What Do You Value?" + "Everyone's answer is different…") · Reclaim pills all-new short forms ("my mornings", "deep work"…) for a screen the copy doc omitted · 09 sub reverts to the OLD app copy ("amount that would sting…") vs locked v2 ("…first time you're setting the value") + drops "Set your tithe." for "Your tithe." (marked placeholder in design) | CMO/founder: per-surface, which source wins |
| F3 | **Stat 183 vs 205** | Design Problem screen ships `stat="183"` as a prop; locked copy doc says 205. Trivial to set; citation still unconfirmed either way. | Confirm number + source |
| F4 | **"I'm in" CTA (The Deal)** | First-person — violates v2's own no-first-person CTA rule. Design file itself marks it "placeholder, flagged for founder confirmation". | CMO replacement (e.g. "Continue" / "Begin") |
| F5 | **"Create with Apple" button** | NOT an Apple-approved Sign in with Apple label (approved: "Sign in/Sign up/Continue with Apple"). App Review rejection risk (HIG 4.8 / SIWA guidelines). Also custom-styled glass button vs Apple's required button styles — review risk. | Use "Continue with Apple"; keep styling close to Apple template |
| F6 | **Photography needed** | Problem (×2 steps), Intent, Sign-in use placeholder photos (atmospheric mist embedded as 3 big PNGs). Real licensed/branded photography required before these screens ship. | Founder/designer: source photos |
| F7 | **Suede texture engineering** | 4-layer SVG-turbulence texture must be rebuilt in SwiftUI (pre-rendered tileable noise images in the asset catalog + blend modes is the practical route; live generation is expensive). Performance + Reduce-Transparency a11y to verify. | My call on approach; flagging the work |
| F8 | **Light-mode-only design** | All 13 screens are light-ground. Current onboarding is dark-only. Decide: onboarding becomes always-light (like active-session is always-dark)? (Recommend yes — matches "immersive surface" pattern.) | Founder confirm |
| F9 | **New tokens** | `blueWash #D6E5F2`, `powder #C2D5E6`, `denim/blueInk #5C82A6`, `onDark #F4F2EC`, `selCream #FBF3D6`, photo bases `#0C1118/#23282D`, ink-alpha ramp (.66/.45/.28/.12/.14), CTA radius 14 + pill 27, suede layers. Will be minted as tokens, zero raw values in views. | None — I enforce |
| F10 | **Unrendered-but-written copy** | Design consts contain lines NOT rendered (07 privacy line "Your app selections stay on your device…", 04 dest strings). Current app RENDERS the 07 privacy line. Dropping it = privacy-disclosure regression (we kept it per compliance-first). | Keep rendering (recommend); confirm |
| F11 | **Coverage gap** | Batch covers Welcome→Tithe(09) + Audit + Sign-in only. NOT designed: KYC, Link accounts, Connect Health, Fitness goals, Notifications, Paywall, Starting schedule, Ready/celebration, core loop, app shell. Those either await designer batch 2 or I extend the system to them. | Founder: designer batch 2 timeline |

---

## FULL EXTRACTION (verbatim from component sources)

# A. GLOBAL DESIGN SYSTEM

## A1. Type system

Families (from `T` in lib_5995418e.js):
- `T.display` = `"Figtree", system-ui, sans-serif` — loaded weights 400/500/600/700/800/900
- `T.body` = `"Inter", system-ui, sans-serif` — loaded weights 300/400/500/600
- iOS-system mocks + Apple button: `-apple-system, "SF Pro Text", Inter, sans-serif`

Role ramp (px = pt):

| Role | Font | Wt | Size | LH | Tracking | Transform | Color (default) |
|---|---|---|---|---|---|---|---|
| Eyebrow (lib atom) | Inter | 600 | 12 | — | .22em | uppercase | rgba(30,21,21,.45) |
| Kicker (used on screens) | Inter | 600 | 11.5 | — | .28em | uppercase | rgba(30,21,21,.42) |
| ObTitle (lib default) | Figtree | 700 | 33 | 1.12 | -.02em | — | #1E1515, textWrap:balance |
| Screen headline (list screens 03b/04/05) | Figtree | 800 | 28 | 1.05 | -.026em | — | #1E1515 |
| Screen headline (Audit steps) | Figtree | 800 | 27 | 1.06 | -.026em | — | #1E1515 |
| Screen headline (05.5 Concrete) | Figtree | 800 | 30 | 1.08 | -.026em | — | #1E1515 |
| Moment headline (07 Permission) | Figtree | 800 | 38 | 1.06 | -.03em | — | #1E1515 |
| Moment headline (08 NameApps) | Figtree | 800 | 36 | 1.07 | -.03em | — | #1E1515 |
| Moment headline (09 Tithe) | Figtree | 800 | 40 | 1.0 | -.032em | — | #1E1515 |
| Terminal word ("Named.") | Figtree | 800 | 46 | 1.0 | -.03em | — | #1E1515 |
| Terminal word ("Noted.") | Figtree | 800 | 44 | — | -.03em | — | #1E1515 |
| Terminal ("The door is held.") | Figtree | 800 | 34 | — | -.028em | — | #1E1515 |
| Welcome hero L1 | Figtree | 800 | 41 | 0.98 | -.032em | — | cfg.ink (#1E1515) |
| Welcome hero L2 (turn) | Figtree | 500 | 19.5 | 1.38 | -.005em | — | cfg.subInk (#1E1515) |
| Problem indictment | Figtree | 600 | 33 | 1.16 | -.02em | — | #D6E5F2 (L2 at 62% alpha) |
| Problem stat "183" | Figtree | 800 | 118 | 0.84 | -.045em, tabular-nums | — | #D6E5F2 |
| Problem stat caption | Figtree | 700 | 23 | 1.28 | -.01em | — | mix: ink@50% + ink |
| Problem turn graf | Figtree | 600 | 18.5 | 1.42 | -.01em | — | #D6E5F2 |
| Intent tagline | Figtree | 700 | 37 | 1.12 | -.022em | — | #F4F2EC |
| Deal terms body | Figtree | 600 | 24 | 1.34 | -.014em | — | first line #1E1515, rest rgba(30,21,21,.78) |
| ObSub / sub | Inter | 400 | 15.5 (variants 14.5/14.8/15/16/16.5) | 1.4–1.55 | — | — | rgba(30,21,21,.62)–(.66) |
| Body (Concrete) | Inter | 400 | 15.5 | 1.52 | — | — | rgba(30,21,21,.66), maxWidth 34ch |
| Micro (under CTA) | Inter | 400 | 12.5 | 1.45 | .005em | — | rgba(30,21,21,.5); on photo rgba(244,242,236,.72) |
| CTA label (all CTAs) | Inter | 600 | 14.5 (picker bar 14) | — | .16em | uppercase | per CTA |
| Text link / Skip | Inter | 500 | 13–14 | — | — | — | rgba(30,21,21,.45)–(.55) |
| Pill option label | Figtree | 600 | 18 (Reclaim) / 17.5 (Audit) | 1.2 | -.01em | — | #1E1515 |
| Card title (path/HIW) | Figtree | 700 | 19 | — | -.01em | — | #1E1515 |
| Card desc | Inter | 400 | 13.8 (lib 13.5) | 1.45–1.48 | — | — | rgba(30,21,21,.62)–(.66) |
| Launch tagline | Inter | 500 | 12.5 | — | .26em | uppercase | ink@42% |
| Stat-bar time | Inter | 600 | 16 | — | .2px | — | #1E1515 / #F4F2EC |
| Stake "$" | Figtree | 700 | 38 | 1.0 | -.01em | — | #1E1515 (top-offset 12) |
| Stake amount | Figtree | 800 | 92 | 0.9 | -.04em, tabular-nums | — | #1E1515 |
| Apple button label | SF Pro Text stack | 500 | 17.5 | — | — | — | #F4F2EC |

## A2. Color system

| Hex / value | Token | Role | vs existing app palette |
|---|---|---|---|
| #F1F1EB | T.paper | default frame bg (unused as ground here) | = creamDark |
| #FFF6D0 | T.cream | low-stakes CTA fill (Welcome Begin, NameApps), radio inner dot | = cream |
| #FBFAF4 | T.card | lib card (unused in finals) | NEW |
| #1E1515 | T.ink | all primary text, progress fill, checks, slider track fill | = espressoDeep |
| rgba(30,21,21,.66) | T.ink70 | sub/body text | derived |
| rgba(30,21,21,.45) | T.ink45 | eyebrow, links, micro | derived |
| rgba(30,21,21,.28) | T.ink28 | inactive dots, disabled "Done" | derived |
| rgba(30,21,21,.12) | T.line | hairline borders | derived |
| #A8C8E6 | T.blue | selected-pill fill (Reclaim, ChoosePath sel) | = skye |
| #D6E5F2 | T.blueWash | full-screen ground, Act 3 (06, A, 07, 08, 09); also Problem text color | NEW |
| #5C82A6 | T.blueInk | "denim" CTA fill (Reclaim/HowItWorks/ChoosePath Continue), Done link, ring | NEW (deeper than skyeMid #6F94B4) |
| #EAF1F8 | T.blueTint | defined, unused here | NEW |
| #F4F2EC | T.onDark | text/icons on charcoal/blue/red; CTA label on red/denim; Tithe CTA fill | NEW (near-white) |
| #D32929 | T.red | consequence CTA fill (Concrete, Deal, Permission, Audit), dial knob, accent counter | = rouge |
| #FBEAE9 | T.redTint | defined, unused | NEW |
| #C2D5E6 | Ob.ground | powder-blue ground, Act 1–2 (01, 03b, 04, 05, 05.5) | NEW |
| #7C97B2 | Ob.groundDeep | "consequence" ground — defined, not used in these 13 | NEW |
| rgba(255,253,247,0.72) | Ob.face | card face base #FFFDF7 at .62/.66/.55/.5/.34 variants | NEW |
| rgba(30,21,21,0.14) | Ob.faceLine | card border + progress track | derived |
| #FBF3D6 | Ob.sel | cream-tinted selected surface (Audit pills, app rows) | NEW |
| #0C1118 | — | photo-screen base (Problem, SignIn); scrims rgba(8,12,18,α) | NEW |
| #23282D | — | Intent photo base; scrims rgba(20,26,32,α) | NEW |
| #3A2A2A, #2C3C52 | — | optional logo-tint variants only | NEW (tint options) |
| #0A7AFF | — | iOS system-sheet button blue (mock only) | system |

Unused from existing palette: #2A2025 espresso, #6F94B4 skyeMid, #3D5A73 skyeDeep, #8E8B87 stone, #D8D0C4 parchment.

## A3. Texture / atmosphere — "Suede"

Solid color + 4 stacked full-bleed layers:
1. **Cloud mottle**: SVG `feTurbulence fractalNoise baseFrequency=0.013 numOctaves=3`, desaturated, tiled 760×760, `mix-blend-mode: soft-light`, opacity .94
2. **Nap grain**: `fractalNoise baseFrequency=0.9 numOctaves=2`, desaturated, tiled 220×220, soft-light, opacity .44
3. **Directional sheen**: `linear-gradient(123deg, rgba(255,255,255,.6), rgba(255,255,255,0) 44%, rgba(20,30,45,.32))`, soft-light, opacity .8
4. **Vignette**: `radial-gradient(135% 120% at 50% 6%, rgba(255,255,255,0) 54%, rgba(44,60,82,.55))`, multiply, opacity .58

Auto-on for blue grounds; `Ob_Screen` defaults grain=true → all Ob onboarding screens are suede. Welcome/Launch default FLAT. Photo screens force suede off (photo + scrim instead).

## A4. Shared components

**CTA — two generations.** Acts 1/photo: rect h58 r14. From 03b on: pill minH54 r27 (picker bar minH50 r25). All: full-width, Inter 600 14.5/.16em/uppercase, shadow 0 1px 2px rgba(30,21,21,.14).
- Cream: bg #FFF6D0 ink #1E1515 · Denim: bg #5C82A6 label #F4F2EC · Red: bg #D32929 label #F4F2EC · Near-white (09): bg #F4F2EC label #1E1515 · Glass (photo): bg rgba(244,242,236,.08), border 1px rgba(244,242,236,.28), blur 8, label #F4F2EC, h58 r14
- Disabled: bg rgba(255,253,247,.34), label rgba(30,21,21,.34), no shadow
- Pressed: fill darkened 12%, scale .985, inset 0 2px 5px rgba(30,21,21,.18)

**Back chevron**: row h30 pt14; SVG 11×19 stroke 1.8 round, rgba(30,21,21,.5). Photo screens: circular glass 30×30 r15. SignIn: bare arrow 24×20 rgba(244,242,236,.92).

**Progress**: slim bar h5 r3, track rgba(30,21,21,.14), fill #1E1515, width transition .3s. Top row = Back + 14 gap + bar. Values: 04→.5, 03b→.55, 05→.6, 05.5→.65, 06→.7, 07→.82, 08→.88, 09→.92; Audit internal [.05,.3,.55,.8,1]. None on 01/02/03/B.

**Selection cards**: PathOptionCard (05) r16 pad 15×16, unsel rgba(255,253,247,.62) border 1.5 rgba(30,21,21,.12) + inset highlight; sel #A8C8E6 border 1.5 rgba(30,21,21,.55); icon chip 40×40 r11 rgba(168,200,230,.34); radio 21 r11 (sel ink-filled + cream dot). HIW_Card (04) same face, no control. ReclaimPill: minH52 r26, checked #A8C8E6. AudPill: minH50 r25, checked #FBF3D6. AudFreq segmented: 4 buttons r11, sel #FBF3D6.

**Path icon chip** (05.5/06): 44×44 r12, rgba(168,200,230,.34), icon 22 tint #D32929.

**Brand marks**: wordmark 861×151 (≈5.70:1), lockup 668×568 (NOT in bundle), icon 684×439 (≈1.558:1). Welcome wordmark h34.5 (ink); Launch lockup h158; Problem wordmark h20 (cream); SignIn icon h64 + wordmark h34 (cream), gap 26.

**Status bar**: 9:41 + glyphs, h59, side pad 32; ink or #F4F2EC by luminance. Home indicator 140×5 r3.

## A5. Layout constants

- Gutters: 22 (Ob list/moment screens 03b→09, A), 26 (Ob default + SignIn), 30 (Welcome/Launch/Problem), 32 (Intent tagline).
- Content = screen − 59 top − 34 bottom. CTA sits 4–8pt above home area.
- List rhythm: top row pt2 → header pt12 → headline → sub mt8–9 → options mt18–20 gap 8–10 → spacer ≥12 → CTA.
- Moment screens (07/08/09): vertically centered; 07/08 left-aligned (headline ≤12–15ch, sub ≤30ch), 09 centered.
- Sub maxWidth 30–34ch; Deal terms 28ch; Problem indictment 15ch.

## A6. Motion

Enter = fade + rise (translateY 13–20→0), `cubic-bezier(.2,.7,.2,1)`. Staggers per screen (delays in s): 02: header .15 / L1 .55 / L2 1.15 / CTA 2.0 (B: .1/.35/.8/1.5/2.3; step crossfade .65 ease) · 03: .1/.5/1.25/2.2 · 03b: pills .08+i×.05 · 04/05: cards .1+i×.08 · 05.5: .12/.24+i×.12/.34/.4 · 06: terms .14+i×.14, close .72, CTA .84 · A: .12/.22/.3/.4 · B: .1/.2/.3/.42 · 07: .16/.3/.56 · 08: .12/.26/.4/.48 · 09: .12/.24/.3/.38/.54/.6. State transitions .15–.2s ease. Reduced-motion: resolved, no animation.

# B. PER-SCREEN SPEC

### 01.0 · Launch
Flat #C2D5E6, chrome dark, gutter 30. Lockup (ink) h158 centered. Foot: "Attention, redirected" Inter 500 12.5/.26em UC ink@42%. No CTA/progress.

### 01 · Welcome (+ Pressed variant)
Flat #C2D5E6, gutter 30. 74 spacer → wordmark (ink) h34.5 → hero centered: "Your attention has a price." Figtree 800 41/0.98 · "For once, you get to set it." Figtree 500 19.5 mt20. CTA "BEGIN" h58 r14 cream/ink + micro mt10 "No account needed yet." (12.5 ink@50%). Pressed: darkened 12%, scale .985, inset shadow.

### 02/02.5 · Problem (two tap-gated steps)
Full-bleed photo over #0C1118, chrome light, gutter 30; scrims flat rgba(8,12,18,.5×scrim) + vertical gradient. Wordmark cream h20 left; Step B adds glass back. Step A (≤15ch, lower-anchored): "Every app on your phone was designed by someone" 33/600 #D6E5F2 + "who knows exactly what your attention is worth." @62% mt4. Step B: stat 118/800 tabular · caption 23/700 mt10 ("times a day. " @50% + "times you won't get back.") · hairline-top block mt22: turn graf 18.5/600. CTA "CONTINUE" glass both steps. No progress.

### 03 · Intent
Full-bleed photo over #23282D, chrome light. Glass back. Tagline centered, gutter 32: "For those who know" / "what their attention is worth." Figtree 700 37 #F4F2EC. CTA glass. No progress.

### 03b · Reclaim
Suede #C2D5E6, gutter 22, progress .55. Title "What are you reclaiming?" 28/800; helper "Take back what's yours. Choose all that apply." 14.5 ink70 mt8. 8 pills + faint "something else" (gap 8, mt18, scroll + fade mask): minH52 r26, checked #A8C8E6 + check. CTA denim pill "CONTINUE (n)" gated.

### 04 · How It Works
Suede #C2D5E6, gutter 22, progress .5. "Here's how it works" 28/800; intro 14.8 ink70 ≤34ch. 3 informational cards (Save/Give/Move) gap10 mt20: verb 19/700, line 13.8 ink70, chip 42 r12. CTA denim "CONTINUE".

### 05 · Choose Path
Suede #C2D5E6, gutter 22, progress .6. "Choose your path" 28/800; helper ≤32ch. 3 radio cards (Future · Philanthropy · Fitness) gap10 mt20; sel #A8C8E6. CTA denim, gated.

### 05.5 · Concrete (per-path)
Suede #C2D5E6, gutter 22, progress .65. Kicker row pt16: chip 44 r12 (icon #D32929) + "YOUR PATH · {LABEL}" 11.5/.28em UC. Headline 30/800 mt22. Body: sentence-per-line gap13 mt16, 15.5/1.52 ink70 ≤34ch. Micro above CTA. CTA red: "CONNECT ACCOUNT" (future) / "CONTINUE" (philanthropy) / "CONNECT HEALTH" (fitness).

### 06 · The Deal (per-path)
Suede #D6E5F2 (ground shift), gutter 22, progress .7. Kicker "THE DEAL". Terms: Figtree 600 24/1.34 ≤28ch gap16 mt24, first line ink, rest @.78. Close 26/800 revealed last, mb22. CTA red "I'M IN" (placeholder — F4).

### A · Audit (5-step)
Suede #D6E5F2, gutter 22, internal progress + "Skip for now" link. Step 0: image card 236² r24; "A clear look at your feeds." 32/800; sub + micro; CTA red "BEGIN →". Step 1: "Which compete for your attention?" 27/800; AudPills (Instagram/TikTok/YouTube/X/Reddit/Facebook); CTA "CONTINUE (n)". Step 2: kicker "{PLATFORM} · 1 OF {n}"; "How it feeds you."; per-question segmented Never/Rarely/Sometimes/Often (DRAFT questions). Step 3: "Concrete changes you can make."; commit pills (DRAFT). Step 4: "Noted." 44/800; "{n} commitment(s), kept in your audit."; CTA red "CONTINUE"; "Replay audit".

### B · Sign In
Full-bleed photo over #0C1118, chrome light, gutter 26. Bare back arrow. Center: icon (cream) h64 + wordmark h34, gap 26. Foot: micro "One tap. Nothing is shared without your permission." (DRAFT) 12.5 rgba(244,242,236,.72) mb14 · Apple pill minH56 r28, bg rgba(8,12,18,.18) blur 8, border 1.5 rgba(244,242,236,.85): " Create with Apple →" 17.5/500 (⚠ F5 — not an approved SIWA label). 8pt spacer. No progress.

### 07 · Permission (+denied/granted)
Suede #D6E5F2, gutter 22, progress .82. Left-aligned, centered block: "Tithe needs your permission to hold the door." 38/800 ≤14ch; body 16/1.55 ink70 ≤30ch (⚠ F10: design drops the privacy line the app currently renders). CTA red "GRANT ACCESS". Mock iOS sheet 280w r16. Denied: "No access, no commitment." 38/800; DRAFT body; CTA "OPEN SETTINGS"; "Try again". Granted: check disc 54 r27 ink + cream check; "The door is held." 34/800; "Permission granted. Nothing leaves your device." CTA "CONTINUE".

### 08 · Name Apps (+picker, named)
Suede #D6E5F2, gutter 22, progress .88. "Name what's been taking more than it gives." 36/800 ≤15ch; sub "Whatever you name here, Tithe will hold at the door."; counter "{n} named" 13/500 #D32929. CTA cream "NAME THEM"/"NAME MORE"; "Done" link. Picker: on-brand bottom sheet (FamilyActivityPicker stand-in — REAL picker is system-owned; this styling can't apply to it). Named: "Named." 46/800; "You named {n}."; CTA cream "CONTINUE"; "Edit selection" (#D32929).

### 09 · Your Tithe
Suede #D6E5F2, gutter 22, progress .92, centered. "Your tithe." 40/800 (placeholder — F2). Stake: $ 38/700 + amount 92/800 tabular ($1–$100, default 5). Sub: OLD copy (F2). Dial: track h5 r3 rgba(30,21,21,.16) fill ink; knob 30 r15 #D32929; end labels $1/$100. "You can change this anytime in Settings." 13 ink45. CTA near-white "CONTINUE".

# C. EXACT COPY INVENTORY

(verbatim, [UC] = rendered uppercase)

**Launch**: "Attention, redirected" [UC]
**01**: "Your attention has a price." · "For once, you get to set it." · "Begin" [UC] · "No account needed yet."
**02A**: "Every app on your phone was designed by someone" · "who knows exactly what your attention is worth." · "Continue" [UC]
**02B**: "183" · "times a day. " · "times you won't get back." · "The world profits from your attention every day. This is the hour that profits you." · "Continue" [UC]
**03**: "For those who know" · "what their attention is worth." · "Continue" [UC]
**03b**: "What are you reclaiming?" · "Take back what's yours. Choose all that apply." · pills: "my mornings" / "my evenings" / "deep work" / "the money that's mine" / "my body" / "my sleep" / "being present" / "my relationships" / "something else" · "Continue ({n})" [UC]
**04**: "Here's how it works" · "The attention you keep doesn't vanish. You point it somewhere that matters — and there are three ways to aim it." (⚠ contains em dash — brand rule violation) · "Save"—"The hours you reclaim turn into money set aside for your future." · "Give"—"Your reclaimed time funds something you believe in." · "Move"—"Turn attention into momentum for your body and health." · "Continue" [UC]
**05**: "Choose your path" · "Pick where your attention goes when you step away. You can change this later." · "Future"—"Your attention funds your financial future. Every distraction becomes a deposit." · "Philanthropy"—"Your attention funds something beyond yourself. Every distraction becomes a contribution." · "Fitness"—"Your attention protects your health goals. Every distraction becomes a reason to move." · "Continue" [UC]
**05.5 Future**: "You've always paid to scroll. Now scrolling pays you." · "Set an amount before each session." · "The moment you choose to step away, that amount moves directly into your financial account, whether that's savings, investments, or both." · "The apps still get your attention." · "But now, so do you." · micro "Read-only access. Your institution stays unnamed until you link it." · "Connect account" [UC]
**05.5 Philanthropy**: "Your attention has always funded someone. Now you choose who." · body per spec · micro "You'll pick your cause after setup." · "Continue" [UC]
**05.5 Fitness**: "Your goals unlock your feed." · body per spec · micro "Your wearable tracks progress. Data never leaves your device." · "Connect Health" [UC]
**06**: per-path terms + closes ("Either way, you decided." / "Either way, something good happens." / "Tithe holds the line.") · "I'm in" [UC] (placeholder)
**A**: "Skip for now" · "A clear look at your feeds." · "The platforms you use are designed to keep you scrolling. This is how." · "A few minutes, one platform at a time." · "Begin →" [UC] · "Which compete for your attention?" · "Select the platforms you use most." · platform names · "How it feeds you." · DRAFT questions/commits · "Noted." · "{n} commitment{s}, kept in your audit." · "Replay audit"
**B**: "One tap. Nothing is shared without your permission." (DRAFT) · "Create with Apple →" (⚠ F5)
**07**: "Tithe needs your permission to hold the door." · "Apple requires your consent before any app can block other apps. This permission is what makes Tithe possible." · "Grant access" [UC] · denied "No access, no commitment." + DRAFT body · "Open Settings" [UC] · "Try again" · granted "The door is held." · "Permission granted. Nothing leaves your device." · "Continue" [UC]
**08**: "Name what's been taking more than it gives." · "Whatever you name here, Tithe will hold at the door." · "{n} named" · "Name them"/"Name more" [UC] · "Done" · picker "Cancel"/"Choose apps"/"Done"/"Hold these {n}" [UC] · "Named." · "You named {n}." · "Edit selection"
**09**: "Your tithe." (placeholder) · stake · "The amount that would sting to lose. Not so much it breaks you. Enough that it matters." · "$1"/"$100" · "You can change this anytime in Settings." · "Continue" [UC]

**In helpers, not rendered**: locked v2 either-way pills + Ready stake-summary lines (PATHS const) — confirms designer has the locked copy on hand for later screens.
