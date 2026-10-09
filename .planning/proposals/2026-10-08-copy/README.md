# P-184 and P-185 in the app: pictures (copy plan T4, register §T addendum 65)

All four: simulators, Debug builds, dark (the app is dark-only), text size 100% (`content_size large`),
fixture data through the live mapping. Taken by `capture.sh` (screenshots only, nothing tapped).

| Picture | Device | What it shows |
|---|---|---|
| `E7 reading, steps-only goal (P-176, unchanged)` | iPhone 17, iOS 26.2 | "Reading your steps." for a steps goal, as before |
| `E7 reading, steps and minutes goal (P-184)` | iPhone 17, iOS 26.2 | "Reading your movement." for 8,000 steps and 30 min |
| `Watch, Begin dimmed, apps not set up (unchanged words, now wraps)` | Apple Watch Series 11 46mm, watchOS 26.2 | the existing line, now shown whole |
| `Watch, Begin dimmed, Philanthropy stored (P-185, wraps)` | same | P-185, whole |

**Found while taking them (fixed in this branch):** the watch cut its caption to one line, so the
existing "Your apps aren't set up yet. That happens on the phone." showed only "Your apps aren't set
up yet...." The words were never rewritten; the caption now wraps (`fixedSize(horizontal: false,
vertical: true)`), pinned by `p185-truncated`.

**Still hers (not changed):** the dimmed Begin pill is drawn at 40% opacity, below "nothing under 55%";
P-185 wraps to three lines with "phone." alone on the last.

**Reviews (2026-10-09):** Swift review no blockers; accessibility review approves both. Both asked whether
the wrapped watch line clips on the smallest watch: `Watch 42mm, Philanthropy stored (P-185)` shows it
whole at standard text size. **Carried for her:** at larger watch text sizes the idle screen (a
non-scrolling stack) can clip; letting it scroll changes the layout, so it waits for her word. Also
carried: the dimmed Begin at 40% opacity (her 55% rule); the review's suggestion to build the watch
context through one pure function and test it as a property list.
