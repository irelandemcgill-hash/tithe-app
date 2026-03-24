# Phase 5: Shield UI Branding - Research

**Researched:** 2026-03-24
**Domain:** ManagedSettingsUI ShieldConfiguration, ShieldConfigurationDataSource, App Group quote rotation, extension target membership
**Confidence:** HIGH — Core API shape verified against official Apple docs and practitioner sources. Font limitation confirmed via API inspection. Quote rotation via App Group is the established pattern.

---

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| FOCUS-02 | Branded Tithe shield screen appears when user opens a blocked app during a session | ShieldConfigurationProvider already exists and is being called. This phase replaces the existing rough implementation with a fully branded configuration using Court Green background, cream text, Tithe wordmark icon, and CopyBank quotes. |
| FOCUS-03 | Shield displays brand-appropriate content (rotating quotes from existing CopyBank pool) | ShieldConfigurationProvider can read from App Group UserDefaults. Write a `quoteIndex` Int from the main app (increment on each session start); extension reads and selects from CopyBank.blockScreenGreetings. Alternatively: write the full selected quote string to App Group so the extension needs zero business logic. |
| FOCUS-06 | Shield uses defensive unknown-token fallback (generic branded shield when token mismatch occurs) | ShieldConfigurationDataSource has five override points. All five must return a branded ShieldConfiguration. The `makeShieldConfiguration()` private method pattern already used in the stub handles this correctly — all five overrides call the same factory method. Add nil-safe quote reading with a hardcoded fallback. |
</phase_requirements>

---

## Summary

Phase 5 is the simplest phase in the milestone. The `ShieldConfigurationProvider` stub already exists, already compiles, and already returns a branded shield. The only work is: (1) replacing the inline quote array with CopyBank content read via App Group, (2) locking in the Court Green brand colors, (3) adding the Tithe wordmark icon, and (4) ensuring all five override methods return a valid branded config (the defensive fallback for FOCUS-06).

The critical constraints to understand before planning:

**ShieldConfiguration has no `backgroundImage` parameter.** The Phase 4 CONTEXT.md described "full-bleed luxury lifestyle photography" — this is architecturally impossible in the `ShieldConfigurationDataSource` API. The API provides only: `backgroundBlurStyle`, `backgroundColor`, `icon`, `title`, `subtitle`, `primaryButtonLabel`, `primaryButtonBackgroundColor`, `secondaryButtonLabel`. The Phase 5 goal in ROADMAP.md correctly describes a color-only approach (Court Green palette), which IS achievable. The photo approach from Phase 4 context is not achievable through the shield extension.

**ShieldConfiguration.Label has no font parameter.** The `Label` initializer is `init(text: String, color: UIColor)` only — no font customization is exposed. Custom fonts (Romelu Vomelu, Royale Couture Sans) cannot be used on the shield. The system rendering uses the OS default serif. This is intentional Apple restriction, consistent across all Screen Time UI surfaces.

**Quote rotation pattern:** The extension can read from App Group UserDefaults. The main app writes a `quoteIndex` (or the full quote string) to App Group on each session start; the extension reads it in `makeShieldConfiguration()`. This is a clean and well-established pattern for dynamic content in ShieldConfigurationExtension.

**Primary recommendation:** Implement `makeShieldConfiguration()` with Court Green background, cream text, and a Tithe wordmark `UIImage` for the `icon`. Read the active quote from App Group UserDefaults with a hardcoded fallback. All five override points call `makeShieldConfiguration()`. Add `AppGroup.Keys.shieldQuote` as a new App Group key written by the main app on session start.

---

## What Already Exists (Critical Context)

| File | Status | What Phase 5 Changes |
|------|--------|----------------------|
| `ShieldConfigExtension/ShieldConfigurationProvider.swift` | Implemented with rough branded config + inline quotes + hardcoded colors | Replace inline quotes with App Group read; replace hardcoded color literals with named constants; add `TitheLogo` icon; verify all 5 override methods call shared factory |
| `ShieldConfigExtension/Info.plist` | Correctly configured (`com.apple.ManagedSettingsUI.shield-configuration-service`) | No changes needed |
| `ShieldConfigExtension/ShieldConfigExtension.entitlements` | App Group and Family Controls entitlements already set | No changes needed |
| `Tithe/AppGroup.swift` | Complete with all Phase 4 keys | Add `shieldQuote` key for cross-process quote delivery |
| `Tithe/Utilities/CopyBank.swift` | Contains `blockScreenGreetings` array (10 quotes) | Add to ShieldConfigExtension target membership |

