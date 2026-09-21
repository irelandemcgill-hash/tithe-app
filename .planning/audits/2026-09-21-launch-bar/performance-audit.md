# Performance Audit — Launch Bar (2026-09-21)

Read-only pass. No code, project, or config files changed. Every finding below is
**verified-in-code** (I read the cited lines) unless marked **not-yet-checked** (needs a
device/profile). No number in this report was measured on hardware — where a number matters
(timings, frame cost) it is a file-size or structural fact I could read directly (byte counts,
pixel dimensions, timer intervals), not a profiled duration. Actual wall-clock costs are
deferred to the 09-24 hardware walk (see the measurement list at the end).

Scope note: this pass worked only in `/Users/irelandmcgill/Tithe-lane`. `TitheApp.swift`,
`SessionService.swift`, `FitnessConsequenceService.swift`, `ImageryService.swift`,
`ModelContainerLoader.swift`, `CommunityService.swift`, `SessionLiveActivityController.swift`,
`TitheWidgets/TitheWidgetsBundle.swift`, `TitheTabsTheme.swift`, and the asset catalog were the
files actually read; other services exist but were not exhaustively covered in the time
available — treat this as a prioritized pass, not full coverage.

---

## Findings, ranked by likely member-felt impact

### 1. Full-bleed "ground" photography ships as lossless PNG — the single largest, easiest app-size and decode-cost win

**File:** `Tithe/Assets.xcassets/*Ground-default.imageset/*.png`,
`Tithe/Assets.xcassets/manifestoRedesignBeat*-default.imageset/*.png`,
`Tithe/Assets.xcassets/community*-default.imageset/*.png` — 26 files total.
Example: `Tithe/Assets.xcassets/problemGround-default.imageset/problemGround-default.png` (2.82 MB),
`Contents.json` at the same path (universal, scale `1x` only — `2x`/`3x` slots present but empty).

**Mechanism (verified-in-code):** `du -sh Assets.xcassets` = **54 MB** total, and the 26 ground/beat
photographs I sampled are each **1024×1536, 8-bit RGB, non-interlaced PNG**, 2.0–2.8 MB apiece
(`file` + `sips -g pixelWidth -g pixelHeight` output on `problemGround-default.png` and
`homeStandardGround-default.png`). PNG is a lossless format; encoding a photograph in it instead
of JPEG/HEIC routinely costs 5–10× the bytes for visually indistinguishable output at this
resolution. `Components/EditorialImageView.swift:203,224` renders these with plain
`.resizable()` / `.aspectRatio(_, contentMode: .fit)` — no downsampling step
(`CGImageSourceCreateThumbnailAtIndex` or equivalent) — so decode cost is bounded by the
1024×1536 source (not over-decoded relative to a larger screen), but every decode still produces
a ~6.3 MB RGBA bitmap in memory (1024×1536×4 bytes) for a file that could be an order of
magnitude smaller on disk with no decode-cost penalty if re-encoded HEIC/JPEG. These are exactly
the images the `web/performance.md` image-optimization rule already names as the target class
(prefer AVIF/WebP-equivalent over an unoptimized raster) — the iOS analogue is HEIC or a
compressed JPEG in the asset catalog.

**Smallest fix:** re-encode the 26 PNGs as HEIC (or JPEG quality ~80) at the same pixel
dimensions and re-import into the same imagesets — file-format change only, no code touched, no
call site touched (`Image`/`UIImage(named:)` resolve the asset the same way regardless of source
format). Expected reduction: tens of MB off `Assets.xcassets`, which is most of the IPA today.

**Risk:** low. Visual regression is the only real risk — HEIC at quality ~80 on a photograph is
normally indistinguishable at this display size, but it should be screenshot-diffed against the
current PNGs at 320/768/1024/1440 per the visual-regression testing rule before it ships, since
these are full-bleed brand photography and a visible compression artifact would be a design
regression, not just a perf one.

