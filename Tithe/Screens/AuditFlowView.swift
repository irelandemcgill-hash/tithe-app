import SwiftUI

// MARK: - Algorithm Audit flow (swipe spec — the setup spine)
//
// Drives AuditQuizEngine through: image-led intro cover → swipe cards (mist
// instrument ground, back-arrow only, No/Yes indicators, no step counter) →
// path resolution → Q5 app grid → "Here's what you're setting" confirmation.
// Self-chromed. Oxblood is the single selection accent (audit is diagnostic,
// not a money moment). Reduce-Motion gates phase cross-fades.
//
// NOTE: resolvedPath → selectedMethod (money routing) is wired in the flow-rewire
// step, not here — this view runs self-contained and advances on completion.

struct AuditFlowView: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var onComplete: () -> Void
    var onSkip: () -> Void

    @StateObject private var engine = AuditQuizEngine()
    @State private var started = false

    var body: some View {
        ZStack {
            if !started {
                AuditIntroCover(
                    onBegin: { withAnimation(.easeInOut(duration: 0.4)) { started = true } },
                    onSkip: onSkip
                )
            } else {
                Group {
                    switch engine.phase {
                    case .card(let id):
                        AuditSwipeStep(
                            card: AuditCards.card(id),
                            canGoBack: engine.canGoBack,
                            onSwipe: { engine.answer($0) },
                            onBack: { engine.back() },
                            onSkip: onSkip
                        )
                        .id(id)
                    case .zeroFlagPick:
                        AuditPathPick(
                            title: "Of these three, which is closest?",
                            subtitle: "Pick the one that's most true right now.",
                            options: AuditPath.allCases,
                            onBack: { engine.back() },
                            onPick: { engine.choosePath($0) },
                            onSkip: onSkip
                        )
                    case .pathResolution:
                        AuditPathPick(
                            title: "A couple of things came up.",
                            subtitle: "Pick the one that's most true right now. You can always change it later.",
                            options: engine.resolutionOptions,
                            onBack: { engine.back() },
                            onPick: { engine.choosePath($0) },
                            onSkip: onSkip
                        )
                    case .appGrid:
                        AuditAppGrid(
                            engine: engine,
                            onBack: { engine.back() },
                            onContinue: { engine.confirmApps() },
                            onSkip: onSkip
                        )
                    case .confirm:
                        AuditConfirm(engine: engine, onConfirm: onComplete)
                    }
                }
                .transition(.opacity)
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.35), value: engine.phase)
            }
        }
    }
}

// MARK: - Mist instrument ground

struct AuditMistGround: View {
    var body: some View {
        RadialGradient(
            colors: [Color(hex: "#DDE7F4"), AppColor.mist],
            center: UnitPoint(x: 0.75, y: 0.06),
            startRadius: 0, endRadius: 620
        )
        .ignoresSafeArea()
    }
}

// MARK: - Audit back/skip chrome (no step counter — spec)

private struct AuditBackRow: View {
    var canGoBack: Bool = true
    let onBack: () -> Void

    var body: some View {
        HStack {
            if canGoBack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .imageScale(.large)
                        .foregroundColor(AppColor.ink62)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
                .accessibilityLabel("Back")
            } else {
                Color.clear.frame(width: 44, height: 44)
            }
            Spacer()
        }
    }
}

private struct AuditSkipRow: View {
    let onSkip: () -> Void
    var body: some View {
        Button(action: onSkip) {
            Text("Skip for now")
                .font(AppFont.bodyMedium)
                .foregroundColor(AppColor.ink40)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
    }
}

// MARK: - A1 · Intro cover (image-led, deep/cool; tap to begin)

struct AuditIntroCover: View {
    let onBegin: () -> Void
    let onSkip: () -> Void

