import SwiftUI
import FamilyControls

// MARK: - SessionSetupView peripherals (spec §4.1)
//
// Split out of SessionSetupView.swift on file-size discipline (coding-style
// "<800 lines") — this extension carries the screen's secondary sections
// (calendar suggestion, the calendar-sync toggle, app selection, the inert
// "Recurring" row, the redirect recommendation card) and the duration wheel
// sheet. Nothing here changes behavior from the primary file; it is purely a
// location split. The touched state/computed properties on SessionSetupView
// are `internal` rather than `private` for exactly this reason — Swift's
// `private`/`fileprivate` both stop at the file boundary even for another
// extension of the same type, and `internal` still keeps them out of any
// public API surface.

extension SessionSetupView {

    // MARK: - Calendar suggestion (spec §4.1 — live `CalendarService` signal)

    /// Reads the SAME `AppGroup.Keys.calendarPendingEvent` value
    /// `CalendarService.ingest` writes for its own event-time-start
    /// machinery — a genuinely live signal, not a manual re-query of
    /// EventKit from this view. Only shown while the event's window hasn't
    /// closed yet.
    func loadCalendarSuggestionIfNeeded() {
        guard calendarSuggestion == nil, !usedCalendarSuggestion,
              let data = AppGroup.defaults.data(forKey: AppGroup.Keys.calendarPendingEvent),
              let proxy = try? JSONDecoder().decode(CalendarEventProxy.self, from: data),
              proxy.endDate > Date()
        else { return }
        calendarSuggestion = proxy
    }

