import SwiftUI

// MARK: - CommitUnlockView (commitUnlock — core-loop rebuild Task 9, spec §4.5, CL-3/CL-4)
//
// Gate 1 of the three-gate exit chain (spec §1's flow diagram): presented
// when SessionService.phase == .earlyExitUnlock, reached from
// ActiveSessionView's quiet "Unlock options" control
// (`sessionService.requestUnlockOptions()`). Shields stay up the whole time
// the member is here — `.earlyExitUnlock.isActive == true` (Task 1) —
// nothing about the session's protection changes just because the member is
// looking at the door.
//
// Ground: radial `#2E2220 → #1A1211 → #0E0908` (spec §4.5) — its own radial,
// deliberately NOT `CommitReviewView`/`ActiveSessionView`'s
// `#342624 → #1A1211 → #0E0908` (same house convention those files'
// headers already document: a screen-specific radial, not a `TitheDark`
// token). No photo — spec §4.5 states this plainly, and this is the one
// screen in the loop that stays flat-ground rather than mounting an
// `EditorialImageView`.
//
// Figure-at-top layout (spec §4.5, comp verbatim — the design handoff's
// "Tithe Commit Flow.dc.html", `isUnlock` node): hero elapsed reclaimed
// (68pt tabular, `TitheType.display68`) + eyebrow "Reclaimed so far" →
// headline "This is what keeping it up looks like." → two tiles ("A month
// of this" / "A year of this") → the "one evening a week" line → filled
// "Keep reclaiming" → quiet "End now". A quiet back chevron (not part of
// the copy-locked column, same convention `CommitReviewView`'s own back
// chevron and `ActiveSessionView`'s hide chevron establish for this dark-
// screen family) returns to the shield without ending anything — the exact
// same effect as "Keep reclaiming", since the comp's own chevron routes to
// the identical destination.
//
// The tile math (spec §4.5's own "dur×4wk"/"dur×52wk" note): "dur" is THIS
// session's own elapsed reclaimed time — the hero figure itself —
// extrapolated as if repeated once a week. A 45-minute sit here projects to
// 45m×4=3h for a month and 45m×52=39h for a year, which is exactly what the
// year line's own "one evening a week does that" states. `CoreLoopPhaseTests`
// pins this exact arithmetic against the spec's own 45-minute example.
//
// ABSOLUTE, spec §8: no currency figure of any kind renders anywhere on this
// screen — the cost only appears after the member decides to leave, later in
// the chain (exitConfirm, §4.7). `CoreLoopCopyTests` carries a dedicated
// tripwire pair for this: a string-inventory sweep of every
// `CopyBank.CommitUnlock` value, and a source-scan of THIS file. Keep it
// that way — no currency literal belongs in this file, comments included.
struct CommitUnlockView: View {

    @EnvironmentObject var sessionService: SessionService

    var body: some View {
        ZStack {
            radialGround.ignoresSafeArea()

            VStack(spacing: 0) {
                topBar

                Spacer().frame(height: Self.heroTopGap)

                TimelineView(.periodic(from: .now, by: 60)) { context in
                    let elapsed = elapsedSeconds(at: context.date)
                    dynamicColumn(elapsedSeconds: elapsed)
                }

                Spacer()

                controls
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 34)
        }
        .showThirds()
    }

    // MARK: - Ground (spec §4.5 — its own radial, no photo)

    private var radialGround: some View {
        GeometryReader { geo in
            RadialGradient(
                gradient: Gradient(stops: [
                    .init(color: Color(hex: "2E2220"), location: 0.0),
                    .init(color: Color(hex: "1A1211"), location: 0.56),
                    .init(color: Color(hex: "0E0908"), location: 1.0),
                ]),
                center: UnitPoint(x: 0.5, y: 0),
                startRadius: 0,
                endRadius: max(geo.size.width, geo.size.height) * 0.95
            )
        }
    }

    // MARK: - Top bar (quiet back chevron only — no symbol on this screen,
    // matching the comp's own `isUnlock` node, which mounts no monogram)

    private var topBar: some View {
        HStack {
            backButton
            Spacer()
        }
        .padding(.leading, -6)
        .frame(height: 42)
        .padding(.top, 24)
    }