    var body: some View {
        ZStack {
            TithePhotoBackdrop(photo: "AuditPhoto", base: AppColor.blueDeep, flatScrim: 0.2)
            LinearGradient(
                colors: [AppColor.ink.opacity(0.10), .clear, AppColor.ink.opacity(0.62)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 0) {
                Spacer()
                AppText.eyebrow("The algorithm audit", color: AppColor.cream40)
                    .padding(.bottom, 16)
                // Swipe-spec intro copy (the two headline lines are fixed).
                Text("Most apps know exactly what your time is worth.\nThis is where you decide what to do about it.")
                    .font(.custom(AppFont.blackFace, size: 34))
                    .tracking(-0.68)
                    .foregroundColor(AppColor.cream)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                Text("A few questions. A plan that's already yours when you're done.")
                    .font(AppFont.bodyLarge)
                    .foregroundColor(AppColor.cream72)
                    .padding(.top, 16)
                    .fixedSize(horizontal: false, vertical: true)

                HStack {
                    Spacer()
                    AppText.eyebrow("Tap anywhere to begin", color: AppColor.cream72)
                    Spacer()
                }
                .padding(.top, 40)

                AuditSkipRow(onSkip: onSkip)
                    .padding(.top, 4)
            }
            .padding(.horizontal, Space.xl)
            .padding(.top, Space.top)
            .padding(.bottom, Space.xxl)
        }
        .contentShape(Rectangle())
        .onTapGesture { onBegin() }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel("The Algorithm Audit. Most apps know exactly what your time is worth. Tap to begin.")
    }
}

// MARK: - Swipe step (card + No/Yes indicators)

struct AuditSwipeStep: View {
    let card: AuditCard
    let canGoBack: Bool
    let onSwipe: (SwipeDirection) -> Void
    let onBack: () -> Void
    let onSkip: () -> Void

    private var leftLabel: String { card.twoOption ? (card.leftStamp ?? "Left") : "No" }
    private var rightLabel: String { card.twoOption ? (card.rightStamp ?? "Right") : "Yes" }
    private var leftDot: Color { card.twoOption ? Color(hex: "#E6C24A") : AppColor.blue }
    private var rightDot: Color { Color(hex: "#E6C24A") }

    var body: some View {
        ZStack {
            AuditMistGround()
            VStack(spacing: 0) {
                AuditBackRow(canGoBack: canGoBack, onBack: onBack)
                Spacer(minLength: 0)
                AuditSwipeCard(card: card, onSwipe: onSwipe)
                Spacer(minLength: 0)
                indicators
                AuditSkipRow(onSkip: onSkip)
            }
            .padding(.horizontal, Space.xl)
            .padding(.top, Space.top)
            .padding(.bottom, Space.xxl)
        }
    }

    private var indicators: some View {
        HStack {
            HStack(spacing: 8) {
                Image(systemName: "chevron.left").imageScale(.small).foregroundColor(AppColor.ink40)
                Circle().fill(leftDot).frame(width: 8, height: 8)
                Text(leftLabel).font(AppFont.bodyMedium).foregroundColor(AppColor.ink62)
            }
            Spacer()
            HStack(spacing: 8) {
                Text(rightLabel).font(AppFont.bodyMedium).foregroundColor(AppColor.ink62)
                Circle().fill(rightDot).frame(width: 8, height: 8)
                Image(systemName: "chevron.right").imageScale(.small).foregroundColor(AppColor.ink40)
            }
        }
        .padding(.vertical, 12)
        .accessibilityHidden(true)
    }
}

// MARK: - Path resolution / zero-flag pick (tap-to-select)

struct AuditPathPick: View {
    let title: String
    let subtitle: String
    let options: [AuditPath]
    let onBack: () -> Void
    let onPick: (AuditPath) -> Void
    let onSkip: () -> Void

    @State private var selected: AuditPath?

    var body: some View {
        ZStack {
            AuditMistGround()
            VStack(alignment: .leading, spacing: 0) {
                AuditBackRow(onBack: onBack)

                AppText.displayTitle(title)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, Space.lg)
                Text(subtitle)
                    .font(AppFont.body)
                    .foregroundColor(AppColor.ink62)
                    .lineSpacing(5)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)

                VStack(spacing: 0) {
                    ForEach(Array(options.enumerated()), id: \.element) { index, path in
                        pathRow(path, showTopHair: index != 0)
                    }
                }
                .padding(.top, Space.xl)

                Spacer(minLength: Space.md)

                SolidPill(title: "Continue", isEnabled: selected != nil) {
                    if let s = selected { onPick(s) }
                }
                AuditSkipRow(onSkip: onSkip)
            }
            .padding(.horizontal, Space.xl)
            .padding(.top, Space.top)
            .padding(.bottom, Space.xxl)
        }
    }

