# Tithe UI 2.0 — Design System Spec + Gap Analysis

**Source of truth:** `/Users/irelandmcgill/Tithe/.planning/audit-intake/mockups-png/` (37 screens, "Tithe UI 2.0" set, exported Jun 15 2026).
**Status:** Spec for approval. **No code is written until this is approved.** Photography = placeholders (cream/silver grounds with documented photo slots).
**Branch:** `ui-ux-audit-polish`.

> Headline finding: the current build is **~60% aligned**, not wrong everywhere. The Problem (red), the espresso commitment covers ("HERE'S THE DEAL." + locked copy), the light setup screens, Select apps, Your tithe, and Sign in are close. The real misses are concentrated: **(1)** the silver/platinum surface, **(2)** the ghost/cream CTA variants, **(3)** silver-gradient cards, **(4)** the monogram logo, **(5)** the audit (completely redesigned), and **(6)** the core loop (never reskinned).

---

## PART 1 — DESIGN SYSTEM 2.0

### 1.1 Grounds (surfaces)

| Ground | Look | Used on | Type color | Primary CTA |
|---|---|---|---|---|
| **Pearl** | light silver → graphite vertical gradient | Welcome, Intent/tagline, Session "set the session" cover | champagne/cream | ghost outline (light area) / cream-fill (dark area) |
| **Slate** | cool blue-grey → darker gradient | Audit intro (A1), Session "holding" | champagne/cream | ghost outline |
| **Red** | bright red → deep red gradient | Problem (campaign) | white + translucent white | ghost outline (white) |
| **Espresso** | warm dark brown gradient | Path covers (05.5 ×3), The Deal (06), Paywall (_2) | pale-blue headline + cream body | ghost outline / cream-fill (paywall) |
| **Paper** | near-white, faint cool grey-blue | all setup screens, audit steps A2–A5, Receipt | ink headline + grey subhead | solid dark pill |
| **Cream** | warm ivory gradient | Exit confirm (14) | ink + oxblood numerals | solid dark pill |
| **Sky** | pale light blue | Exit warning (13), Ready (11) | ink + red accent | solid dark pill / slide-to-act |

Status bar is visible; all screens are edge-to-edge full-bleed.

### 1.2 Palette (extends current `AppColor` — most already exist)

Reusable from current system: `oxblood`, `blue` (pale), `cream`, espresso ramp, `ink`, grey ramp. **New tokens needed:**
- `pearlTop` ≈ `#E8EAEE` → `pearlBottom` ≈ `#3C3A39` (vertical gradient)
- `slateTop` ≈ `#8A95A6` → `slateBottom` ≈ `#3A4250`
- `campaignRedTop` ≈ `#F0301F` → `campaignRedBottom` ≈ `#C8160C`
- `champagne` ≈ `#F1E4BE` (logo + display on dark grounds; the "gold")
- `paper` ≈ `#EDEFF3`; `creamWarm` ≈ `#EFE7D6`; `sky` ≈ `#BBD3E6`
- `moneyRed` = `oxblood` `#840016` (reuse) — $ amounts, CHOSEN, selected checkboxes/radios, "Stepped away"

(Exact values to be sampled from the PNGs at build time; above are working approximations.)

### 1.3 Type — unchanged from current system
- **Display:** Archivo Black, UPPERCASE, tight tracking. Hero ~46–56pt, section ~30–34pt. Color per ground.
- **Body/subhead:** Helvetica Neue, **sentence case**, grey, 16–18pt.
- **Eyebrow/label:** uppercase tracked, 11–12pt, grey/translucent.
- **Money numerals:** Archivo Black, oxblood, large (Your tithe $5, Exit confirm $5.00).

### 1.4 Components

**Reuse (already built):** hairline rows (`NoteBlock`/`FieldRow`), `GhostPill`, `QuietAction`, `StakeDial`, espresso `CommitmentCover`, `PageHeader` chevron, real Screen Time dialog / FamilyActivityPicker / Apple sign-in.

**New / changed:**
1. **CTA system — 3 fills by ground luminance** (this is the big component rule):
   - `SolidPill` (espresso fill, cream tracked-caps) → **Paper / Cream / Sky** grounds.
   - `GhostPill` (1px border in text color, transparent) → **immersive** grounds (Pearl light, Red, Espresso covers, Slate, Receipt).
   - **`CreamPill` (NEW)** (champagne fill, ink label) → strong primary on **dark** immersive grounds (Session "Begin", Paywall "Start the free trial").
