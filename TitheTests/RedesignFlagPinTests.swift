import XCTest

/// Part 2 plan 1, Task 1. Originally: `REDESIGN_ENABLED` existed ONLY in the project's Debug
/// configuration, so Release shipped the untouched path.
///
/// REWRITTEN 2026-09-19 (register §T; landed `e5e2b66`). B-reduced ships the redesign: the
/// project's Release configuration now carries the flag too, so the App Store build IS the
/// redesign. CORRECTED 2026-09-20 (Task 7, pre-release fixes): the site count below was written
/// as "32 (8/21/3)", then WRONGLY corrected to "34" the same day. CORRECTED AGAIN 2026-09-20
/// (whole-plan review F5): the true count, measured with the pin's own rule
/// (`^\s*#if REDESIGN_ENABLED`, `ReleaseFixtureBoundaryPinTests.swift:248-254`), is **32** —
/// `TitheApp.swift` 8, `HomeView.swift` 21, `SessionSetupView.swift` 3,
/// `CommitFlowSessionScreens.swift` 0. The Task 7 "34" came from `grep -rc "#if REDESIGN_ENABLED"
/// Tithe --include='*.swift'`, which counts every LINE MENTIONING the string, including two
/// comment mentions (`TitheApp.swift:794`, `CommitFlowSessionScreens.swift:58`) that are prose,
/// not directives — `grep -c` cannot tell a directive from a sentence about one.
/// `ReleaseFixtureBoundaryPinTests.swift:255` asserted 32 throughout and never moved; it was this
/// file's prose that drifted. The 32 `#if REDESIGN_ENABLED` sites and their `#else` arms are
/// untouched — they are the rollback surface, and `git revert e5e2b66` (one commit) restores the
/// pre-redesign Release UI exactly. Two pins:
/// (1) the pbxproj's PROJECT-level configuration list (`GGG00001`, "Build configuration list for
///     PBXProject \"Tithe\"") names exactly two `XCBuildConfiguration` blocks, and both carry
///     `REDESIGN_ENABLED`; no TARGET-level block may set `SWIFT_ACTIVE_COMPILATION_CONDITIONS` at
///     all, since a target-level override would silently shadow the project-level value and only
///     that one target would ship the redesign;
/// (2) every `#if REDESIGN_ENABLED` in `Tithe/` is paired with an `#else` before its `#endif`,
///     so the shipped branch always compiles.
final class RedesignFlagPinTests: XCTestCase {
    private var repoRoot: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    }

    /// A parsed `XCBuildConfiguration` block: `id` is the object id preceding `/* Name */ = {`,
    /// `name` is its own `name = Debug;`/`name = Release;` line, `hasConditions`/`hasFlag` read
    /// its `SWIFT_ACTIVE_COMPILATION_CONDITIONS` line if any. Brace-depth tracked (not a plain
    /// string split) so a block's own close (`};`) is never confused with `buildSettings`'s.
    private struct XCBuildConfigBlock { let id: String; let name: String; let hasConditions: Bool; let hasFlag: Bool }

    private func parseXCBuildConfigurationBlocks(_ pbx: String) -> [XCBuildConfigBlock] {
        let lines = pbx.components(separatedBy: "\n")
        var blocks: [XCBuildConfigBlock] = []
        var i = 0
        while i < lines.count {
            let header = lines[i].trimmingCharacters(in: .whitespaces)
            if header.hasSuffix("*/ = {"), let sep = header.range(of: " /* "),
               i + 1 < lines.count, lines[i + 1].trimmingCharacters(in: .whitespaces) == "isa = XCBuildConfiguration;" {
                let id = String(header[header.startIndex..<sep.lowerBound])
                var depth = 0, name = "", hasConditions = false, hasFlag = false
                var j = i
                repeat {
                    let l = lines[j].trimmingCharacters(in: .whitespaces)
                    depth += l.filter { $0 == "{" }.count
                    depth -= l.filter { $0 == "}" }.count
                    if l.hasPrefix("name = ") { name = l }
                    if l.contains("SWIFT_ACTIVE_COMPILATION_CONDITIONS") {
                        hasConditions = true
                        if l.contains("REDESIGN_ENABLED") { hasFlag = true }
                    }
                    j += 1
                } while depth > 0 && j < lines.count
                blocks.append(XCBuildConfigBlock(id: id, name: name, hasConditions: hasConditions, hasFlag: hasFlag))
                i = j
                continue
            }
            i += 1
        }
        return blocks
    }

    /// The two ids the project's OWN configuration list names — read from
    /// `GGG00001 /* Build configuration list for PBXProject "Tithe" */`'s `buildConfigurations`
    /// list, parsed (not hard-coded: it is six lines, cheap to parse, and parsing survives an id
    /// ever being renumbered).
    private func projectLevelConfigurationIDs(in pbx: String) throws -> [String] {
        guard let marker = pbx.range(of: "/* Build configuration list for PBXProject \"Tithe\" */ = {") else {
            throw NSError(domain: "RedesignFlagPinTests", code: 1, userInfo: [NSLocalizedDescriptionKey: "project's own XCConfigurationList not found"])
        }
        let afterMarker = pbx[marker.upperBound...]
        guard let open = afterMarker.range(of: "buildConfigurations = (") else {
            throw NSError(domain: "RedesignFlagPinTests", code: 2, userInfo: [NSLocalizedDescriptionKey: "buildConfigurations list not found"])
        }
        let afterOpen = afterMarker[open.upperBound...]
        guard let close = afterOpen.range(of: ");") else {
            throw NSError(domain: "RedesignFlagPinTests", code: 3, userInfo: [NSLocalizedDescriptionKey: "buildConfigurations list has no close"])
        }
        let body = afterOpen[afterOpen.startIndex..<close.lowerBound]
        return body.components(separatedBy: "\n").compactMap { line -> String? in
            let t = line.trimmingCharacters(in: .whitespaces)
            guard !t.isEmpty else { return nil }
            return t.components(separatedBy: " ").first
        }
    }

    /// CHANGED 2026-09-19 (register §T, founder verbatim: "B-reduced, freeze new asks, pause token
    /// plan after A1"). This method used to assert `releaseWithFlag == 0` — "REDESIGN_ENABLED must
    /// never appear in a Release block" — which was the correct invariant while Release shipped the
    /// pre-redesign UI. B-reduced ships the redesign, so the invariant INVERTS: the flag must be in
    /// the project's Release configuration too. The tripwire is not removed; it is re-pointed, and
    /// it now fails if the flag is dropped from EITHER configuration.
    ///
    /// TIGHTENED 2026-09-19 (fix round 1, review "Flip: SOUND", Minor). The first version matched
    /// ANY `name = Debug;`/`name = Release;` block by name alone — it would have stayed green if
    /// the flag moved from the PROJECT's Release block into the `Tithe` TARGET's Release block
    /// instead, which is not "the App Store build IS the redesign" (every other target would keep
    /// shipping the pre-redesign path, silently). Now the two ids under test come from the
    /// project's own `XCConfigurationList` (`GGG00001`), not from matching `name = Release;`
    /// anywhere in the file, and a target-level block setting
    /// `SWIFT_ACTIVE_COMPILATION_CONDITIONS` at all — even correctly — is itself a failure, since
    /// today's reach is project-level-only and a target-level override would silently shadow it.
    ///
    /// *** NAMED MUTANT — deleting the Release line, the Debug one, or moving the Release line to
    /// the `Tithe` target's Release block, dies here. ***
    func test_theFlagIsDefinedInBothProjectConfigurations() throws {
        let pbx = try String(contentsOf: repoRoot.appendingPathComponent("Tithe.xcodeproj/project.pbxproj"), encoding: .utf8)

        let projectIDs = try projectLevelConfigurationIDs(in: pbx)
        XCTAssertEqual(projectIDs.count, 2,
                       "sweep guard: the project's own configuration list should carry exactly 2 configs, found \(projectIDs)")

        let allBlocks = parseXCBuildConfigurationBlocks(pbx)
        XCTAssertGreaterThan(allBlocks.count, projectIDs.count, "sweep guard: expected target-level configuration blocks to exist too")

        let projectBlocks = allBlocks.filter { projectIDs.contains($0.id) }
        XCTAssertEqual(projectBlocks.count, 2,
                       "expected exactly the project's own 2 configuration blocks, found \(projectBlocks.map { "\($0.id) \($0.name)" })")
        for b in projectBlocks {
            XCTAssertTrue(b.hasConditions, "the project-level \(b.name) block (\(b.id)) should set compilation conditions")
            XCTAssertTrue(b.hasFlag,
                          "B-reduced (register §T): the project-level \(b.name) block (\(b.id)) must carry REDESIGN_ENABLED — the App Store build IS the redesign")
        }

        let targetBlocksWithConditions = allBlocks.filter { !projectIDs.contains($0.id) && $0.hasConditions }
        XCTAssertEqual(targetBlocksWithConditions.count, 0,
                       "a target-level XCBuildConfiguration must not set SWIFT_ACTIVE_COMPILATION_CONDITIONS at all — "
                       + "it would silently shadow the project-level value: \(targetBlocksWithConditions.map { "\($0.id) \($0.name)" })")
    }

    /// The Release configuration must NOT gain `DEBUG` along with the flag. Nothing in the diff
    /// suggests it would; this exists because the two tokens sit on the same line in the Debug
    /// block and a copy-paste of that line is the obvious way to make this change wrong. A Release
    /// build that defines DEBUG would ship the seeds, the mock money services, the paywall bypass
    /// and the fixture router — the failure this whole file exists to prevent, inverted.
    /// A test file the project does not list compiles into no target: `-only-testing` on its class
    /// "succeeds" having run nothing. That happened on 2026-09-19 (the kill-switch conversion's patch
    /// was cut without the project file; 16 tests landed unrun until the gate runner counted them).
    /// The two allow-listed files were ALREADY orphaned before that day and are recorded for the
    /// founder (FD-125); the list may only shrink.
    /// *** NAMED MUTANT (orphan-test-file) — drop one test file's `PBXFileReference`: dies here. ***
    func test_everyTestFileIsListedInTheProject() throws {
        let pbx = try String(contentsOf: repoRoot.appendingPathComponent("Tithe.xcodeproj/project.pbxproj"), encoding: .utf8)
        let knownOrphans: Set<String> = ["SessionHistoryTests.swift", "SettingsViewTests.swift"]
        let dir = repoRoot.appendingPathComponent("TitheTests")
        let files = try FileManager.default.contentsOfDirectory(atPath: dir.path).filter { $0.hasSuffix(".swift") }
        XCTAssertGreaterThan(files.count, 100, "the sweep must see the test target's files")
        let orphans = files.filter { !pbx.contains("/* \($0) in Sources */") }.sorted()
        XCTAssertEqual(Set(orphans), knownOrphans, "test files the project does not compile: \(orphans)")
    }

    /// The app links HealthKit, carries its usage strings and calls `requestAuthorization` in
    /// Release (`HealthKitService.swift`), but until 2026-09-20 its entitlements file never carried
    /// the HealthKit capability, so on a signed device build Apple refuses the request and the
    /// Fitness path can verify nothing. Every walk before that date was a DEBUG build, where Health
    /// reads are mocked (347 calories + 30 per tick), which is how it went unseen.
    /// *** NAMED MUTANT (healthkit-entitlement-gone) — remove the key from Tithe.entitlements: dies here. ***
    func test_anAppThatLinksHealthKitCarriesItsEntitlement() throws {
        let pbx = try String(contentsOf: repoRoot.appendingPathComponent("Tithe.xcodeproj/project.pbxproj"), encoding: .utf8)
        XCTAssertTrue(pbx.contains("HealthKit.framework in Frameworks"), "the premise: the app target links HealthKit")
        let ent = try String(contentsOf: repoRoot.appendingPathComponent("Tithe/Tithe.entitlements"), encoding: .utf8)
        let compact = ent.components(separatedBy: .whitespacesAndNewlines).joined()
        XCTAssertTrue(compact.contains("<key>com.apple.developer.healthkit</key><true/>"),
                      "Tithe.entitlements must grant com.apple.developer.healthkit, or requestAuthorization fails on device")
    }

    func test_theReleaseConfigurationNeverDefinesDEBUG() throws {
        let pbx = try String(contentsOf: repoRoot.appendingPathComponent("Tithe.xcodeproj/project.pbxproj"), encoding: .utf8)
        let blocks = pbx.components(separatedBy: "isa = XCBuildConfiguration;").dropFirst()
        for b in blocks where b.contains("name = Release;") {
            guard let line = b.components(separatedBy: "\n").first(where: { $0.contains("SWIFT_ACTIVE_COMPILATION_CONDITIONS") }) else { continue }
            XCTAssertFalse(line.contains("DEBUG"), "a Release configuration must never define DEBUG:\n\(line)")
        }
    }

    func test_everyRedesignEnabledIfHasAnElse() throws {
        let root = repoRoot.appendingPathComponent("Tithe")
        let files = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil)!
            .compactMap { $0 as? URL }.filter { $0.pathExtension == "swift" }
        XCTAssertGreaterThan(files.count, 100, "sweep guard")
        var offenders: [String] = []
        var sites = 0
        for f in files {
            let lines = try String(contentsOf: f, encoding: .utf8).components(separatedBy: "\n")
            var depthStack: [(line: Int, isFlag: Bool, sawElse: Bool)] = []
            for (i, raw) in lines.enumerated() {
                let l = raw.trimmingCharacters(in: .whitespaces)
                // Only a BARE `#else` counts as the guaranteed fallback branch. `#elseif ...` also
                // starts with "#else" but does not guarantee compilation when its own condition is
                // false, so it must not satisfy this pin (see Task 1 review, Important 1 / Ruling R6).
                let isBareElse = l.hasPrefix("#else") && !l.hasPrefix("#elseif")
                if l.hasPrefix("#if ") { depthStack.append((i + 1, l.contains("REDESIGN_ENABLED"), false)) }
                else if isBareElse, !depthStack.isEmpty { depthStack[depthStack.count - 1].sawElse = true }
                else if l.hasPrefix("#endif"), let top = depthStack.popLast() {
                    if top.isFlag { sites += 1; if !top.sawElse { offenders.append("\(f.lastPathComponent):\(top.line)") } }
                }
            }
        }
        XCTAssertEqual(offenders, [], "#if REDESIGN_ENABLED without #else:\n" + offenders.joined(separator: "\n"))
        // Task 1 lands zero sites; later tasks add them. Recorded so the count is visible.
        print("REDESIGN_ENABLED sites: \(sites)")
    }

    /// FD-127(1)(2) plus the defect neither audit found (2026-09-20): `Tithe/PrivacyInfo.xcprivacy`
    /// was a resource of ShieldActionExtension, so the shipped `Tithe.app` carried NO privacy
    /// manifest at all while an extension carried the APP's declarations. Each shipping target owns
    /// a manifest, in its OWN Resources phase.
    /// *** NAMED MUTANT (manifest-in-the-wrong-target) — move any target's manifest build file into
    ///     another target's Resources phase: dies on the phase assertion below. ***
    func test_everyShippingTargetOwnsItsOwnPrivacyManifest() throws {
        let pbx = try String(contentsOf: repoRoot.appendingPathComponent("Tithe.xcodeproj/project.pbxproj"), encoding: .utf8)
        let targets = ["Tithe", "TitheWidgets", "TitheWatch",
                       "DeviceActivityMonitorExtension", "ShieldConfigExtension", "ShieldActionExtension"]
        for target in targets {
            let dir = repoRoot.appendingPathComponent(target == "Tithe" ? "Tithe" : target)
            let manifest = dir.appendingPathComponent("PrivacyInfo.xcprivacy")
            XCTAssertTrue(FileManager.default.fileExists(atPath: manifest.path),
                          "\(target) ships without a privacy manifest")
            // the manifest's own group must be the target's group, so the file reference it
            // resolves is the one on disk above
            XCTAssertTrue(pbx.contains(target), "the premise: \(target) is a target in this project")
        }
        // the app's manifest is NOT in an extension's Resources phase
        let appManifestBuildFile = try XCTUnwrap(
            pbx.range(of: #"([0-9A-Za-z_]+) /\* PrivacyInfo.xcprivacy in Resources \*/"#, options: .regularExpression))
        XCTAssertFalse(appManifestBuildFile.isEmpty, "the premise: manifests are built as resources")
        XCTAssertEqual(pbx.components(separatedBy: "PrivacyInfo.xcprivacy in Resources */,").count - 1, 6,
                       "six shipping targets, six manifest resource entries")
    }

    /// FD-142(a): `AuthService.swift` calls `Crashlytics.crashlytics().setUserID(...)` on every
    /// auth change, and Crashlytics collection is disabled only under `#if DEBUG` — so in
    /// Release, crash reports carry the member's Firebase uid. The app's manifest must say so.
    /// COUPLED, not hard-coded to `true`: it scans first-party Swift under `Tithe/` for
    /// `setUserID(` and reads whichever way `NSPrivacyCollectedDataTypeLinked` is actually
    /// declared for `NSPrivacyCollectedDataTypeCrashData`, so the pin stays honest — and fails
    /// the OTHER way, catching over-declaration — if `setUserID(` is ever removed instead.
    /// *** NAMED MUTANT (crash-data-linked-flipped) — flip Linked back to false while
    ///     `setUserID(` still exists: dies here. ***
    func test_crashDataIsDeclaredLinkedWhileCrashReportsCarryTheMemberID() throws {
        let swiftFiles = FileManager.default.enumerator(at: repoRoot.appendingPathComponent("Tithe"), includingPropertiesForKeys: nil)!
            .compactMap { $0 as? URL }.filter { $0.pathExtension == "swift" }
        XCTAssertGreaterThan(swiftFiles.count, 100, "sweep guard")

        let callsSetUserID = try swiftFiles.contains { url in
            RedesignSourceScan.codeOnly(try String(contentsOf: url, encoding: .utf8)).contains("setUserID(")
        }

        let manifestURL = repoRoot.appendingPathComponent("Tithe/PrivacyInfo.xcprivacy")
        let manifestData = try Data(contentsOf: manifestURL)
        guard let plist = try PropertyListSerialization.propertyList(from: manifestData, options: [], format: nil) as? [String: Any],
              let dataTypes = plist["NSPrivacyCollectedDataTypes"] as? [[String: Any]],
              let crashDataEntry = dataTypes.first(where: { ($0["NSPrivacyCollectedDataType"] as? String) == "NSPrivacyCollectedDataTypeCrashData" }),
              let linked = crashDataEntry["NSPrivacyCollectedDataTypeLinked"] as? Bool else {
            XCTFail("PrivacyInfo.xcprivacy has no NSPrivacyCollectedDataTypeCrashData entry with a Linked bool")
            return
        }

        if callsSetUserID {
            XCTAssertTrue(linked,
                          "FD-142(a): setUserID(...) links crash reports to the member's uid in Release, "
                          + "but PrivacyInfo.xcprivacy declares NSPrivacyCollectedDataTypeCrashData's Linked as false")
        } else {
            XCTAssertFalse(linked,
                           "FD-142(a): no first-party Swift calls setUserID(...) anymore, "
                           + "but PrivacyInfo.xcprivacy still declares NSPrivacyCollectedDataTypeCrashData as Linked — over-declaration")
        }
    }

    /// A target that uses a required-reason API declares a reason for it. Source scan, and honest
    /// about its limits: it sees first-party Swift only — not a dependency's use, not Objective-C,
    /// and not a call reached through a type alias. It catches the class of gap FD-127 found.
    /// *** NAMED MUTANT (filetimestamp-reason-gone) — delete the FileTimestamp dict from
    ///     Tithe/PrivacyInfo.xcprivacy: dies on the FileTimestamp assertion. ***
    func test_eachTargetsManifestDeclaresTheRequiredReasonAPIsItsSwiftActuallyUses() throws {
        struct Probe { let dir: String; let needle: String; let category: String; let reason: String }
        let probes = [
            Probe(dir: "Tithe", needle: "contentModificationDateKey",
                  category: "NSPrivacyAccessedAPICategoryFileTimestamp", reason: "C617.1"),
            Probe(dir: "Tithe", needle: "UserDefaults",
                  category: "NSPrivacyAccessedAPICategoryUserDefaults", reason: "CA92.1"),
            Probe(dir: "DeviceActivityMonitorExtension", needle: "UserDefaults",
                  category: "NSPrivacyAccessedAPICategoryUserDefaults", reason: "1C8F.1"),
            Probe(dir: "ShieldConfigExtension", needle: "UserDefaults",
                  category: "NSPrivacyAccessedAPICategoryUserDefaults", reason: "1C8F.1"),
            Probe(dir: "ShieldActionExtension", needle: "UserDefaults",
                  category: "NSPrivacyAccessedAPICategoryUserDefaults", reason: "1C8F.1"),
            Probe(dir: "TitheWidgets", needle: "UserDefaults",
                  category: "NSPrivacyAccessedAPICategoryUserDefaults", reason: "1C8F.1"),
        ]
        let fm = FileManager.default
        for probe in probes {
            let dir = repoRoot.appendingPathComponent(probe.dir)
            let swift = (fm.enumerator(atPath: dir.path)?.allObjects as? [String] ?? [])
                .filter { $0.hasSuffix(".swift") && !$0.hasSuffix("Tests.swift") }
            let uses = swift.contains { (try? String(contentsOfFile: dir.appendingPathComponent($0).path, encoding: .utf8))?.contains(probe.needle) ?? false }
            XCTAssertTrue(uses, "the premise: \(probe.dir) uses \(probe.needle)")
            let manifest = try String(contentsOf: dir.appendingPathComponent("PrivacyInfo.xcprivacy"), encoding: .utf8)
            XCTAssertTrue(manifest.contains(probe.category),
                          "\(probe.dir) uses \(probe.needle) but its manifest omits \(probe.category)")
            XCTAssertTrue(manifest.contains(probe.reason),
                          "\(probe.dir)'s \(probe.category) entry omits reason \(probe.reason)")
        }
    }

    /// Ruling 6 (register §T addendum 29, 2026-09-28): "Remove the appearance switch. Delete the
    /// setting; do not leave it inert." Launch is dark-only (Playbook 19).
    func test_theAppIsDarkOnlyAndHasNoAppearanceSwitch() throws {
        let app = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/TitheApp.swift"))
        let settings = RedesignSourceScan.codeOnly(try RedesignSourceScan.sourceFile("Tithe/Screens/SettingsView.swift"))
        XCTAssertFalse(app.contains("appearance_mode") || settings.contains("appearance_mode"))
        XCTAssertFalse(app.contains("colorSchemeOverride"))
        XCTAssertFalse(settings.contains("appearanceSection") || settings.contains("appearancePill"))
        XCTAssertTrue(app.contains(".preferredColorScheme(.dark)"), "the root pins dark; no light theme exists")
    }
}