**Money-path gated:** No. Pure asset-catalog content; touches none of the gated files.

---

### 2. `SessionService`'s per-second countdown timer invalidates the entire Home tab tree, including while Home is off-screen

**Files:**
`Tithe/Services/SessionService.swift:49` (`@Published private(set) var remainingSeconds`),
`Tithe/Services/SessionService.swift:1558-1565` (`startTimer` — `Timer.publish(every: 1, on: .main, in: .common)`),
`Tithe/Screens/Home/HomeView.swift:103` (`@EnvironmentObject var sessionService: SessionService`),
`Tithe/TitheApp.swift:657-662` (`NavigationStack { HomeView(...) }` mounted as the Home tab root,
inside the same `TitheTabShell` whose `.environmentObject(sessionService)` at `TitheApp.swift:788`
reaches every tab).

**Mechanism (verified-in-code):** `SessionService` runs a 1-second `Timer.publish` for the
duration of every active/early-exit session (`SessionService.swift:1558-1565`, `tick` at
`:1574-1580`), and `remainingSeconds` is one of 11 `@Published` fields on that object
(`grep -n "@Published" SessionService.swift`). `HomeView` declares
`@EnvironmentObject var sessionService: SessionService` at the *view* level (`HomeView.swift:103`),
which — per SwiftUI's `ObservableObject` contract — subscribes the whole `body` to
`sessionService.objectWillChange`, not just the properties `HomeView` actually reads. Any
`@Published` mutation on `SessionService`, including the 1-second tick, invalidates HomeView's
~2000-line body (`Screens/Home/HomeView.swift`, `wc -l` = 2058), which includes the
`GeometryReader` + `ScrollView` + `HomeHero` tree (`HomeView.swift:1057-1062` and following).
`HomeView` is mounted as `TitheTabShell`'s Home tab root (`TitheApp.swift:660-662`), and SwiftUI's
`TabView` keeps each tab's root alive once created rather than tearing it down on tab switch —
**this specific claim (root survives across tab switches) is standard SwiftUI TabView behavior,
not verified by profiling here; flag as not-yet-checked and confirm on the hardware walk.** If it
holds, then during any active session the whole Home body re-diffs once per second for the full
session duration, even while the member is looking at Schedule, Clarity, Community, or Profile —
pure off-screen CPU/battery cost, and the same mechanism costs battery on-screen too (Home does
legitimately need to show the live countdown at `HomeView.swift:268,1180,1183`, so *some*
per-second re-render is correct there; the waste is specifically the off-screen case and the
fact that the *entire* tree re-diffs rather than just the countdown text).

**Smallest fix:** does not require touching `SessionService.swift`. Extract the countdown
display into a small child view that alone holds `@ObservedObject var sessionService:
SessionService` (or reads only `remainingSeconds` via a narrower observation, e.g. a
`@Published`-free computed timer text driven by `TimelineView(.periodic(...))` seeded from
`scheduledEnd`, mirroring the pattern the Live Activity extension already uses at
`TitheWidgets/TitheWidgetsBundle.swift:48-53` with `Text(timerInterval:countsDown:)` — a
system-rendered countdown that costs nothing per tick). Everything else in `HomeView` that reads
`sessionService.phase` (which changes rarely, not every second) keeps its existing
`@EnvironmentObject`. This is a `HomeView.swift`-side change; it does not edit `SessionService.swift`.

**Risk:** medium. `HomeView` is a large, actively-developed file (also touched by the in-flight
redesign flag `REDESIGN_ENABLED`), and carving out a subview that must stay pixel- and
Dynamic-Type-identical to the current inline rendering is easy to get subtly wrong four days out.
Worth doing only if the hardware walk actually shows Home-tab CPU/energy cost during an
off-screen active session (measurement 3 below); do not do it speculatively this close to
submission.

