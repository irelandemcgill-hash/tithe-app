# Audit Intake Kit

This folder is the integration backbone for the external UI/UX audit. It exists so new
screen layouts, additional screens, and new elements drop into the Tithe iOS app cleanly —
mapped to the real design system, not reinvented.

## Working agreement (locked 2026-06-07)

- **Repo / branch:** integrate into **`/Users/irelandmcgill/Tithe`** (canonical) on **`ui-ux-audit-polish`**. Make sure the expert's references describe *this* build, not the Desktop variant.
- **Delivery format:** mixed — written specs, annotated screenshots, or Figma exports, decided per screen. Whatever arrives, I normalize it into `AUDIT-INTAKE-TEMPLATE.md` before building.
  - Note: I can't open Figma live. For Figma, I need exported frames/screenshots + redlines (measurements, colors, spacing).
- **Conflicts:** flag & reconcile. I implement faithfully, but if a design collides with an existing token, the brand spec, an a11y rule, or a technical limit (e.g. `.xcodeproj` registration), I pause and surface it for a quick call before diverging.
- **Rollout:** screen-by-screen. I build + you review each as its audit lands.
- **Copy:** any new strings route through `CopyBank` + `tithe-cmo`/`tithe-copywriter` unless you mark the audit's copy as final.

## The three references

| File | For | Use |
|------|-----|-----|
| `SCREEN-INVENTORY.md` | shared map | The expert annotates against real screen names + flow positions; I confirm where each change lands. |
| `DESIGN-TOKENS-CHEATSHEET.md` | design vocabulary | The token scale + component library to design *against* — so specs say "`displayLarge` / `TitheSpacing.lg` / `interactive`," not raw values. |
| `AUDIT-INTAKE-TEMPLATE.md` | per-screen spec | The format I implement from. Copy it per screen; the more fields filled, the fewer review rounds. |

## Per-screen loop

1. Audit for a screen arrives (any format).
2. I normalize it into a filled `AUDIT-INTAKE-TEMPLATE.md` and confirm scope/conflicts with you.
3. I implement on `ui-ux-audit-polish` (tokens only; new files get `.xcodeproj` registration).
4. Build green → you review → next screen.

## Hard rules I enforce on every screen

- **Design tokens are the single source of truth.** Zero raw hex / pt / opacity / duration in views. A new value = a new token, flagged to you first.
- **Reuse components** before building new ones (see the cheat-sheet inventory).
- **A11y is not optional:** 44pt tap targets, VoiceOver labels, contrast intent, Dynamic Type, reduced-motion.
- **New screens** must declare where they slot (onboarding enum position, nav route, or sheet) + any new state.