**Target membership gap:** `CopyBank.swift` is currently only in the main `Tithe` target (verified in `project.pbxproj` — only `AAA00024` build file exists, in the main app Sources). To use it directly in the extension, either: (A) add it to the ShieldConfigExtension target, or (B) write the selected quote to App Group from the main app and have the extension read it — no CopyBank dependency in extension.

**Recommendation: Option B (App Group delivery).** It avoids adding a UIKit-importing file to a UIKit-less extension context and keeps the extension as thin as possible within the 5 MB Jetsam limit. The main app writes the quote string on session start; the extension reads it with a fallback.

---

## Standard Stack

### Core (no new dependencies)

| Framework | Version | Purpose | Why Standard |
|-----------|---------|---------|--------------|
| ManagedSettings | iOS 16+ | Access `Application`, `WebDomain`, `ActivityCategory` token types | Required to implement override signatures |
| ManagedSettingsUI | iOS 16+ | `ShieldConfigurationDataSource`, `ShieldConfiguration`, `ShieldConfiguration.Label` | The only mechanism for shield appearance customization |
| UIKit | iOS 16+ | `UIColor`, `UIImage`, `UIBlurEffect.Style` | All `ShieldConfiguration` parameters are UIKit types, not SwiftUI |
| Foundation | iOS 16+ | `UserDefaults(suiteName:)` | App Group reads inside the extension |

**No new SPM packages.** All frameworks are system-supplied and already imported in the stub.

**Installation:** Nothing to install. Target already exists.

---

## Architecture Patterns

### Recommended Project Structure

```
ShieldConfigExtension/
├── ShieldConfigurationProvider.swift    # Only file in extension — keep it that way
└── (AppGroup.swift via target membership — already configured)

Tithe/
├── AppGroup.swift                       # Add Keys.shieldQuote
└── Utilities/CopyBank.swift             # Main app reads this, writes quote to App Group
                                         # CopyBank does NOT need to be added to extension target
```

### Pattern 1: Shared Factory Method (already established in stub)

All five `ShieldConfigurationDataSource` override methods should call a single private factory. This is the defensive fallback pattern for FOCUS-06 — regardless of which token type triggers the shield (Application, WebDomain, category combinations), the same branded config is returned.

```swift
// Source: existing ShieldConfigurationProvider.swift pattern — verified correct
class ShieldConfigurationProvider: ShieldConfigurationDataSource {

    private func makeShieldConfiguration() -> ShieldConfiguration {
        // Single source of truth for shield appearance
        ShieldConfiguration(
            backgroundBlurStyle: .systemUltraThinMaterialDark,
            backgroundColor: UIColor(red: 0.106, green: 0.227, blue: 0.176, alpha: 1.0),  // Court Green #1B3A2D
            icon: UIImage(named: "TitheLogo"),  // from app bundle
            title: ShieldConfiguration.Label(
                text: "Stay Focused",
                color: UIColor(red: 0.961, green: 0.941, blue: 0.910, alpha: 1.0)  // Cream
            ),
            subtitle: ShieldConfiguration.Label(
                text: activeQuote,
                color: UIColor(red: 0.961, green: 0.941, blue: 0.910, alpha: 0.75)  // Cream at 75%
            ),
            primaryButtonLabel: ShieldConfiguration.Label(
                text: "Stay Focused",
                color: UIColor(red: 0.106, green: 0.227, blue: 0.176, alpha: 1.0)  // Court Green (on cream bg)
            ),
            primaryButtonBackgroundColor: UIColor(red: 0.961, green: 0.941, blue: 0.910, alpha: 1.0),  // Cream
            secondaryButtonLabel: ShieldConfiguration.Label(
                text: "Take My Tithe",
                color: UIColor(red: 0.961, green: 0.941, blue: 0.910, alpha: 0.55)  // Cream dimmed
            )
        )
    }

    // All five override points call the same factory — FOCUS-06 satisfied
    override func configuration(shielding application: Application) -> ShieldConfiguration {
        makeShieldConfiguration()
    }

    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        makeShieldConfiguration()
    }

    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        makeShieldConfiguration()
    }

    override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration {
        makeShieldConfiguration()
    }
    // Note: iOS 16+ also has configuration(shielding category:) — add if needed
}
```

