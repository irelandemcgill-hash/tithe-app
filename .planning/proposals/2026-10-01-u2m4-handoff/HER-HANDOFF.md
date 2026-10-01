# Her handoff, verbatim (received 2026-10-01; register addendum 56)

The source board `boards/U2 M4 Workbench.dc.html` is not on disk. This text is the spec.

## New P-numbers needed (numbered P-173 to P-181 in addendum 56)
- P-173: "paused", the caption under the time. U2, all forms.
- P-174: "If you end now, nothing moves." U2, all forms.
- P-175: "Screen Time access was turned off, so Instagram is open." (the app name interpolated). U2, one app; replaces the proposed P-171.
- P-176: "Reading your steps." E7 restored, before the first read.
- P-177: "Your apps are open." E8c (confirmed true in code).
- P-178: "to give", the caption under the amount. B4 Philanthropy.
- P-179: "I already gave it". B4 Philanthropy.
- P-180: "Open Screen Time settings". The U2 button.
- P-181: "Open Health settings". E7, no goal readable.

Retired on these screens:
- "left to reclaim" (U2)
- the SHIELD PAUSED eyebrow (U2)
- the "Give $25 to American Red Cross." headline (B4)
- "6 days left to give it." (B4)
- "Confirm on my word" (B4 Philanthropy)

## U2 Shield paused (14 apps, one app, no count)
Layout, top to bottom, with 28px side padding and 150px top:
1. Time left, 96px Bold, "1h 27m" (never "1:27").
2. The caption "paused", 18px, cream 75%. No eyebrow above the time.
3. Line 1, 17px, cream 75%: "Screen Time access was turned off, so the 14 apps are open."
   - One app with a readable name: "so Instagram is open."
   - Count unknown: "so your apps are open." (P-172)
4. Line 2, 19px, full cream (the instruction): "Turn access back on and the shield resumes."
5. Line 3, 17px, cream 75%: "If you end now, nothing moves."
6. A spacer.
7. A glass blue pill button, 56px: "Open Screen Time settings". Deep link to Screen Time (`App-Prefs:root=SCREEN_TIME`); fall back to the Settings root if iOS refuses.
8. A quiet action, 16px Medium, cream 70%, 44px hit area: "End now".

The lines are separate blocks with an 8px gap. No bold in the body. No colour on "paused".

Behaviour is unchanged (addendum 51): "End now" charges nothing, adds no strike, and records the hour as interrupted.

## E7 Earn back, restored before the first read
Same frame as E7 (the photo, the AFTERNOON or MORNING eyebrow). Until Health has been read once:
- No figure and no bar. The hero slot shows "Reading your steps." at 44px Bold.
- The shield line stays: "Apps stay shielded until 8,000 steps, or until 12:25 PM."
- "Carry it forward instead" stays.

Rule: two ticks (60 s) with no read falls through to the no-goal-readable frame.

## E7 Earn back, no goal readable
- Headline "Nothing is lost." at 44px Bold. Sub "It just can't be shown yet." at 19px, cream 75%.
- "Apple Health couldn't be read." (P-163), 17px.
- "Apps stay shielded until 5:30 PM.", 17px. The end time is always known.
- No "Carry it forward instead" (there is no readable gap to carry).
- The quiet action "Open Health settings", shown only when the read failed for permission. A transient read failure shows no action.

## E8c Restored past the end
- Hero: the delivered steps at 96px Bold ("4,500"), with the caption "of 8,000 steps delivered".
- Bar: 6px, cream 45% fill on a cream 15% track. Never red or green.
- Three body lines, 19px, 8px gap: "The time passed." / "It stays on the record." / "Your apps are open."
- "Done", a filled pill at cream 8%.

## B4 Fulfil, Philanthropy (P-165)
- A close X, top right.
- Hero: "$25" at 80px Bold, with the caption "to give".
- One row in the sunken panel: To / American Red Cross. No Amount row.
- Two body lines, 16px, 8px gap: "The gift opens on Every.org." / "Tithe never touches it."
- No deadline anywhere.
- A glass blue pill button: "Give now" (opens Every.org).
- A quiet action with a 44px hit area: "I already gave it". It records the obligation as attested, not verified.

Ruling to confirm: self-settle on Philanthropy. If struck, delete the quiet action; B4 then stays Carried until a verified path exists.

## Universal
- Every quiet text action has a 44px minimum hit area.
- One sentence per line in body copy (the doc says this is now in `CLAUDE.md`; it is not).
- Light-mode captures are still owed for all five screens (launch is dark-only, ruling 6).
