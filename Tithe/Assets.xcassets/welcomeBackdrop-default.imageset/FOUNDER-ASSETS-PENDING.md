# FOUNDER ASSETS PENDING — do not ship with this file present

This imageset is a PLACEHOLDER: a solid #1E1515 rectangle at 402x882, generated
so the R9 imagery-slot system was fully exercisable before the founder's art
landed. It is not art.

This slot (`welcomeBackdrop`) is **LIVE** — Screen1_Thesis renders it as the
welcome surface's full-bleed ground, so a member with no cached rotation sees
this rectangle. Do NOT hand a founder-walk or TestFlight build to anyone while
this file exists.

To finish:

1. Drop the real editorial PNG/JPG into this folder.
2. Point this imageset's `Contents.json` `filename` at it (and remove the
   placeholder PNG).
3. Delete this marker file.

The imageset name, the registry (`Tithe/Models/ImagerySlot.swift`), the service
and the component all stay exactly as they are — replacing the file is the only
step. (The six comp images are the intended defaults; they exceeded the build
agent's file-size ceiling and must come from the founder's imagery pipeline.)

Tracked in `.planning/PRE-SHIP-CHECKLIST.md`, Family 5 — Feature honesty.
