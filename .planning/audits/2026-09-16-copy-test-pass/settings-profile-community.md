# Settings, Profile, Community and app chrome — three-question test

**Slice:** 121 strings · **Fail:** 5 · **Exempt:** 19 · **A11Y:** 8 · **Pass:** 89

Screens read in full before judging: `CommunityScreen.swift` (`commNormal` / `commQuiet`),
`ProfileScreen.swift` (the Settings-tab root), `SettingsScreens.swift`
(`setLinked` / `setPresets` / `setHistory` / `setData` / `setDelete`),
`TitheTabBar.swift`, and `Integration/RedesignCommunityMapping.swift`.

**This slice is mostly clean.** Four of the five failures are single lines; the surface as a whole
is doing the three tests' work well, because it is mostly rows — a label naming a destination plus
a value naming the member's current state is tests 1 and 2 in one cell, and there are sixty of
them. The failures cluster where the surface stops being rows and starts being prose: a screen
eyebrow, two section subs, and one section label.

---

## Failures

### Community (`CommunityScreen.swift`)

| string | constant + file:line | fails | why | recommendation |
|---|---|---|---|---|
| `This week` | `RedesignCommunityScreen.Copy.eyebrow`, `CommunityScreen.swift:256` (drawn `:96`) | 1, 2, 3 | The Bold-30 headline two lines below it is "Members, this week." — the member reads the same two words twice inside one header block, and the headline is the type anchor that names the room. The eyebrow carries nothing the headline does not. | **CUT** |
| `What members share lands here.` | `RedesignCommunityScreen.Copy.quietSub`, `CommunityScreen.swift:260` (drawn `:106-114`) | 1, 2 — and 3 is false, not marginal | Judged in the **quiet state**, where an empty-state instruction normally earns test 3. It does not here, because what it explains is not what the app does: the live feed is Tithe-authored editorial with `byline: nil` always (`RedesignCommunityMapping.swift:57, 63`, ruling T8), so nothing a member shares lands here. A line that passes test 3 only by describing a mechanic the code does not implement is a fail, not a pass. | **REWRITE** (intent: name what actually arrives on this surface and on what cadence — this is the substance of FD-72 / P-24, so it is founder-gated, not lane-writable) |
| `reclaiming right now` | `RedesignCommunityScreen.Copy.presenceCaption`, `CommunityScreen.swift:261` (drawn `:128`) | 2 (the test it claims), 1, 3 | It is the caption that makes the bare figure legible, so structurally it is the right line in the right place — but it states the wrong state. Verified in code, not taken from the research doc: the figure is `practicingThisWeek` (`CommunityFeedService.swift:141` → `practicingCount` `:119` → `RedesignCommunityMapping.presence` → the screen), gated on a **trailing-week** rollup whose own comment says "the number can no longer be called 'this week' in good faith" when stale (`CommunityModels.swift:59-78`), and the shipped CopyBank names it "Practicing This Week" (`CopyBank.swift:712`). "Right now" is untrue of a weekly aggregate. | **REWRITE** (intent: the caption names the window the number actually has — **this is exactly P-23, and the copy test independently reaches the same conclusion**) |

### Profile / Settings tab root (`ProfileScreen.swift`)

| string | constant + file:line | fails | why | recommendation |
|---|---|---|---|---|
| `Settings` (section label) | `RedesignProfileScreen.Copy.settingsLabel`, `ProfileScreen.swift:343` (drawn `:77`) | 1 | This is a test-1 failure that *inverts* test 1. The screen sets `activeTab = .settings` (`:49`) and draws the tab bar through `TitheTabSurface` (`:52`), so the word "Settings" is lit in the chrome as the name of the **whole surface** at the same moment it appears mid-column as the name of **five rows inside it**. One word, two scopes, one screen: the member cannot use it to tell where they are, which is the only job it has. The other three section labels ("Connected", "Open", "Your data") have no such collision. | **REWRITE** (intent: the section label names the group it heads — presets, defaults, rules, notifications — distinctly from the tab's own name; alternatively the tab's name changes, which is the larger decision) |

### Settings sub-screens (`SettingsScreens.swift`)

| string | constant + file:line | fails | why | recommendation |
|---|---|---|---|---|
| `What Tithe holds, and where it sits.` | `SettingsRecordScreen.sub(.setData)`, `SettingsScreens.swift:172` (drawn `:114-124`) | 1, 2, 3 | The founder's "definition" pattern, on a Settings screen. The headline directly above it is "Your data." (test 1, done). The four rows directly below it are each a label, a location and a limit — "App usage and shield activity / On device / Never leaves your iPhone" (`:229-242`). The sub describes the shape of the list the member is already looking at. It is the only one of the four record screens that carries a sub, and the other three read fine without one. | **CUT** |

---