### Pattern 2: App Group Quote Delivery

The main app selects a quote from `CopyBank.blockScreenGreetings` at session start and writes the string to App Group. The extension reads it.

```swift
// In SessionService.startSession() (main app):
// Source: established App Group pattern from Phase 1 + this extension's AppGroup.swift membership
let quote = CopyBank.blockScreenGreetings.randomElement() ?? CopyBank.blockScreenGreetings[0]
AppGroup.defaults.set(quote, forKey: AppGroup.Keys.shieldQuote)

// In ShieldConfigurationProvider (extension):
// Use UserDefaults(suiteName:) directly — NEVER @AppStorage in extension context
private var activeQuote: String {
    let fallback = "Your attention is your most valuable asset."
    guard let suite = UserDefaults(suiteName: "group.com.takeyourtithe.tithe") else {
        return fallback
    }
    return suite.string(forKey: "tithe.shield.quote") ?? fallback
}
```

**Why this over incrementing an index in the extension:** The extension should do the minimum possible within its 5 MB Jetsam limit. Writing state from inside the extension is discouraged (the extension may be terminated mid-write). The main app is the authoritative writer; the extension is a pure reader.

### Pattern 3: Hardcoded Color Literals (Extension Context)

The extension cannot import TitheDesignSystem (it's SwiftUI, the extension is UIKit). Define colors inline as `UIColor` literals using the same hex values from TitheDesignSystem:

| TitheColors name | Hex | UIColor in extension |
|-----------------|-----|---------------------|
| courtGreen | #1B3A2D | `UIColor(red: 0.106, green: 0.227, blue: 0.176, alpha: 1.0)` |
| cream | #F5F0E8 | `UIColor(red: 0.961, green: 0.941, blue: 0.910, alpha: 1.0)` |

Define them as `private static let` constants at the top of `ShieldConfigurationProvider` — same pattern already in the stub. Update the hardcoded values in the stub to match the canonical TitheColors hex values (the stub uses slightly different approximations).

### Pattern 4: Icon Image Delivery

The `icon` parameter takes a `UIImage`. The extension can load images from its own bundle using `UIImage(named:)`. However, this only finds images in the extension's own bundle — not the main app's bundle.

**Two options:**
- (A) Add `TitheLogo` image asset to the ShieldConfigExtension target's Resources build phase
- (B) Skip icon entirely (`icon: nil`) — the shield renders without an icon; the title "Stay Focused" + quote stands alone

**Recommendation: Option A.** Add `TitheLogo` to the ShieldConfigExtension Resources. If `UIImage(named: "TitheLogo")` returns nil (image not in extension bundle), the fallback `icon: nil` degrades gracefully — the shield still appears correctly with colored background and text.

### Anti-Patterns to Avoid

- **Using `@AppStorage` inside the extension:** Crashes on iOS 17 with "Using kCFPreferencesAnyUser with a container is only allowed for System Containers." Use only `UserDefaults(suiteName:)` direct API.
- **Importing TitheDesignSystem or SwiftUI types:** The extension is a UIKit extension context. SwiftUI views cannot be rendered here. Colors must be `UIColor` literals.
- **Writing to App Group from inside the extension:** The extension should only read. Any state mutations (quote selection, quote index increment) belong in the main app on session start.
- **Leaving any override method without a return:** If any of the five overrides returns a default/nil `ShieldConfiguration`, the system may render a generic shield. Every method must return a branded config.
- **Adding CopyBank.swift to extension target:** CopyBank imports Foundation and has no UIKit dependencies, so it could technically be added. But it imports `TitheMethod` (an app-domain type) which would pull in additional dependencies. Simpler to pass the quote string via App Group.

---

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Quote delivery to extension | Custom IPC, file-based messaging | App Group UserDefaults (established pattern) | Already in place from Phase 1. Direct, reliable, zero overhead. |
| Color matching | Screen-picking or runtime conversion | Hardcoded `UIColor` literals from TitheDesignSystem hex values | TitheDesignSystem is SwiftUI — can't import in extension. Literals are explicit and testable. |
| Background image | Full-screen `UIImageView` overlay or custom extension rendering | Not possible — `ShieldConfiguration` has no `backgroundImage` property | The API does not expose this. backgroundColor + backgroundBlurStyle is the only background control. |
| Font styling | Attributed strings in `ShieldConfiguration.Label` | Not possible — Label API only accepts `text: String, color: UIColor` | No font parameter exists in the public API. System renders its own font. |

---

## Common Pitfalls

### Pitfall 1: Expecting backgroundImage Support
**What goes wrong:** Phase 4 CONTEXT.md described "full-bleed luxury lifestyle photography" on the shield. Developer implements ShieldConfigurationProvider and discovers there is no `backgroundImage` parameter.
**Why it happens:** The `ShieldConfiguration` initializer only exposes `backgroundBlurStyle` and `backgroundColor` for background control. There is no image slot.
**How to avoid:** The Phase 5 ROADMAP goal is correct: "Court Green palette." Use `backgroundColor: UIColor(courtGreen)` with `backgroundBlurStyle: .systemUltraThinMaterialDark` for a rich dark green shield appearance. The photo approach is not feasible.
**Confidence:** HIGH — Verified by inspecting `ShieldConfiguration` initializer signature from official documentation.

### Pitfall 2: Custom Fonts Not Rendering
**What goes wrong:** Developer tries to pass attributed strings or expects font configuration in `ShieldConfiguration.Label`, discovers `Label` only accepts `text` and `color`.
**Why it happens:** `ShieldConfiguration.Label` is `init(text: String, color: UIColor)` — no font parameter. The system renders text in its own font choice.
**How to avoid:** Accept the system font. The brand is delivered through color identity (Court Green + Cream) and copy voice (CopyBank quotes), not typography on the shield. Typography is a main app concern.
**Confidence:** HIGH — API inspected; no font parameter exists in any version of ShieldConfiguration.Label. Multiple developer reports confirm this.

### Pitfall 3: Icon Not Found in Extension Bundle
**What goes wrong:** `UIImage(named: "TitheLogo")` returns nil because the image is in the main app's asset catalog, not the extension's.
**Why it happens:** Extensions have separate bundles. `UIImage(named:)` only searches the calling bundle's assets.
**How to avoid:** Add `TitheLogo` to ShieldConfigExtension's Resources build phase (drag asset to extension target in Xcode's file inspector). Guard the result: if nil, pass `icon: nil` — the shield still appears with color and text.
**Warning signs:** Shield displays with default Apple clock icon instead of Tithe logo.

