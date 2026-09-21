# "Take My Tithe": which hint is the best experience (2026-09-21)

Asked by the founder, verbatim: "for the arrow decision, please utilize our UX UI skills and plugins
to determine the best user experience output" (register §T addendum 20). Method: heuristic
evaluation (Krug's three laws, Nielsen's ten, severity 0 to 4) with the `ux-heuristics` skill, run
by the controller against the code, then checked against the written brand and animation rules in
`CLAUDE.md`. Not a user test: see "What only people can settle" below.

## The control today (A), scored 5 / 10

A 300 x 56 cream pill, a 46pt dark knob at the left, the label centred. Drag only
(`SessionLoopControls.swift`, `TitheKnobConfirm`, `DragGesture(minimumDistance: 0)`); a tap does
nothing at all; "Stay in session" sits under it as a quiet link.

| Heuristic | Finding | Severity |
|---|---|---|
| Visibility of system status (N1) | A tap is answered with silence. The pill looks like a button, so a tap is the likeliest first try; silence reads as "broken" | 3 |
| Consistency (N4) | The app's other drag control, the commit slider, carries an arrow on its knob; this one does not | 2 |
| Recognition over recall (N6), "don't make me think" | The member must recall slide-to-unlock from nothing on screen | 3 |
| User control and freedom (N3) | The only thing on the screen that responds to a tap is "Stay in session". Leaving is harder by ACCIDENT, not by design. The intended friction is the drag; an undiscoverable drag is a different thing, and it shades toward a roach-motel pattern on a money screen | 3 |

## The options

| Option | What it fixes | What it costs | Score |
|---|---|---|---|
| A. Bare knob | nothing | the four findings above | 5 |
| B. Arrow on the knob (staged, `49838d35`) | N4, most of N6 | a tap is still answered with silence (N1 stays) | 7.5 |
| C. Arrow + a label that names the gesture | N6 fully | rewrites a `final` brand line the founder just worded herself; a new string; longer label on a fading pill | 8, not recommended now |
| **D. Arrow + a tap that teaches (staged on top of B)** | N1, N4, N6, N3 | a small motion: the knob eases 18pt right and back (160ms out, the control's own 260ms back), one light haptic. Ease only, no spring, no bounce; under Reduce Motion the haptic alone. A tap can never confirm: the nudge stops at 18pt, the completion line is at 102pt, and the code path never calls the confirm | **9** |
| E. Idle shimmer or moving chevrons | N6 | constant motion on a calm screen, and motion that draws the eye TOWARD leaving; against the animation rules' spirit | 5, rejected |

## Recommendation: D (which includes B)

The friction that guards the money stays exactly as it is: a full deliberate drag. What goes away
is the accidental friction of not knowing how. D is the only option where the member's most likely
first action, a tap, gets an honest answer that shows the gesture without saying a word.

For consistency (N4) the same tap response belongs on the commit slider too; not built, a
follow-up if D is granted.

## What only people can settle

Five people who have never seen the screen, on a phone: (1) seconds from the screen appearing to a
completed drag; (2) taps before the first drag; (3) anyone saying "it's stuck" or reaching for
"Stay in session" when they meant to leave; (4) accidental completions, which must be zero. Also
on a device: that the nudge reads as calm at the default animation speed, and the haptic as light.
*Not yet seen moving by anyone: the controller verified the rule and the distances by test, not
the motion by eye.*