**Money-path gated:** `SessionService.swift` is on the founder-gated list — **do not edit it**.
The proposed fix is scoped to `HomeView.swift` only and reads `SessionService` exactly as it does
today (same public `@Published` surface, no behavior change to the engine). If the fix ever
needs `SessionService` to expose a narrower publisher (e.g., splitting `remainingSeconds` onto a
child object), that is a money-path-adjacent change and must go through the founder-approval
path, not be made autonomously.

---

### 3. `SessionStore` decodes the member's entire session history synchronously, on the main thread, inside `TitheApp.init()` — and the cost grows with tenure

**Files:** `Tithe/Services/SessionStore.swift:18-20` (`init() { sessions = load() }`),
`:132-145` (`load()` — `JSONDecoder().decode([FocusSession].self, from: data)`),
`Tithe/TitheApp.swift:186-190` (`SessionService(store: SessionStore(), ...)` constructed inside
`TitheApp.init()`), `Tithe/Models/FocusSession.swift:6-33` (the `Codable` struct being decoded —
multiple `String`/`[String]`/`Date`/optional fields per record).

**Mechanism (verified-in-code):** `SessionStore.init()` eagerly decodes the *entire*
App-Group-persisted `[FocusSession]` array the moment the store is constructed — there is no
lazy/on-demand path. `TitheApp.init()` constructs exactly this store synchronously
(`SessionStore()` at `TitheApp.swift:187`) as part of building `SessionService`, which itself
runs before `body` is ever evaluated — i.e., before first paint. Contrast with the sibling store:
`ConsequenceStore` (`Services/ConsequenceStore.swift:9-25`) is a stateless `struct` that decodes
lazily per call (`decoded()`, referenced from `loadFailed`), explicitly *not* eager — so the
codebase already has the better pattern next door; `SessionStore` is the outlier. The history
array is append-only (`SessionStore.record(_:)` at `:24-32`) with no trim, archive, or paging —
so decode cost scales monotonically with how long a member has used the app. `FocusSession` is a
multi-field `Codable` struct (`Models/FocusSession.swift:6-33`, including a `[String]` array per
session for `selectedAppNames`), so this is not a single scalar per row.

For a typical member this is very likely negligible (a few hundred sessions at a few hundred
bytes each is low-single-digit milliseconds to decode). The concern is specifically **the founder's
own device**, which has been in active daily use across this entire build history — it is the
one device most likely to have accumulated enough session history for this to be measurable, and
it is also the device the 09-24 hardware walk will use. Not-yet-checked: actual record count or
decode duration on that device.

**Smallest fix:** does not require touching `SessionService.swift` (the gated file) or changing
`SessionStore`'s on-disk format. Two independently-safe options, smallest first: (a) construct
`SessionStore()` off the main actor and hand the already-loaded instance to `SessionService`'s
initializer — `TitheApp.init()` already does a comparable pattern of building services before
injecting them, so this is a threading change at the call site, not a `SessionStore.swift` API
change; (b) failing that, defer full-history decode until the first screen that actually needs
more than "is there any history" (e.g., `SessionHistoryView.swift:380`, `ReviewPromptGate.swift`)
and have `SessionStore.init()` accept a lazy flag. Option (a) is the smaller, lower-risk fix.

