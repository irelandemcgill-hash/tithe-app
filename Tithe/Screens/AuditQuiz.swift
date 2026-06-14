import Foundation

// MARK: - Algorithm Audit Quiz (swipe spec, June 2026)
//
// The branching swipe quiz that becomes the onboarding setup spine. Right = yes,
// left = no; two-option cards (1.4 / 2.2 / 4.3) use left/right for two valid
// affirmative answers (no red blush). Pure logic — no UI here.
//
// OUTPUTS the quiz produces (consumed by the flow + confirmation screen):
//   • schedule inputs: week structure + peak window + stolen-from / block window
//   • path: fitness / future / philanthropy  → maps to TitheMethod (money routing)
//   • declared apps (Q5) — INTENT only; real blocking still uses FamilyActivityPicker
//
// Source of truth: .planning/audit-intake/Tithe_AlgorithmAudit_SwipeSpec.pdf

// MARK: Output value types

enum AuditTimeWindow: String, Codable { case morning, afternoon, evening }

enum AuditWeekStructure: String, Codable {
    case structured    // 1.1 right — M–F blocks pre-populated
    case flexible      // 1.2 right — loose structure, custom day selection
    case unpredictable // 1.2 left  — prompted to choose 3 anchor days
}

/// Audit path flags map to the money-routing method. Philanthropy/Future stake
/// money; Fitness stakes movement (no money).
enum AuditPath: String, Codable, CaseIterable {
    case fitness, future, philanthropy

    var method: TitheMethod {
        switch self {
        case .fitness:      return .wellbeing
        case .future:       return .future
        case .philanthropy: return .cause
        }
    }

    /// One-line description used on the path-resolution screen (spec p.9).
    var resolutionLine: String {
        switch self {
        case .future:       return "Money to your savings."
        case .philanthropy: return "Money to something you believe in."
        case .fitness:      return "Movement your body has to account for."
        }
    }

    var title: String {
        switch self {
        case .future:       return "Future"
        case .philanthropy: return "Philanthropy"
        case .fitness:      return "Fitness"
        }
    }
}

enum SwipeDirection { case left, right }

// MARK: Card model

enum AuditCluster {
    case timeShape   // "TIME + LIFE SHAPE" / "THE SHAPE"
    case whatMatters // "WHAT MATTERS"
    case theAudit    // "THE AUDIT"

    var eyebrow: String {
        switch self {
        case .timeShape:   return "The shape"
        case .whatMatters: return "What matters"
        case .theAudit:    return "The audit"
        }
    }
}

struct AuditCard: Identifiable, Equatable {
    let id: String
    let cluster: AuditCluster
    let question: String
    let leftLabel: String      // committed-answer footer text on left swipe
    let rightLabel: String     // committed-answer footer text on right swipe
    /// Two valid affirmative options (1.4 / 2.2 / 4.3): both sides warm, no red blush.
    let twoOption: Bool
    let leftStamp: String?     // stamp shown mid-gesture (two-option cards)
    let rightStamp: String?

    static func == (a: AuditCard, b: AuditCard) -> Bool { a.id == b.id }
}

// MARK: Card catalog (exact copy from the spec)