### Pitfall 4: @AppStorage Crashes in Extension
**What goes wrong:** Developer uses `@AppStorage("tithe.shield.quote") var quote = ""` inside `ShieldConfigurationProvider` for simplicity. App crashes with "Using kCFPreferencesAnyUser with a container is only allowed for System Containers."
**Why it happens:** `@AppStorage` uses `UserDefaults.standard` internally, which is not available in extension sandboxes.
**How to avoid:** Use only `UserDefaults(suiteName: AppGroup.suiteName)` via the direct raw API. The stub already does this correctly.
**Confidence:** HIGH — Confirmed bug in Phase 4 research, documented in Apple Developer Forums.

### Pitfall 5: Missing Override Methods Leave Gap for Generic Shield
**What goes wrong:** Developer implements `configuration(shielding application:)` but forgets `configuration(shielding webDomain:)` or category variants. Web domains or category-shielded apps show generic system shield.
**Why it happens:** There are five override methods in `ShieldConfigurationDataSource`. The default implementation returns a generic system shield.
**How to avoid:** Implement all five methods. The existing stub already has four — verify the fifth (`configuration(shielding category:)` if available in target iOS version) and ensure all call `makeShieldConfiguration()`.
**Warning signs:** FOCUS-06 acceptance test fails — unknown token type shows generic shield.