## Policy and mechanic lines on this surface (for the cross-surface dedupe)

These state what the app will or will not do. Each passes locally; the controller owns whether a
second surface already says it. Flagged in descending order of how likely I think the collision is.

1. **The data-handling block is said TWICE inside this one slice, in two different wordings.**
   `ProfileScreen.swift:412-417` ("Your data" section, four rows) and
   `SettingsScreens.swift:229-242` (`setData`, four rows) cover the same four subjects with
   divergent copy:
   - Screen Time — "Read on this device. It never leaves it." **vs** "App usage and shield
     activity / On device / Never leaves your iPhone"
   - Health — "Steps, calories, minutes and workouts, read from Apple Health." **vs** "Health
     activity / On device / Steps and workouts, read when a Tithe is carried"
   - Transfers/bank — "Attested by you. Verified through Plaid." **vs** "Bank connection / Read
     only / Balances and transfers in, nothing out"

   Both blocks are EXEMPT and I am **not** recommending either be cut. The finding is that two
   privacy disclosures of the same facts, worded differently, is itself a compliance exposure —
   the Health pair in particular disagrees on *scope* ("calories, minutes and workouts" vs "steps
   and workouts") and on *when* ("read from Apple Health" vs "read when a Tithe is carried"). One
   canonical statement, with the Profile section pointing at it rather than restating it, is the
   shape I would propose. Recommendation on the pair: **DEDUPE** — routed to whoever owns the
   privacy copy, not to a copy cut.

2. **"Open Tithes survive this act."** Said twice, about two different acts, and both are needed:
   `SettingsScreens.swift:180` (unlink — "Unlinking removes the account Tithe watches. Open Tithes
   stay open.") and `:376-377` (delete — "Open Tithes are not cancelled by deleting."). Suspect a
   third statement on the link/unlink flow (`LinkConsentScreen.swift`, `LinkChooseScreen.swift`) or
   on the obligation screens. **DEDUPE** check only if a third exists; the two here are correct.

3. **"Balances and transfers in, nothing out"** (`SettingsScreens.swift:234`) and **"Attested by
   you. Verified through Plaid."** (`ProfileScreen.swift:416`) are money-rail scope statements. The
   counsel-locked link-consent copy very likely states the same read-only scope. **DEDUPE** check
   against `LinkConsentScreen.swift`.

4. **"This cannot be undone."** (`SettingsScreens.swift:378`). Irreversibility policy. Suspect the
   same phrase on any other destructive hold in the app.

5. **"Unlinking removes the account Tithe watches."** (`SettingsScreens.swift:180`) — the only
   place the non-destructiveness of unlinking is stated, per `10-settings.md`'s own note. If the
   controller finds it elsewhere, this is the occurrence to keep.

---

## Notable passes (the lines doing the most work)

1. **"Unlinking removes the account Tithe watches. Open Tithes stay open."**
   (`SettingsScreens.swift:180`) — the strongest test-3 pass in the slice. A member looking at two
   linked bank rows and an "Unlink both" button cannot deduce that their open obligations survive
   it, and the consequence of guessing wrong is money. Textbook "mechanics the member could not
   deduce."
2. **"Aug 24, stepped away"** (`SettingsScreens.swift:224`) — test 2, and the line that proves the
   voice law is load-bearing rather than decorative. It reports the same session as the rows above
   it ("38m reclaimed") and adds the one fact a history needs, without "incomplete" or "ended
   early" as a verdict.
3. **"A quiet place to write, and the hours to fill it."** (`ProfileScreen.swift:390`) — the
   member's own stated Future, read back to them under a "Your Future" kicker. Test 2 on the only
   piece of state on this screen that is not a number.
4. **"Your record, your schedule and your linked accounts are removed. Open Tithes are not
   cancelled by deleting."** (`SettingsScreens.swift:376-377`) — enumerates exactly what deletion
   reaches and, in the same breath, what it does not. Test 3, and it is the line that stops a
   member deleting their account to escape an obligation.
5. **"1,500 steps carried"** (`ProfileScreen.swift:353`) — test 2 in four words, in native units,
   on a row whose action is "Settle". Contrast with the failures above: this is what a row on this
   surface looks like when it is working.

---

## Notes and uncertainties

**1. The exempt category the dispatch expected is not in this slice.** The dispatch named
subscription management, privacy policy, terms and version rows as the exempt block to protect.
Those rows exist only in the **legacy** `Tithe/Screens/SettingsView.swift` (`:1258` Privacy Policy,
`:1264` Terms of Service, `:1275` Version) and none of them appears in the 121 rows I was given —
this slice is redesign-surface only. My 19 exempt strings are a different set: the two privacy
disclosure blocks and the account-deletion copy. **If the legacy Settings rows are meant to be in
this pass, they are unaudited by me and by anyone** — worth the controller checking whether another
slice picked them up, because a redesign-only register means the shipped Settings screen's strings
were never enumerated.

**2. The slice under-enumerates `setPresets` by three strings.** Code at
`SettingsScreens.swift:213-217` carries three rows; the CSV carries "Morning routine / 1h 30m /
6 apps shielded", "Deep work / 14 apps shielded", "8 apps shielded" — **"3h", "Gym" and "1h" are
missing**. All three would have passed (test 2), so it does not move my counts materially, but it
means 121 is not the true string count for this surface and the extraction has a gap.

**3. Two CSV rows are one rendered string.** Rows for `SettingsScreens.swift:376` and `:377` are
the two halves of a single concatenated `Copy.sub`. I judged and exempted them as one line but
counted them as the two rows I was given, so the exempt figure of 19 is two higher than the number
of distinct rendered strings.

**4. Where I agree and disagree with FD-72 / P-23 / P-24.**
- **P-23 (presence caption): the test independently reaches the same finding**, and I would put it
  higher than "proposed". I verified the mechanism in code rather than accepting the research doc:
  `practicingThisWeek` is a trailing-week rollup and the caption says "right now". This is the only
  string in 121 that states a member-visible fact incorrectly.
- **P-24 (editorial cadence line): the test does NOT endorse adding it to `commNormal`.** A cadence
  line on a populated feed is test-3 material only if the member cannot infer it, and on a screen
  already headed "This week" with three pieces on it, they largely can. Where the test *does* want
  it is the **quiet state**, where it would replace the failing "What members share lands here." —
  i.e. P-24's content, at commQuiet's location, rather than as an extra line on both states. Adding
  it to `commNormal` as well would create a third "this week" on a screen that already has two.
- **FD-72 (the "Members, this week." header over Tithe-authored pieces): the test is neutral.** The
  headline passes test 1 as the screen's room-namer regardless of who authored the pieces. FD-72's
  concern is truthfulness of attribution, which is a different axis from this test and should not
  be resolved by it. **KEEP (marginal)** pending FD-72.
- **FD-72's third limb (the piece's title is spent on the photograph's alt text) is confirmed
  in code.** `RedesignCommunityMapping.swift:62` passes `post.title` as `alt:` and `post.body` as
  `line:` — so the title reaches VoiceOver only and never the screen. I marked the three fixture
  alt strings `A11Y` and did not fail them, because for a VoiceOver member the alt is doing real,
  non-redundant work. But the controller should know the visual surface is currently title-less by
  construction, not by omission.

**5. "A member" never renders on the live path.** `RedesignCommunityScreen.Fixture.nameFallback`
(`:302`, FD-8) is exercised only by the fixture route; `RedesignCommunityMapping.items` sets
`byline: nil` unconditionally (`:63`, ruling T8), which omits the micro label entirely. It is
founder-ruled copy that no member will see until the feed carries authors. Not counted as a
failure — the test judges lines the member reads — but it is dead on the shipped path and the
register should probably say so.

**6. `community-<post.slug>` is not member-facing copy.** Row at
`RedesignCommunityMapping.swift:60` is an asset-catalog key, not a string any member reads. Counted
as a pass so as not to manufacture a cut, but it should not be carrying a register row at all.

**7. Two marginal calls I declined to fail, flagged so the controller can overrule.**
- **"Show where yours went."** (`CommunityScreen.swift:262`) — it sits beside a "Share" tag and
  tells the member what they would be sharing, which "Share" alone does not. That is a real test-3
  increment, so **KEEP (marginal)**. But "yours" has no antecedent anywhere on the Community screen
  — nothing on this surface says "time" — so the line is doing its job elliptically.
- **"Defaults" / "Open"** (`ProfileScreen.swift:402`, `:342`) — both are bare nouns. Per the
  dispatch's rule I passed both as navigation and as a section name over state-bearing rows
  ("60 min, 6 apps"; "Fitness balance / 1,500 steps carried"). **Do not cut navigation** held here.

**8. One semantic oddity that is not a copy-test failure.** `setLinked`'s primary CTA is "Relink"
(`SettingsScreens.swift:187`) on a screen whose two rows both show healthy linked accounts. It
passes test 1 — it names an act — but it implies a broken state the screen does not show. Raised as
an IA/state observation, not as a cut.

**9. The Profile settings rows and the Settings sub-screen headlines do not correspond.** Profile
offers "Redirect destinations", "Defaults", "Shield rules", "Worthy habits", "Notifications"
(`:400-408`); the sub-screens are headed "Linked accounts.", "Presets.", "History.", "Your data."
(`:161-168`). No Profile row names three of those four destinations, and the rows are fixture
closures (`rowAction`) so nothing is wired yet. Test 1 is about to be tested by whatever wiring
lands; worth a look then, not a finding now.