enum AuditCards {
    static let all: [String: AuditCard] = [
        "1.1": AuditCard(id: "1.1", cluster: .timeShape,
            question: "Does your week follow a clear structure?",
            leftLabel: "No, not really.",
            rightLabel: "Yes, most days follow a pattern.",
            twoOption: false, leftStamp: nil, rightStamp: nil),
        "1.2": AuditCard(id: "1.2", cluster: .timeShape,
            question: "Do you at least have anchor points you build around?",
            leftLabel: "Not really. It depends on the week.",
            rightLabel: "Yes. Loose structure, but it's there.",
            twoOption: false, leftStamp: nil, rightStamp: nil),
        "1.3": AuditCard(id: "1.3", cluster: .timeShape,
            question: "Does your best time come before midday?",
            leftLabel: "No, I hit my stride later.",
            rightLabel: "Yes, mornings are mine.",
            twoOption: false, leftStamp: nil, rightStamp: nil),
        "1.4": AuditCard(id: "1.4", cluster: .timeShape,
            question: "Afternoons, or evenings?",
            leftLabel: "Afternoons. That's when I'm moving.",
            rightLabel: "Evenings. Once the day clears.",
            twoOption: true, leftStamp: "Afternoons", rightStamp: "Evenings"),
        "2.1": AuditCard(id: "2.1", cluster: .timeShape,
            question: "And when do you feel most taken from?",
            leftLabel: "Before midday, before I've started.",
            rightLabel: "Later in the day.",
            twoOption: false, leftStamp: nil, rightStamp: nil),
        "2.2": AuditCard(id: "2.2", cluster: .timeShape,
            question: "Afternoons, or evenings?",
            leftLabel: "Afternoons. That's when it slips.",
            rightLabel: "Evenings. When I meant to stop.",
            twoOption: true, leftStamp: "Afternoons", rightStamp: "Evenings"),
        "3.1": AuditCard(id: "3.1", cluster: .whatMatters,
            question: "Is your body somewhere you're actively investing right now?",
            leftLabel: "Not right now.",
            rightLabel: "Yes. Movement matters to me.",
            twoOption: false, leftStamp: nil, rightStamp: nil),
        "3.2": AuditCard(id: "3.2", cluster: .whatMatters,
            question: "Is building financial ground something you're working on?",
            leftLabel: "Not my focus right now.",
            rightLabel: "Yes. I want my money going somewhere.",
            twoOption: false, leftStamp: nil, rightStamp: nil),
        "3.3": AuditCard(id: "3.3", cluster: .whatMatters,
            question: "Is giving back somewhere your attention wants to go?",
            leftLabel: "Not particularly.",
            rightLabel: "Yes. Something beyond me.",
            twoOption: false, leftStamp: nil, rightStamp: nil),
        "4.2": AuditCard(id: "4.2", cluster: .theAudit,
            question: "When do they take the most?",
            leftLabel: "Before midday. Before I've started.",
            rightLabel: "Later in the day.",
            twoOption: false, leftStamp: nil, rightStamp: nil),
        "4.3": AuditCard(id: "4.3", cluster: .theAudit,
            question: "Afternoons, or evenings?",
            leftLabel: "Afternoons.",
            rightLabel: "Evenings.",
            twoOption: true, leftStamp: "Afternoons", rightStamp: "Evenings"),
    ]

    static func card(_ id: String) -> AuditCard { all[id]! }
}

// MARK: Quiz engine (branching tree + accumulated outputs + back stack)

/// Drives the branching decision tree. The tree depends on accumulated state, so
/// next-card resolution is computed here rather than baked into the card model.
/// Phases: .card(id) → .pathResolution → .appGrid → .audiTiming(card) → .confirm.
final class AuditQuizEngine: ObservableObject {

    enum Phase: Equatable {
        case card(String)        // a swipe card by id
        case zeroFlagPick        // 0 flags → "Of these three, which is closest?" single-select
        case pathResolution      // 2–3 flags → "A couple of things came up." pick-one
        case appGrid             // Q5 tap-to-select
        case confirm             // "Here's what you're setting."
    }

    @Published private(set) var phase: Phase = .card("1.1")

    // ── Accumulated outputs ──
    @Published private(set) var weekStructure: AuditWeekStructure?
    @Published private(set) var peakWindow: AuditTimeWindow?      // when you feel most yourself
    @Published private(set) var stolenWindow: AuditTimeWindow?    // when you feel most taken from
    @Published private(set) var blockWindow: AuditTimeWindow?     // when the apps take most (Q5 timing)
    @Published private(set) var flags: Set<AuditPath> = []
    @Published private(set) var declaredApps: Set<AuditPlatform> = []

    /// The single confirmed path (after resolution) → drives money routing.
    @Published private(set) var resolvedPath: AuditPath?

    // history of phases for back navigation (capped to current cluster — see back()).
    private var history: [Phase] = []

    /// The swipe card currently presented (nil during grid / resolution / confirm).
    /// Timing cards 4.2 / 4.3 are ordinary `.card` phases.
    var currentCard: AuditCard? {
        if case let .card(id) = phase { return AuditCards.card(id) }
        return nil
    }

    // MARK: Answering a swipe card