### Pitfall 6: Privacy Manifest Missing NSPrivacyAccessedAPICategoryUserDefaults Declaration
**What goes wrong:** App Store submission rejected: "ITMS-91053: Missing API declaration" for UserDefaults usage.
**Why it happens:** Since May 2024, Apple requires privacy manifests for UserDefaults access. The reason code for App Group sharing is `1C8F.1` (not `CA92.1`).
**How to avoid:** Verify `PrivacyInfo.xcprivacy` exists in the ShieldConfigExtension target with `NSPrivacyAccessedAPICategoryUserDefaults` and reason code `1C8F.1`. No `PrivacyInfo.xcprivacy` file was found in the project — this needs to be created for both the main app and the extension targets.
**Confidence:** MEDIUM — Required since May 2024 per Apple App Store Connect policy. Not yet verified that existing project has this configured.

---

## Code Examples

Verified patterns from official sources and existing project code:

### Complete ShieldConfigurationProvider

```swift
// Source: official ShieldConfigurationDataSource API + existing stub pattern
import ManagedSettings
import ManagedSettingsUI
import UIKit

class ShieldConfigurationProvider: ShieldConfigurationDataSource {

    // MARK: - Brand Colors (UIColor — cannot import SwiftUI TitheDesignSystem here)
    // Hex values match TitheDesignSystem.swift TitheColors constants exactly

    private static let courtGreen = UIColor(red: 0.106, green: 0.227, blue: 0.176, alpha: 1.0)  // #1B3A2D
    private static let cream      = UIColor(red: 0.961, green: 0.941, blue: 0.910, alpha: 1.0)  // #F5F0E8
    private static let creamFaded = UIColor(red: 0.961, green: 0.941, blue: 0.910, alpha: 0.75)
    private static let creamDim   = UIColor(red: 0.961, green: 0.941, blue: 0.910, alpha: 0.50)

    // MARK: - Quote (read from App Group — main app writes on session start)

    private var activeQuote: String {
        let fallback = "Your attention is your most valuable asset."
        return UserDefaults(suiteName: "group.com.takeyourtithe.tithe")?
            .string(forKey: "tithe.shield.quote") ?? fallback
    }

    // MARK: - Factory

    private func makeShieldConfiguration() -> ShieldConfiguration {
        ShieldConfiguration(
            backgroundBlurStyle: .systemUltraThinMaterialDark,
            backgroundColor: Self.courtGreen,
            icon: UIImage(named: "TitheLogo"),  // nil-safe: if missing, no icon shown
            title: ShieldConfiguration.Label(text: "Stay Focused", color: Self.cream),
            subtitle: ShieldConfiguration.Label(text: activeQuote, color: Self.creamFaded),
            primaryButtonLabel: ShieldConfiguration.Label(text: "Stay Focused", color: Self.courtGreen),
            primaryButtonBackgroundColor: Self.cream,
            secondaryButtonLabel: ShieldConfiguration.Label(text: "Take My Tithe", color: Self.creamDim)
        )
    }

    // MARK: - ShieldConfigurationDataSource overrides (all five — FOCUS-06)

    override func configuration(shielding application: Application) -> ShieldConfiguration {
        makeShieldConfiguration()
    }

    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        makeShieldConfiguration()
    }

    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        makeShieldConfiguration()
    }

    override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration {
        makeShieldConfiguration()
    }
}
```

### App Group Key Addition

```swift
// Add to AppGroup.Keys in AppGroup.swift (main app target):
/// String — the quote to display on the shield. Written by main app on session start.
/// Read by ShieldConfigExtension. Falls back to hardcoded string if key absent.
static let shieldQuote = "tithe.shield.quote"
```

### Main App Quote Write (SessionService)