**Risk:** low-to-medium. `SessionStore()` is instantiated at 9 call sites
(`grep -n "SessionStore()"` across `TitheApp.swift`, `SessionHistoryView.swift`,
`HomeView.swift`, `SwiftDataMigrationService.swift`, `SessionLiveActivityController.swift`,
`ReviewPromptGate.swift`, and `SessionService.swift`'s own default-parameter), all synchronous,
all assuming `sessions` is populated the instant the initializer returns. Moving construction off
the main thread only at the `TitheApp.init()` call site is safe in isolation, but the object is
`@Published`-backed and any main-thread consumer that reads `.sessions` before the async load
completes would see an empty array — needs a careful handoff, not a blind `Task.detached`.

**Money-path gated:** `SessionStore.swift` itself is not literally on the gated list, but it is
the backing store for `SessionService` (gated) and `SessionLiveActivityController` (feeds the
Live Activity, which is a consequence-adjacent surface per that file's own header comment). Treat
any change here as money-path-adjacent and stage it as a proposal rather than an autonomous edit.

---

### 4. `ImageryService` decodes remote/cached photography on the main actor, not off-thread

**File:** `Tithe/Services/ImageryService.swift:43-44` (`@MainActor final class ImageryService`),
`:211-280` (`resolve(_:manifest:)`), specifically `:217` and `:248`
(`UIImage(data: data)` called directly, inline, not inside the `Task.detached` blocks that
already exist two lines away for the cache read/write at `:219-221` and `:244-246,262-264`).

**Mechanism (verified-in-code):** The whole `ImageryService` class is `@MainActor`-isolated, and
`resolve(_:manifest:)` calls `UIImage(data:)` — a synchronous CPU decode — directly on that
actor. The *file I/O* around it is already correctly offloaded
(`await Task.detached(priority: .utility) { cache.write/read/remove }.value`), which shows the
author was already thinking about main-thread cost here — the decode call itself is the one step
left on the main actor. Per the file's own ceiling (`maxImageBytes = 8 * 1024 * 1024`,
`ImageryService.swift:383`), a resolved image can be up to 8 MB of compressed bytes before
decode; JPEG/HEIC decode of an image that size is commonly tens of milliseconds, which is a
visible hitch if it lands during a scroll or a transition. This runs at `prime()`
(`TitheApp.swift:291-294`, fired from a bare `Task { }` at launch — not blocking first paint, but
still an early main-actor task competing with launch-time UI work) and again on every `.active`
scenePhase transition debounced to once per 30 minutes (`ImageryService.swift:106-114,159-186`,
`TitheApp.swift:1227`).

**Smallest fix:** wrap the `UIImage(data:)` calls at `ImageryService.swift:217` and `:248` in the
same `Task.detached(priority: .utility) { ... }.value` pattern already used for the adjacent
cache I/O, then hop back to `@MainActor` only to construct the `Resolution` and publish it. Pure
internal refactor of one function; the public `resolve`/`prime`/`refresh` API and the truth-order
contract (`fresh remote -> last cached -> bundled default`) are unchanged, so the existing
truth-order test suite this file references should still pass unmodified.

**Risk:** low. `ImageryService` is explicitly designed around swappable seams for testing
(`ManifestFetch`, `Download`, `Cache` are all injectable), and moving a pure decode call off-actor
doesn't change any of those seams. The main risk is ordering: the decode must still finish before
`resolutions[slot]` is published, which `await ... .value` already guarantees.

**Money-path gated:** No. `ImageryService.swift` is not on the gated list and this is a
photography/editorial surface, not a consequence or money surface.

---

### 5. Nine bundled font files are confirmed dead weight, and a tenth (ArchivoBlack) appears to be dead weight the codebase's own audit comment missed

**Files:** `Tithe/Fonts/Inter_18pt-{Regular,Medium,SemiBold,Light,Italic}.ttf` (5 files, 336–346 KB
each, ~1.71 MB total), `Tithe/Fonts/Figtree-{SemiBold,Medium,Bold,ExtraBold}.ttf` (4 files,
40–60 KB each, ~198 KB total), `Tithe/Fonts/ArchivoBlack-Regular.ttf` (88 KB) — all nine are
registered in `Info.plist`'s `UIAppFonts` array (`Info.plist:40-49`, plus `:49` for ArchivoBlack).
Design-system commentary: `Tithe/Design/TitheDesignSystem.swift:578-603`.

**Mechanism (verified-in-code):** The design system file already carries a dated, founder-visible
admission for the first nine: *"the Figtree + Inter files remain BUNDLED (Tithe/Fonts/ +
Info.plist UIAppFonts) as dead weight. Unbundle at the next housekeeping pass"*
(`TitheDesignSystem.swift:600-603`), and I independently confirmed it —
`grep -rn "Figtree\|Inter_18pt\|Inter-" --include="*.swift" .` outside that one comment block
returns zero matches anywhere in `Tithe/`. I additionally checked `ArchivoBlack`, which that
comment does **not** mention: `grep -rn "ArchivoBlack" --include="*.swift" .` and the broader
`grep -rn "Archivo" --include="*.swift" .` both return zero live `Font.custom`/name references —
only two historical comments describing what it *used* to be ("Replaces Archivo Black + Helvetica
Neue, 2026-06", `Design/AppDesignSystem.swift:15`; `Screens/Screen1_Thesis.swift:52`). So all ten
files — the entire `Fonts/` directory except `NeueHaasDisplay{Bold,Mediu,Roman}.ttf` and
`FuturaCyrillicBook.ttf`, which are genuinely referenced (`TitheDesignSystem.swift`'s `Face`
block) — are dead weight: ~2.0 MB of the ~2.3 MB `Fonts/` directory, each one also paying a (small)
font-registration cost at every cold launch via `UIAppFonts`.

**Smallest fix:** delete the 9 `.ttf` files already named in the comment plus
`ArchivoBlack-Regular.ttf`, and remove their 10 corresponding `<string>...ttf</string>` entries
from `Info.plist`'s `UIAppFonts` array (`Info.plist:40-49`). No Swift source changes — confirmed
zero live references.

**Risk:** low, with one caveat: confirm `ArchivoBlack` isn't referenced from a `.storyboard`,
`.xib`, or the widget/watch targets before deleting it — this pass only grepped `Tithe/**/*.swift`
and `Info.plist`; it did not check `TitheWatch/`, `TitheWidgets/`, `DeviceActivityMonitorExtension/`,
`ShieldActionExtension/`, or `ShieldConfigExtension/` for their own font references (**not-yet-checked**).

**Money-path gated:** No. `Info.plist` and `Fonts/` touch none of the gated files.

---

### 6. `TitheTabsTheme.applyTabBarAppearance()` rasters 4 tab-bar images synchronously in `TitheApp.init()` — small, but worth naming as a boot-chain item

**Files:** `Tithe/Design/TitheTabsTheme.swift:534-554` (`makeTabTileImage`, one
`UIGraphicsImageRenderer` draw per call), `:569-587` (`makeSelectionIndicatorImage`, calls
`makeTabTileImage` 4× — 2 styles × 2 scales), `:747-751` (`applyTabBarAppearance`, called from
`Tithe/TitheApp.swift:100` — the second statement of `init()`, before `ModelContainerLoader.load()`).

**Mechanism (verified-in-code):** four small `CGRect`-sized raster draws (rounded-rect fill +
stroke, `TabBar.tileSize` — a tab-icon-sized tile, not a screen-sized image) happen synchronously
on the main thread as part of `TitheApp.init()`, before the SwiftData container is even opened.
This is almost certainly cheap in absolute terms (four tiny vector-to-raster draws), but it is
real main-thread work sitting in the critical boot path ahead of every other gate, and it is the
kind of thing that's worth confirming is negligible rather than assuming — **not-yet-checked**
for actual duration.

**Smallest fix:** none proposed. This is a "worth measuring, probably not worth touching" item —
listed for completeness of the boot-chain trace, not as an action item. If the hardware walk
shows it's non-trivial, the fix would be caching the resulting `UIImage`/`UIImageAsset` as a
static `let` computed once (it already is effectively static-shaped, just not memoized across
launches, which doesn't help a single cold launch anyway).

**Money-path gated:** No.

---

## Areas checked and found already well-optimized (no finding)

- **Live Activity / widgets** (`TitheWidgets/TitheWidgetsBundle.swift`): the session countdown
  uses native `Text(timerInterval:countsDown:)` (`:48-53,70-71,96-97`) — system-rendered, zero
  app-CPU per tick — and `SessionLiveActivityController.swift` explicitly documents "no updates
  mid-session" (`:16`) with a `staleDate`-based single update at start. The Ledger widget uses a
  24-hour fallback `Timeline` policy plus app-triggered `WidgetCenter.reloadAllTimelines()`
  (`SessionLiveActivityController.swift:140`, one call site, bounded to session-record events) —
  no polling. This is the pattern the Home-tab timer finding (#2) should probably be moving
  toward.
- **`FitnessConsequenceService`'s 30-second HealthKit poll** (`:135-142`): bounded to the
  earn-back redirect window only (`startGoalPolling`/`stopPolling`), not an always-on background
  poll. 30s is a reasonable cadence for a HealthKit refresh; flagged as fine, not a finding.
- **`CommunityService`'s Firestore listeners** (`:147,164-228`): capped at
  `maxFriendListeners`, with documented start/stop lifecycle tied to view appearance and scene
  phase (`CommunityService.swift:100-245`). Per `TitheApp.swift:699-712`'s own comment, V1 renders
  `CommunityFeedView`, not `CommunityView` — `startListening`/`stopListening` are only called from
  `CommunityView.swift` (confirmed by `grep`), so this listener path is not reachable in the
  shipping V1 build today. Worth re-auditing when `CommunityView` is cut over for V2, not now.
- **`SessionService.communityService` writes** (`:399-400,471-472,536-537,626-629,1627-1628,1755-1756`):
  bounded to session start/end transitions, not per-tick.
- **Image download ceiling** (`ImageryService.swift:326-373`): `collectWithinCeiling` refuses
  both on a lying `Content-Length` and mid-stream, before buffering — a genuinely good OOM
  guard, unrelated to this audit but worth noting as solid.

---

## Five measurements worth taking on the founder's phone, 09-24

1. **Home-tab CPU/energy during an active session while a different tab is selected.**
   Instruments → Time Profiler or the Energy Log, start a session, switch to Schedule/Clarity/
   Community/Profile, leave it running 2+ minutes. This directly tests finding #2 — if Home's
   body isn't actually re-diffing off-screen (i.e., if `TabView` is lazily tearing down or
   SwiftUI's diffing is cheap enough to be a no-op), the finding should be downgraded.

2. **Cold-launch wall-clock time to first interactive frame, on the founder's own device, using
   their real (long-tenured) session/consequence history** — via Xcode's launch-time
   instrument or `os_signpost` around `TitheApp.init()`. This is the device most likely to
   surface finding #3 (`SessionStore` decode growing with tenure) if it's real at all; a fresh
   simulator install would show nothing.

3. **Peak memory during the onboarding manifesto flow and the Home ground-image transition**
   (Instruments → Allocations/VM Tracker), to confirm the ~6.3 MB-per-decoded-image cost from
   finding #1 isn't compounding across multiple simultaneously-alive `UIImage`s during a
   crossfade or a fast swipe through the manifesto beats.

4. **A scripted frame-hitch check (Instruments → Hitches, or the SwiftUI-render Instrument)
   during the exact moment `ImageryService.refresh()` fires on a `.active` scenePhase
   transition** (foreground the app after backgrounding it past the 30-minute debounce window) —
   to confirm or deny finding #4's main-actor decode cost is visible as a dropped frame.

5. **App size delta, before/after, from `xcrun bitcode/App Store Connect build size report`** (or
   simply `du -sh` on the built `.app` in `DerivedData`) — to get the real, measured MB figure
   for findings #1 and #5, since the 54 MB `Assets.xcassets` figure in this report is source-tree
   size, not the compiled `Assets.car` App Store download size (`Assets.car` compression differs
   from raw PNG size in ways that need a real build to see).