2. **`SilverCard` (NEW)** — silver/platinum gradient card, champagne title + grey subtitle, ↗ chip top-right; selected = oxblood border + oxblood "CHOSEN" pill. (Path picker 05, How it works 04 — *replaces* photo DestinationCard + verb rows.)
3. **`ChecklistRow` (NEW)** — name (ink bold) + subtitle (grey) + oxblood rounded checkbox. (Audit A2/A4.)
4. **`SegmentedRating` (NEW)** — 4 segments Never/Rarely/Sometimes/Often; selected = oxblood fill + white. (Audit A3.)
5. **`StepIndicator` (NEW)** — "01 / 04" top-right; "1 of 3" per-platform.
6. **`PlanCard` (NEW)** — name/price/detail; selected = oxblood border + oxblood radio. (Paywall.)
7. **`AccountCard` (NEW)** — bank chip + name + masked number + oxblood check. (Link 09b.)
8. **`SlideToAct` (NEW)** — frosted pill, draggable white knob, "Keep going" ↔ "Step away". (Exit warning 13 — money-moment safety control.)
9. **Monogram logo glyph (NEW ASSET)** — the looping mark above the wordmark; champagne on dark, faint grey on light. (Welcome 00, Ready 11.) **Asset dependency — see Open Decisions.**

### 1.5 Motion — unchanged
No springs; easeOut; opacity press feedback; full reduce-motion + reduce-transparency support. Gradients may use the temperature-wash entrance. `SlideToAct` is a tracked drag with haptic at the threshold.

---

## PART 2 — PER-SCREEN GAP ANALYSIS

Legend: ✅ close (minor reskin) · 🟡 diverged (real rework) · 🔴 none/old (build from scratch) · ⚠️ money/compliance — preserve all logic.

| # | Screen | Ground | Current state | Action |
|---|---|---|---|---|
| 00 | Welcome | Pearl | 🟡 flat blue, ink, solid pill, no monogram | Re-ground to pearl gradient; champagne headline; **ghost** CTA; add monogram |
| 01 | Problem | Red | ✅ red field + cream caps (close) | Swap solid→**ghost** CTA; two-tone headline |
| 02 | Intent (tagline) | Pearl | 🟡 slate cover, caps | Re-ground to pearl; champagne; ghost CTA |
| 04 | How it works | Paper | 🟡 editorial verb rows | Rebuild as **SilverCards** (Move/Save/Give) |
| 05 | What do you value | Paper | 🟡 photo cards | Rebuild as **SilverCards** (Future/Fitness/Philanthropy), oxblood CHOSEN |
| 05.5 | Path cover ×3 (Future/Fitness/Philanthropy) | Espresso | ✅ espresso cover, blue headline | Confirm per-path copy; ghost CTA ✓ |
| 06 | The deal | Espresso | ✅ matches (locked copy intact) | Minor polish only |
| 07 | Permission priming | Paper | ✅ reskinned, NoteBlock | Verify against mock; solid pill ✓ |
| 07b | Denied recovery | Paper | ✅ reskinned (oxblood accent) | Verify copy ("No access, no commitment") |
| 08 | Select apps | Paper | ✅ real picker, matches | Verify header copy |
| 09 | Your tithe | Paper | ✅ oxblood $, ink dial, solid pill | Matches — verify |
| 09a | Verify identity (KYC) | Paper | 🔴 old ⚠️ | Reskin: hairline rows, SSN privacy, solid pill; preserve KYC/Dwolla |
| 09b | Link & authorize | Paper | 🔴 old ⚠️ | Rebuild: **AccountCard** + consent checkbox; preserve Plaid/Dwolla |
| 10 | Connect Apple Health | Paper | 🔴 old | Reskin: hairline "what it reads / can't"; preserve HealthKit |
| 10b | Fitness goals | Paper | 🔴 old | Rebuild: steps numeral + slider + "add active minutes" toggle |
| B | Sign in with Apple | Paper | ✅ hairline summary + Apple btn | Matches — verify rows (audit/path/schedule) |
| _1 | Notifications | Paper | ✅ reskinned | Verify copy ("Two reminders. That's all.") |
| _2 | Paywall | Espresso | 🔴 old ⚠️ | Rebuild: **PlanCards** + timeline + **CreamPill**; preserve StoreKit |
| _3 | Starting schedule | Paper | 🔴 old | Rebuild: hairline schedule rows + Edit + Add; solid pill |
| 11 | Ready | Sky | 🔴 old | Build: monogram + "WELCOME." + $ line + solid pill |
| **Audit** | A1 Intro | Slate | 🟡 have swipe intro | Reskin intro; **OPEN: swipe → checklist?** |
| | A2 Choose platforms | Paper | 🔴 (swipe instead) | Build **ChecklistRow** multi-select |
| | A3 How each feeds you | Paper | 🔴 (swipe instead) | Build **SegmentedRating** matrix, per-platform |
| | A4 Commitments | Paper | 🔴 (swipe instead) | Build **ChecklistRow** |
| | A5 Noted | Paper | 🔴 (swipe instead) | Build terminal beat |
| **Core loop** | 01 Cover set session | Pearl | 🔴 old | Build: date, "45 MIN FOR…", $ row, **CreamPill** Begin |
| | 02 Cover holding | Slate | 🔴 old | Build: "38 MINUTES IN.", ghost Step away |
| | 13 Exit warning | Sky | 🔴 old ⚠️ | Build: "7 MINUTES LEFT.", dashed track, **SlideToAct** |
| | 14 Exit confirm | Cream | 🔴 old ⚠️ | Build: **oxblood $5.00** numeral, solid pill; preserve consequence logic |
| | 16 Receipt | Paper | 🔴 old | Build: hairline ledger rows, red amount, ghost CTA |