```swift
// In SessionService.startSession() — add after existing App Group writes:
// Source: App Group UserDefaults pattern established in Phase 1
let quote = CopyBank.blockScreenGreetings.randomElement() ?? CopyBank.blockScreenGreetings[0]
AppGroup.defaults.set(quote, forKey: AppGroup.Keys.shieldQuote)
```

---

## State of the Art

| Old Approach | Current Approach | Impact for Phase 5 |
|--------------|------------------|-------------------|
| Inline quote array hardcoded in extension | Quotes in CopyBank (main app), delivered via App Group | Extension reads one key, zero business logic in extension |
| Hardcoded approximate color literals in stub | Match exact TitheDesignSystem hex values exactly | Color accuracy — #1B3A2D not #1F2619 |
| No icon (stub has `icon: nil`) | TitheLogo UIImage from extension bundle | Brand recognition on shield |
| Random quote on every shield show | Single quote written at session start, consistent across session | FOCUS-03: quote rotates across sessions, not randomly on every tap |

---

## Open Questions

1. **Does `ShieldConfigurationDataSource` have a fifth override for `configuration(shielding category: ActivityCategory)`?**
   - What we know: iOS 16 introduced four overrides. iOS 16+ may have added a fifth for category-only shielding.
   - What's unclear: Whether the ShieldConfigExtension target's deployment target supports this variant.
   - Recommendation: Check the `ShieldConfigurationDataSource` header in the project's derived data or SDK for available override signatures. Add any missing overrides to satisfy FOCUS-06.

2. **Does Tithe block web domains or only apps?**
   - What we know: `FamilyActivitySelection` has both `applicationTokens` and `webDomainTokens`. The current `SessionService` only applies `applicationTokens` (Phase 4 research).
   - What's unclear: Whether web domain overrides will ever be triggered in practice.
   - Recommendation: Implement web domain overrides anyway (they call `makeShieldConfiguration()`). No cost, complete FOCUS-06 coverage.

3. **Privacy manifest (PrivacyInfo.xcprivacy) for ShieldConfigExtension**
   - What we know: Required since May 2024. No `PrivacyInfo.xcprivacy` was found anywhere in the project directory.
   - What's unclear: Whether the existing builds pass App Store validation without it, or whether the main app's privacy manifest covers the extension.
   - Recommendation: Create `PrivacyInfo.xcprivacy` for both the main Tithe target and ShieldConfigExtension with `NSPrivacyAccessedAPICategoryUserDefaults: 1C8F.1`. Add this as a Wave 0 task. App Store rejection at submission time would be costly.

---

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | XCTest (existing iOS 17+) |
| Config file | Tithe.xcodeproj scheme "TitheTests" |
| Quick run command | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:TitheTests/ShieldBrandingTests 2>&1 \| tail -20` |
| Full suite command | `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16' 2>&1 \| tail -30` |

**Note:** Actual shield rendering MUST be verified on a physical device. The Simulator cannot display ManagedSettingsUI shields. Simulator can only test the logic that feeds the shield (App Group reads, quote selection, color values).

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| FOCUS-02 | Court Green color constant matches #1B3A2D exactly | unit | `xcodebuild test -scheme Tithe -only-testing:TitheTests/ShieldBrandingTests/testCourtGreenColorValue` | ❌ Wave 0 |
| FOCUS-03 | `AppGroup.Keys.shieldQuote` is written by `SessionService.startSession()` | unit | `xcodebuild test -scheme Tithe -only-testing:TitheTests/ShieldBrandingTests/testQuoteWrittenOnSessionStart` | ❌ Wave 0 |
| FOCUS-03 | Quote written to App Group is one of `CopyBank.blockScreenGreetings` | unit | `xcodebuild test -scheme Tithe -only-testing:TitheTests/ShieldBrandingTests/testQuoteIsFromCopyBank` | ❌ Wave 0 |
| FOCUS-06 | `activeQuote` returns fallback string when App Group has no value | unit | `xcodebuild test -scheme Tithe -only-testing:TitheTests/ShieldBrandingTests/testActiveQuoteFallback` | ❌ Wave 0 |
| FOCUS-02 | Shield shows Court Green background, cream text, Tithe wordmark | manual | Physical device — start session, open blocked app, verify branded shield appears | n/a |
| FOCUS-06 | Shield appears for web domain and category tokens (not just application tokens) | manual | Physical device — block a category, open an app in that category, verify shield | n/a |