    func answer(_ direction: SwipeDirection) {
        guard case let .card(id) = phase else { return }
        history.append(phase)
        let next = resolve(card: id, direction: direction)
        applySideEffects(card: id, direction: direction)
        phase = next
    }

    /// Branch resolution per the spec's flow architecture (pp.2, 4–10).
    private func resolve(card id: String, direction d: SwipeDirection) -> Phase {
        switch id {
        case "1.1": return d == .right ? .card("1.3") : .card("1.2")
        case "1.2": return .card("1.3")
        case "1.3": return d == .right ? .card("2.1") : .card("1.4")
        case "1.4": return .card("2.1")
        case "2.1": return d == .right ? .card("2.2") : .card("3.1")
        case "2.2": return .card("3.1")
        case "3.1": return .card("3.2")
        case "3.2": return .card("3.3")
        case "3.3": return resolvePath()
        case "4.2": return d == .right ? .card("4.3") : .confirm
        case "4.3": return .confirm
        default:    return .confirm
        }
    }

    /// Side effects (schedule windows, structure, path flags, block window).
    private func applySideEffects(card id: String, direction d: SwipeDirection) {
        switch id {
        case "1.1": if d == .right { weekStructure = .structured }
        case "1.2": weekStructure = (d == .right) ? .flexible : .unpredictable
        case "1.3": if d == .right { peakWindow = .morning }
        case "1.4": peakWindow = (d == .left) ? .afternoon : .evening
        case "2.1": if d == .left { stolenWindow = .morning }
        case "2.2": stolenWindow = (d == .left) ? .afternoon : .evening
        case "3.1": setFlag(.fitness, d == .right)
        case "3.2": setFlag(.future, d == .right)
        case "3.3": setFlag(.philanthropy, d == .right)
        case "4.2": if d == .left { blockWindow = .morning }
        case "4.3": blockWindow = (d == .left) ? .afternoon : .evening
        default: break
        }
    }

    private func setFlag(_ path: AuditPath, _ on: Bool) {
        if on { flags.insert(path) } else { flags.remove(path) }
    }

    /// After 3.3: 0 flags → soft re-ask · 1 flag → confirmed → Q5 · 2–3 → pick-one.
    private func resolvePath() -> Phase {
        switch flags.count {
        case 0: return .zeroFlagPick
        case 1:
            resolvedPath = flags.first
            return .appGrid
        default:
            return .pathResolution
        }
    }

    /// Tap-select resolution (zero-flag pick or 2–3 flag pick) → confirms the path.
    func choosePath(_ path: AuditPath) {
        history.append(phase)
        resolvedPath = path
        flags = [path]
        phase = .appGrid
    }

    /// The two paths to surface when 2–3 flagged (spec: top two). Stable order.
    var resolutionOptions: [AuditPath] {
        AuditPath.allCases.filter { flags.contains($0) }
    }

    // MARK: Q5 app grid

    func toggleApp(_ app: AuditPlatform) {
        if declaredApps.contains(app) { declaredApps.remove(app) } else { declaredApps.insert(app) }
    }

    /// Advance off the Q5 grid into the timing cards ("These are the ones").
    func confirmApps() {
        history.append(phase)
        phase = .card("4.2")
    }

    // MARK: Back navigation
    // Reverts the last answer and re-presents that phase. Capped to the current
    // cluster — cannot cross a cluster boundary without resetting (spec p.13).

    var canGoBack: Bool { !history.isEmpty }

    func back() {
        guard let previous = history.popLast() else { return }
        // Clear any flag/window the reverted card set so re-answering is clean.
        if case let .card(id) = previous { clearSideEffects(card: id) }
        phase = previous
    }

    private func clearSideEffects(card id: String) {
        switch id {
        case "1.1", "1.2": weekStructure = nil
        case "1.3", "1.4": peakWindow = nil
        case "2.1", "2.2": stolenWindow = nil
        case "3.1": flags.remove(.fitness)
        case "3.2": flags.remove(.future)
        case "3.3": flags.remove(.philanthropy)
        case "4.2", "4.3": blockWindow = nil
        default: break
        }
    }

    // MARK: Confirmation outputs

    /// The resolved method for money routing (nil until a path is confirmed).
    var resolvedMethod: TitheMethod? { resolvedPath?.method }
}