**Cut/obsolete:** "Reclaiming" multi-select (Screen5_Intent) — not in the new flow. Old swipe-audit (`AuditFlowView`, `AuditSwipeCard`, `AuditQuiz`) — **retired** (replaced by A1–A5; git-tagged before removal). "03 Spread / landed" — **removed** (dashboard idea; moved to `mockups-png/_deferred-dashboard/`).

---

## PART 3 — OPEN DECISIONS (block an accurate build)

### Resolved (founder, Jun 15)
1. **Audit model — REPLACE.** Build A1–A5 (platform checklist + per-platform segmented ratings + commitments), retire the swipe audit (`AuditFlowView`/`AuditSwipeCard`/`AuditQuiz`) — git-tag first for recoverability. Follow UI/UX best practices. The audit is **reflective** (no money routing); the money path is set explicitly on `05 What do you value`.
2. **Monogram — founder exporting** the glyph (SVG; glyph alone + lockup). Until it lands, Welcome/Ready stub the wordmark.
3. **"03 Spread / landed" — REMOVED from onboarding scope** (a dashboard idea). Moved to `mockups-png/_deferred-dashboard/`.

### Resolved (founder, Jun 15 — via /multi-frontend, Option 1)
4. **Audit + schedule placement — LOCKED.** The audit (A1–A5) sits **after `06 The Deal`, before `07 Permission`**, skippable. A **2-tap schedule intake** (when do you focus · typical length) follows the audit **pre-paywall**; it generates the recommended schedule the user **confirms/edits on `_3 Starting schedule`** (post-paywall = confirm-only). Rationale: commitment-before-friction, input-before-paywall, theme chunking, honest "built from your answers." Matches backlog #50 ("intake + builder + post-audit placement").
5. **Flow sequence — LOCKED.** 00→01→02→04→05→05.5→06→**A1–A5 audit → [schedule intake]**→07→08→09→(money: 09a→09b / fitness: 10→10b)→B→_1→_2→_3 (confirm schedule)→11.

---

## PART 4 — PROPOSED REBUILD SEQUENCE (after approval)

- **P0 — Foundations:** add pearl/slate/red/cream/sky gradient tokens + champagne; `CreamPill`; `SilverCard`; monogram asset. Build green, no screen changes yet.
- **P1 — Immersive statement screens:** Welcome, Problem, Intent/tagline, audit intro (re-ground + CTA variants).
- **P2 — Card screens:** How it works + What do you value (SilverCards).
- **P3 — Audit rebuild:** A1–A5 (pending Decision 1) — checklist + segmented + data model.
- **P4 — Money/compliance cliff (careful):** 09a KYC, 09b Link, _2 Paywall — reskin only, preserve all logic.
- **P5 — Remaining setup:** 10, 10b, _3 schedule, 11 Ready, verify 07/07b/08/09/B/_1.
- **P6 — Core loop:** session covers, exit warning (SlideToAct), exit confirm (money numeral), receipt.
- **P7 — Flow re-sequence** (pending Decision 4) + cut Reclaiming + retire swipe audit.
- Each phase: `xcodebuild` green → install+relaunch to sim → screenshot proof → commit. Then cut **build 6**.