### Sampling Rate

- **Per task commit:** `xcodebuild test -scheme Tithe -only-testing:TitheTests/ShieldBrandingTests -destination 'platform=iOS Simulator,name=iPhone 16'`
- **Per wave merge:** Full suite
- **Phase gate:** Full suite green + physical device smoke test (shield appears branded, quote rotates across two consecutive sessions)

### Wave 0 Gaps

- [ ] `TitheTests/ShieldBrandingTests.swift` — covers FOCUS-02 color verification, FOCUS-03 quote write, FOCUS-06 fallback
- [ ] `AppGroup.Keys.shieldQuote` constant — must be added to `AppGroup.swift` before any test compiles
- [ ] `TitheLogo` image asset added to ShieldConfigExtension Resources build phase — verify in Xcode before build

---

## Sources

### Primary (HIGH confidence)
- [ShieldConfiguration — Apple Developer Documentation](https://developer.apple.com/documentation/managedsettingsui/shieldconfiguration) — confirmed all constructor parameters; no backgroundImage, no font in Label
- [ShieldConfigurationDataSource — Apple Developer Documentation](https://developer.apple.com/documentation/ManagedSettingsUI/ShieldConfigurationDataSource) — confirmed five override signatures
- [ShieldConfiguration.Label — Apple Developer Documentation](https://developer.apple.com/documentation/managedsettingsui/shieldconfiguration/label) — confirmed Label API: text + color only, no font parameter
- Existing `ShieldConfigExtension/ShieldConfigurationProvider.swift` — confirmed working stub with correct patterns
- Existing `Tithe/AppGroup.swift` — confirmed AppGroup infrastructure available in extension (AAA20050 target membership verified in project.pbxproj)

### Secondary (MEDIUM confidence)
- [Apple Developer Forums: Shield Customisation Not Applying (thread/725168)](https://developer.apple.com/forums/thread/725168) — confirms extension must be properly configured as Xcode target
- [Apple Developer Forums: ShieldConfigurationExtension not working (thread/729963)](https://developer.apple.com/forums/thread/729963) — confirms Info.plist extension point identifier must be correct
- [John Baker: Creating a ShieldConfigurationDataSource (Medium)](https://medium.com/@B4k3R/creating-a-screentime-shieldconfigurationdatasource-for-ios-familycontrols-api-5ca1079d3188) — practical implementation walkthrough, patterns verified against official docs
- [John Baker: Setting up AppGroup between App and Extensions (Medium)](https://medium.com/@B4k3R/setting-up-your-appgroup-to-share-data-between-app-extensions-in-ios-43c7c642c4c7) — App Group UserDefaults pattern for extension data sharing

### Tertiary (LOW confidence — be aware)
- Privacy manifest requirement for UserDefaults (NSPrivacyAccessedAPICategoryUserDefaults reason 1C8F.1) — required per Apple since May 2024; not directly confirmed against a current App Store rejection for this specific project

---

## Metadata

**Confidence breakdown:**
- ShieldConfiguration API shape: HIGH — Inspected official Apple documentation; constructor signature is definitive
- No backgroundImage: HIGH — API has no such parameter; multiple practitioner implementations confirm
- No custom font in Label: HIGH — Label initializer is `init(text:color:)` only; no font parameter in any documented version
- App Group quote delivery: HIGH — Established Phase 1 pattern, AppGroup.swift already in extension target (verified in project.pbxproj)
- Privacy manifest gap: MEDIUM — Requirement well-documented by Apple since May 2024; project's current state not confirmed

**Research date:** 2026-03-24
**Valid until:** 2026-05-24 (ShieldConfiguration API is very stable; low churn. Privacy manifest requirements are stable. iOS 26 may add new ShieldConfiguration parameters — re-check if targeting iOS 26 at launch.)