    @ViewBuilder
    private func pathRow(_ path: AuditPath, showTopHair: Bool) -> some View {
        let isOn = selected == path
        Button {
            TitheHaptics.selection()
            selected = path
        } label: {
            VStack(spacing: 0) {
                if showTopHair { Rectangle().fill(AppColor.hair).frame(height: 1) }
                HStack(spacing: Space.md) {
                    VStack(alignment: .leading, spacing: 4) {
                        AppText.displaySection(path.title)
                        Text(path.resolutionLine)
                            .font(AppFont.body)
                            .foregroundColor(AppColor.ink62)
                    }
                    Spacer(minLength: Space.sm)
                    ZStack {
                        Circle()
                            .strokeBorder(isOn ? Color.clear : AppColor.ink.opacity(0.30), lineWidth: 1.5)
                            .background(Circle().fill(isOn ? AppColor.oxblood : .clear))
                            .frame(width: 26, height: 26)
                        if isOn {
                            Image(systemName: "checkmark").imageScale(.small).foregroundColor(AppColor.cream)
                        }
                    }
                }
                .padding(.vertical, 18)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(path.title). \(path.resolutionLine)")
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

// MARK: - Q5 · App grid (tap-to-select)

struct AuditAppGrid: View {
    @ObservedObject var engine: AuditQuizEngine
    let onBack: () -> Void
    let onContinue: () -> Void
    let onSkip: () -> Void

    private let columns = [GridItem(.flexible(), spacing: 14),
                           GridItem(.flexible(), spacing: 14),
                           GridItem(.flexible(), spacing: 14)]
    private let tints = ["#F4DCE2", "#E7E4DE", "#F1E2DC", "#E2E6EC", "#F0EBD6", "#E5E2EC"]

    var body: some View {
        ZStack {
            AuditMistGround()
            VStack(alignment: .leading, spacing: 0) {
                AuditBackRow(onBack: onBack)

                AppText.displayTitle("Which apps take the most?")
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, Space.lg)
                AppText.eyebrow("Select as many as are true")
                    .padding(.top, 10)

                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: columns, spacing: 22) {
                        ForEach(Array(AuditPlatform.allCases.enumerated()), id: \.element) { index, app in
                            tile(app, tint: Color(hex: tints[index % tints.count]))
                        }
                    }
                    .padding(.top, Space.xl)
                    .padding(.bottom, Space.md)
                }

                Spacer(minLength: Space.sm)

                SolidPill(title: "These are the ones", isEnabled: !engine.declaredApps.isEmpty) {
                    onContinue()
                }
                AuditSkipRow(onSkip: onSkip)
            }
            .padding(.horizontal, Space.xl)
            .padding(.top, Space.top)
            .padding(.bottom, Space.xxl)
        }
    }

    @ViewBuilder
    private func tile(_ app: AuditPlatform, tint: Color) -> some View {
        let isOn = engine.declaredApps.contains(app)
        Button {
            TitheHaptics.selection()
            engine.toggleApp(app)
        } label: {
            VStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(tint)
                        .aspectRatio(1, contentMode: .fit)
                    Text(String(app.displayName.prefix(1)))
                        .font(.custom(AppFont.blackFace, size: 26))
                        .foregroundColor(AppColor.ink.opacity(0.55))
                    if isOn {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(AppColor.oxblood, lineWidth: 2)
                        VStack {
                            HStack {
                                Spacer()
                                ZStack {
                                    Circle().fill(AppColor.oxblood).frame(width: 22, height: 22)
                                    Image(systemName: "checkmark").imageScale(.small).foregroundColor(AppColor.cream)
                                }
                                .offset(x: 6, y: -6)
                            }
                            Spacer()
                        }
                    }
                }
                Text(app.displayName)
                    .font(isOn ? AppFont.labelStrong : AppFont.body)
                    .foregroundColor(isOn ? AppColor.ink : AppColor.ink40)
            }
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.85))
        .accessibilityLabel(app.displayName)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

// MARK: - Confirmation ("Here's what you're setting.")

struct AuditConfirm: View {
    @EnvironmentObject var state: OnboardingState
    @ObservedObject var engine: AuditQuizEngine
    let onConfirm: () -> Void