    private var backButton: some View {
        Button {
            sessionService.keepReclaiming()
        } label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 17, weight: .medium))
                .foregroundColor(TitheDark.ink.opacity(0.82))
                .frame(width: 42, height: 42)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
        .accessibilityLabel("Back")
        .accessibilityHint("Resumes the session")
    }

    /// Extra breathing room between the top bar and the hero figure. A
    /// judgment call rather than a reproduction of the comp's own absolute
    /// pixel offset — same convention `ActiveSessionView.symbolTopExtraGap`
    /// and `CommitPathsView`'s own top spacer already establish for this
    /// dark-screen family: deriving from the safe area (via `topBar` above)
    /// rather than hardcoding a total offset means there is no single
    /// constant that reproduces the comp's figure on every device size.
    private static let heroTopGap: CGFloat = 40

    // MARK: - Elapsed reclaimed time (spec §4.5's own wall-clock source)

    /// `sessionService.activeSessionStartedAt` is a fixed anchor (not
    /// `@Published`); THIS `TimelineView`'s own `context.date` is what
    /// advances the figure — same division of labor
    /// `ActiveSessionView.remainingMinutes(at:)` already establishes for the
    /// dial. A missing anchor (should not happen while `.earlyExitUnlock` is
    /// live, since `requestUnlockOptions()` only fires from a running
    /// session) reads as zero rather than crashing.
    private func elapsedSeconds(at date: Date) -> Int {
        guard let startedAt = sessionService.activeSessionStartedAt else { return 0 }
        return max(0, Int(date.timeIntervalSince(startedAt)))
    }

    // MARK: - Dynamic column (everything that reads the elapsed figure)

    private func dynamicColumn(elapsedSeconds: Int) -> some View {
        VStack(spacing: 0) {
            heroBlock(elapsedSeconds: elapsedSeconds)

            Spacer().frame(height: 44)

            Text(CopyBank.CommitUnlock.headline)
                .font(TitheType.title27)
                .tracking(TitheType.Tracking.commitUnlockHeadline27)
                .foregroundColor(TitheDark.ink)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 300)

            Spacer().frame(height: 26)

            tilesRow(elapsedSeconds: elapsedSeconds)

            Spacer().frame(height: 16)

            Text(CopyBank.CommitUnlock.yearLine(year: yearTileText(elapsedSeconds: elapsedSeconds)))
                .font(TitheType.small15)
                .lineSpacing(4)
                .foregroundColor(TitheDark.ink.opacity(0.66))
                .multilineTextAlignment(.center)
                .frame(maxWidth: 290)
        }
    }

    private func heroBlock(elapsedSeconds: Int) -> some View {
        VStack(spacing: 12) {
            Text(TitheType.fmtDur(elapsedSeconds))
                .font(TitheType.display68)
                .tracking(TitheType.Tracking.display68)
                .monospacedDigit()
                .foregroundColor(TitheDark.ink)

            Text(CopyBank.CommitUnlock.reclaimedSoFarEyebrow.uppercased())
                .font(TitheType.eyebrow11)
                .tracking(TitheType.Tracking.eyebrow11)
                .foregroundColor(TitheDark.ink.opacity(0.52))
        }
        // One accessible element ("38 minutes, reclaimed so far") rather
        // than two VoiceOver stops for a single fact — same posture
        // `FactCell` already takes for its own eyebrow/value pairing.
        .accessibilityElement(children: .combine)
    }

    private func tilesRow(elapsedSeconds: Int) -> some View {
        HStack(spacing: 8) {
            tile(figure: monthTileText(elapsedSeconds: elapsedSeconds),
                 eyebrow: CopyBank.CommitUnlock.monthTileEyebrow)
            tile(figure: yearTileText(elapsedSeconds: elapsedSeconds),
                 eyebrow: CopyBank.CommitUnlock.yearTileEyebrow)
        }
    }

    private func tile(figure: String, eyebrow: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(figure)
                .font(TitheType.title27)
                .tracking(TitheType.Tracking.tileFigure27)
                .monospacedDigit()
                .foregroundColor(TitheDark.ink)

            Text(eyebrow.uppercased())
                .font(TitheType.eyebrow11)
                .tracking(TitheType.Tracking.eyebrow11)
                .foregroundColor(TitheDark.ink.opacity(0.56))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 15)
        .background(TitheDark.tile, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    // MARK: - Tile math (spec §4.5 — see file header for the arithmetic)

    /// "A month of this" — the elapsed reclaimed time × 4 weeks.
    private func monthTileText(elapsedSeconds: Int) -> String {
        TitheType.fmtDur(elapsedSeconds * 4)
    }

    /// "A year of this" — the elapsed reclaimed time × 52 weeks. Also the
    /// live figure substituted into the year line's own template.
    private func yearTileText(elapsedSeconds: Int) -> String {
        TitheType.fmtDur(elapsedSeconds * 52)
    }

    // MARK: - Controls (spec §4.5/CL-4)

    private var controls: some View {
        VStack(spacing: 10) {
            Button {
                TitheHaptics.tap()
                sessionService.keepReclaiming()
            } label: {
                Text(CopyBank.CommitUnlock.keepReclaimingCTA)
                    .font(TitheType.ctaLabel15)
                    .tracking(TitheType.Tracking.ctaLabel15)
                    .textCase(.uppercase)
                    .foregroundColor(TitheDark.inkOnBlue)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(TitheDark.blue, in: Capsule())
            }
            .buttonStyle(PressOpacityStyle(pressedOpacity: 0.85))
            .accessibilityHint("Resumes the session")

            Button {
                TitheHaptics.gateCross()
                sessionService.endNow()
            } label: {
                Text(CopyBank.CommitUnlock.endNowCTA)
                    .font(TitheType.ctaLabel15)
                    .foregroundColor(TitheDark.ink.opacity(0.78))
                    .padding(.vertical, 14)
                    .padding(.horizontal, 20)
            }
            .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
            .accessibilityHint("Moves to the next step in ending the session early")
        }
    }
}

// MARK: - Preview

#Preview {
    CommitUnlockView()
        .environmentObject(SessionService())
}