    /// `event.eventTitle` — the scheduled item's own name — NOT
    /// `event.calendarTitle` (EKCalendar.title, the container it lives on:
    /// "Work", "Personal"). Rendering the container as the sentence's
    /// subject was a shipped regression (task 6 follow-up): every event on
    /// a "Work" calendar read "Work is on your calendar, ...", regardless
    /// of what the event actually was.
    func calendarSuggestionBody(_ event: CalendarEventProxy) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return "\(event.eventTitle) is on your calendar, \(formatter.string(from: event.startDate)) to \(formatter.string(from: event.endDate))."
    }

    func useCalendarSuggestion(_ event: CalendarEventProxy) {
        let start = max(Date(), event.startDate)
        durationMinutes = max(1, Int(event.endDate.timeIntervalSince(start) / 60))
        usedCalendarSuggestion = true
        TitheHaptics.selection()
    }

    @ViewBuilder
    var calendarSuggestionBlock: some View {
        if let calendarSuggestion, !usedCalendarSuggestion {
            VStack(alignment: .leading, spacing: 11) {
                Text(CopyBank.SetTerms.calendarSuggestionEyebrow.uppercased())
                    .font(TitheType.eyebrow11)
                    .tracking(TitheType.Tracking.eyebrow11)
                    .foregroundColor(TitheDark.ink62)
                Text(calendarSuggestionBody(calendarSuggestion))
                    .font(TitheType.body17)
                    .foregroundColor(TitheDark.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Button(action: { useCalendarSuggestion(calendarSuggestion) }) {
                    Text(CopyBank.SetTerms.useThisTimeCTA)
                        .font(TitheType.body17)
                        .foregroundColor(TitheDark.ink)
                        .padding(.horizontal, 18)
                        .frame(minHeight: 44)
                        .overlay(Capsule().strokeBorder(TitheDark.hairline, lineWidth: 1))
                        .contentShape(Capsule())
                }
                .buttonStyle(PressOpacityStyle(pressedOpacity: 0.7))
            }
            .padding(18)
            .background(TitheDark.tile, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .padding(.top, 18)
        }
    }

    // MARK: - Shield during calendar events (spec §4.1 — CalendarService, kept)
    //
    // Lives INSIDE `shieldedSection` (below) as of the fix wave 2026-08-30 —
    // spec §4.1 lists it as one of "Shielded"'s two rows ("N apps", "Shield
    // during calendar events"), not a standalone row floating between
    // sections (F2c).

    var calendarShieldToggleRow: some View {
        HStack {
            Text(CopyBank.SetTerms.shieldDuringCalendarEvents)
                .font(TitheType.body17)
                .foregroundColor(TitheDark.ink)
            Spacer()
            Toggle("", isOn: Binding(
                get: { shieldDuringCalendarEvents },
                set: toggleCalendarShield
            ))
            .labelsHidden()
            .tint(TitheDark.blue)
        }
        .padding(.vertical, 19)
        .overlay(alignment: .bottom) { Rectangle().fill(TitheDark.hairline).frame(height: 1) }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(CopyBank.SetTerms.shieldDuringCalendarEvents)
    }

    /// Never writes the flag directly — routes through `CalendarService`'s
    /// own enable/disable, which is the only place `calendarSyncEnabled` may
    /// be set (its doc comment: "never optimistically by the UI").
    func toggleCalendarShield(_ on: Bool) {
        shieldDuringCalendarEvents = on
        Task {
            if on {
                let result = await calendarService.enableCalendarSync()
                await MainActor.run { shieldDuringCalendarEvents = (result == .enabled) }
            } else {
                calendarService.disableCalendarSync()
            }
        }
    }

    // MARK: - Shielded (app selection, kept)

    var shieldedCountText: String {
        // Step 3, A2 fix round, item 7: the one count S3 states too.
        let count = BlockedApps.shieldedCount(activitySelection)
        guard count > 0 else { return "Select apps" }
        return "\(count) app\(count == 1 ? "" : "s")"
    }

    var shieldedSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionEyebrow(CopyBank.SetTerms.shieldedEyebrow)
            Button { presentAppPicker() } label: {
                HStack {
                    Text(shieldedCountText)
                        .font(TitheType.body17)
                        .foregroundColor(hasApps ? TitheDark.ink : TitheDark.ink62)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(TitheDark.ink62)
                        .accessibilityHidden(true)
                }
                .padding(.vertical, 16)
                .overlay(alignment: .bottom) { Rectangle().fill(TitheDark.hairline).frame(height: 1) }
                .contentShape(Rectangle())
            }
            .buttonStyle(PressOpacityStyle(pressedOpacity: 0.7))
            .accessibilityLabel(shieldedCountText)
            .accessibilityHint("Opens app picker")

            // The calendar-shield toggle (spec §4.1's second "Shielded" row).
            calendarShieldToggleRow
        }
    }

    // MARK: - Recurring (spec §4.1 — inert this slice; no recurring-session feature yet)

    var recurringSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionEyebrow(CopyBank.SetTerms.recurringEyebrow)
            HStack {
                Text(CopyBank.SetTerms.repeatsRowLabel).font(TitheType.body17).foregroundColor(TitheDark.ink)
                Spacer()
                Text(CopyBank.SetTerms.doesNotRepeat).font(TitheType.body17).foregroundColor(TitheDark.ink62)
            }
            .padding(.vertical, 16)
            .overlay(alignment: .bottom) { Rectangle().fill(TitheDark.hairline).frame(height: 1) }
        }
    }

    // MARK: - Redirect recommendation card (kept, restyled onto TitheDark)

    /// One sentence + one CTA + a quiet dismiss. Applying writes the
    /// recommended method through OnboardingState (the same App Group write
    /// Settings makes) and confirms in-card; dismissing snoozes the card for
    /// the rest of the day.
    func recommendationCard(_ rec: RedirectRecommendation) -> some View {
        typealias Copy = RedirectRecommendationEngine.Copy
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center) {
                Text(Copy.cardKicker.uppercased())
                    .font(TitheType.eyebrow11)
                    .tracking(TitheType.Tracking.eyebrow11)
                    .foregroundColor(TitheDark.ink62)
                Spacer()
                Button(action: dismissRecommendation) {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(TitheDark.ink62)
                        // 44pt target around the 11pt glyph; visual size unchanged.
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressOpacityStyle(pressedOpacity: 0.7))
                .accessibilityLabel("Dismiss suggestion")
                .accessibilityHint("Hides this suggestion for the rest of the day")
            }

            Text(recommendationApplied ? Copy.appliedConfirmation(for: rec.method) : rec.rationale)
                .font(TitheType.body17)
                .foregroundColor(TitheDark.ink)
                .fixedSize(horizontal: false, vertical: true)

            if !recommendationApplied {
                Button(action: { applyRecommendation(rec) }) {
                    Text(Copy.ctaLabel(for: rec.method).uppercased())
                        .font(TitheType.eyebrow11)
                        .tracking(TitheType.Tracking.eyebrow11)
                        .foregroundColor(TitheDark.ink)
                        .padding(.horizontal, 12)
                        .frame(minHeight: 36)
                        .overlay(Capsule().strokeBorder(TitheDark.hairline, lineWidth: 1))
                        .contentShape(Capsule())
                }
                .buttonStyle(PressOpacityStyle(pressedOpacity: 0.7))
                .accessibilityLabel(Copy.ctaLabel(for: rec.method))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(TitheDark.hairline, lineWidth: 1)
        )
        .accessibilityElement(children: .contain)
    }

    /// Computed once per appearance. Nothing renders when the engine returns
    /// nil or the card was dismissed earlier today.
    func loadRecommendationIfNeeded() {
        guard recommendation == nil,
              !recommendationApplied,
              !RedirectRecommendationEngine.CardDismissal.isDismissedToday() else { return }
        recommendation = RedirectRecommendationEngine(modelContext: modelContext).recommendation()
    }

    /// Deliberate, user-initiated method change — identical to the write
    /// Settings makes (OnboardingState persists to AppGroup.Keys.selectedMethod).
    func applyRecommendation(_ rec: RedirectRecommendation) {
        TitheHaptics.selection()
        onboardingState.selectedMethod = rec.method
        withAnimation { recommendationApplied = true }
    }

    func dismissRecommendation() {
        RedirectRecommendationEngine.CardDismissal.recordDismissal()
        withAnimation { recommendation = nil }
    }

    // MARK: - Duration wheel sheet (kept from the old cover)

    var durationWheelSheet: some View {
        VStack(spacing: Space.lg) {
            AppText.eyebrow("Custom duration").padding(.top, Space.xl)
            HStack(spacing: 0) {
                Picker("Hours", selection: $pickerHours) {
                    ForEach(0...8, id: \.self) { Text("\($0) hr").tag($0) }
                }
                .pickerStyle(.wheel).frame(width: 120, height: 150).clipped()
                Picker("Minutes", selection: $pickerMinutes) {
                    ForEach(0..<60, id: \.self) { Text("\($0) min").tag($0) }
                }
                .pickerStyle(.wheel).frame(width: 120, height: 150).clipped()
            }
            .onChange(of: pickerHours) { _, _ in syncCustomDuration() }
            .onChange(of: pickerMinutes) { _, _ in syncCustomDuration() }

            SolidPill(title: "Set") { showWheelSheet = false }
                .padding(.horizontal, Space.xl)
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .background(AppColor.mist.ignoresSafeArea())
        .presentationDetents([.height(320)])
    }

    func syncCustomDuration() {
        let total = pickerHours * 60 + pickerMinutes
        if total > 0 { durationMinutes = min(total, 480) }
    }
}