    private var amountText: String {
        let a = state.titheAmount
        return a == a.rounded() ? "$\(Int(a))" : String(format: "$%.2f", a)
    }

    private var whenText: String {
        let days: String
        switch engine.weekStructure {
        case .structured:    days = "Mon–Fri"
        case .flexible:      days = "Most weekdays"
        case .unpredictable: days = "Your anchor days"
        case .none:          days = "Weekdays"
        }
        let time: String
        switch engine.peakWindow {
        case .morning:   time = "mornings"
        case .afternoon: time = "afternoons"
        case .evening:   time = "evenings"
        case .none:      time = "mornings"
        }
        return "\(days), \(time)."
    }

    private var appsText: String {
        let names = AuditPlatform.allCases.filter { engine.declaredApps.contains($0) }.map(\.displayName)
        guard !names.isEmpty else { return "The apps you choose, for the length of each session." }
        let joined: String
        switch names.count {
        case 1: joined = names[0]
        case 2: joined = "\(names[0]) and \(names[1])"
        default: joined = names.dropLast().joined(separator: ", ") + ", and " + names.last!
        }
        return "\(joined), for the length of each session."
    }

    var body: some View {
        ZStack {
            AuditMistGround()
            VStack(alignment: .leading, spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        AppText.displayTitle("Here's what you're setting.")
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, Space.lg)
                        Text("Adjust anything before you begin.")
                            .font(AppFont.body)
                            .foregroundColor(AppColor.ink62)
                            .padding(.top, 10)

                        section(eyebrow: "When", body: Text(whenText).foregroundColor(AppColor.ink), top: 36)
                        section(eyebrow: "These apps go quiet", body: Text(appsText).foregroundColor(AppColor.ink), top: 0)
                        section(eyebrow: "Yours", body:
                            Text("You have ")
                                .foregroundColor(AppColor.ink)
                            + Text("5 minutes").foregroundColor(AppColor.ink).bold()
                            + Text(" inside each session that are yours to use however you want. The tithe only moves if you choose to step away.")
                                .foregroundColor(AppColor.ink),
                            top: 0)
                        section(eyebrow: "If you step away", body: consequenceText, top: 0, hideAdjust: false)
                    }
                }

                SolidPill(title: "This is my plan") { onConfirm() }
                    .padding(.top, Space.md)
            }
            .padding(.horizontal, Space.xl)
            .padding(.top, Space.top)
            .padding(.bottom, Space.xxl)
        }
    }

    /// "If you step away" line — by path, with the amount in oxblood.
    private var consequenceText: Text {
        switch engine.resolvedPath {
        case .future:
            return Text(amountText).foregroundColor(AppColor.oxblood).bold()
                + Text(" moves to your savings. ").foregroundColor(AppColor.ink)
                + Text("Either way, it goes somewhere.").foregroundColor(AppColor.ink62)
        case .philanthropy:
            let cause = state.selectedCharity?.name ?? "your cause"
            return Text(amountText).foregroundColor(AppColor.oxblood).bold()
                + Text(" goes to \(cause). ").foregroundColor(AppColor.ink)
                + Text("Either way, it goes somewhere.").foregroundColor(AppColor.ink62)
        case .fitness, .none:
            return Text("20 minutes").foregroundColor(AppColor.oxblood).bold()
                + Text(" of movement before your next session. ").foregroundColor(AppColor.ink)
                + Text("Either way, it goes somewhere.").foregroundColor(AppColor.ink62)
        }
    }

    private func section(eyebrow: String, body: Text, top: CGFloat, hideAdjust: Bool = false) -> some View {
        VStack(spacing: 0) {
            Rectangle().fill(AppColor.hair).frame(height: 1).padding(.top, top == 0 ? 24 : top)
            HStack(alignment: .top, spacing: Space.md) {
                VStack(alignment: .leading, spacing: 10) {
                    AppText.eyebrow(eyebrow)
                    body
                        .font(AppFont.bodyLarge)
                        .lineSpacing(5)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: Space.sm)
                if !hideAdjust {
                    Text("Adjust")
                        .font(AppFont.bodyMedium)
                        .foregroundColor(AppColor.ink40)
                        .padding(.top, 2)
                }
            }
            .padding(.vertical, 18)
        }
    }
}
