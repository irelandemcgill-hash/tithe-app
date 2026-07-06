import ActivityKit
import SwiftUI
import WidgetKit

// MARK: - TitheWidgets
//
// The platform beachhead (North Star Vision §5): the session's countdown and
// stake on the Lock Screen and in the Dynamic Island, and the Ledger —
// "hours reclaimed" — as ambient presence on the Home Screen.
//
// Register: the Live Activity is a money/consequence surface → clear, spare,
// no wit. The Ledger widget is the world's warmth → one number, one line.
// Both use fixed design tokens (TitheDesignSystem is a member of this
// target); the espresso ground on the activity matches the in-app active
// session; the Ledger sits on the light ground like the Dashboard.
//
// Deliberate refusals (restraint is the law): no interactive buttons, no
// confetti thresholds, no streak chips, no red badging, no mid-session
// updates that tap the member on the shoulder.

@main
struct TitheWidgetsBundle: WidgetBundle {
    var body: some Widget {
        TitheSessionLiveActivity()
        TitheLedgerWidget()
    }
}

// MARK: - Session Live Activity (Lock Screen + Dynamic Island)

struct TitheSessionLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: TitheSessionAttributes.self) { context in
            // Lock Screen / banner presentation
            LockScreenSessionView(context: context)
                .activityBackgroundTint(TitheColors.espressoDeep)
                .activitySystemActionForegroundColor(TitheColors.cream)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text("TITHE")
                        .font(TitheTypography.captionLarge)
                        .tracking(3)
                        .foregroundColor(TitheColors.cream.opacity(TitheOpacity.intense))
                        .padding(.leading, TitheSpacing.sm)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(timerInterval: context.attributes.startedAt...context.state.scheduledEnd,
                         countsDown: true)
                        .font(TitheTypography.headlineSmall)
                        .monospacedDigit()
                        .foregroundColor(TitheColors.cream)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .padding(.trailing, TitheSpacing.sm)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text(context.attributes.consequenceLine)
                        .font(TitheTypography.bodySmall)
                        .foregroundColor(TitheColors.cream.opacity(TitheOpacity.intense))
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.bottom, TitheSpacing.xs)
                }
            } compactLeading: {
                Image(systemName: "circle.fill")
                    .font(.system(size: 8))
                    .foregroundColor(TitheColors.cream)
                    .accessibilityHidden(true)
            } compactTrailing: {
                Text(timerInterval: context.attributes.startedAt...context.state.scheduledEnd,
                     countsDown: true)
                    .font(TitheTypography.captionLarge)
                    .monospacedDigit()
                    .foregroundColor(TitheColors.cream)
                    .frame(maxWidth: 44)
            } minimal: {
                Image(systemName: "circle.fill")
                    .font(.system(size: 8))
                    .foregroundColor(TitheColors.cream)
                    .accessibilityHidden(true)
            }
        }
    }
}

private struct LockScreenSessionView: View {
    let context: ActivityViewContext<TitheSessionAttributes>

    var body: some View {
        VStack(alignment: .leading, spacing: TitheSpacing.sm) {
            HStack(alignment: .firstTextBaseline) {
                Text("In session")
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.cream.opacity(TitheOpacity.intense))
                Spacer()
                Text(timerInterval: context.attributes.startedAt...context.state.scheduledEnd,
                     countsDown: true)
                    .font(TitheTypography.headlineLarge)
                    .monospacedDigit()
                    .foregroundColor(TitheColors.cream)
                    .frame(maxWidth: 120, alignment: .trailing)
            }

            // The stake, stated plainly — clear register, no decoration.
            Text(context.attributes.consequenceLine)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.intense))
                .lineLimit(1)
        }
        .padding(TitheSpacing.lg)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Ledger widget (Home + Lock Screen)

/// "Hours reclaimed sitting quietly on your home screen is the retention
/// mechanic and the brand statement at once." — North Star Vision §5.
/// One honest number that grows. No streaks, no celebration.
struct TitheLedgerWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "TitheLedgerWidget", provider: LedgerTimelineProvider()) { entry in
            LedgerWidgetView(entry: entry)
        }
        .configurationDisplayName("Hours reclaimed")
        .description("The running total of the life you got back.")
        .supportedFamilies([.systemSmall, .accessoryRectangular, .accessoryInline])
    }
}

struct LedgerEntry: TimelineEntry {
    let date: Date
    let hoursReclaimed: Double
    let sessionsCount: Int
}

struct LedgerTimelineProvider: TimelineProvider {

    private static let suiteName = "group.com.takeyourtithe.tithe"

    private func snapshotEntry() -> LedgerEntry {
        let defaults = UserDefaults(suiteName: Self.suiteName)
        return LedgerEntry(
            date: Date(),
            hoursReclaimed: defaults?.double(forKey: "tithe.ledger.hoursTotal") ?? 0,
            sessionsCount: defaults?.integer(forKey: "tithe.ledger.sessionsCount") ?? 0
        )
    }

    func placeholder(in context: Context) -> LedgerEntry {
        LedgerEntry(date: Date(), hoursReclaimed: 12.5, sessionsCount: 24)
    }

    func getSnapshot(in context: Context, completion: @escaping (LedgerEntry) -> Void) {
        completion(context.isPreview ? placeholder(in: context) : snapshotEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<LedgerEntry>) -> Void) {
        // The app reloads timelines whenever a session records; the daily
        // refresh below is only a fallback so the widget never goes stale
        // if the app isn't opened.
        let entry = snapshotEntry()
        let nextRefresh = Calendar.current.date(byAdding: .hour, value: 24, to: Date()) ?? Date().addingTimeInterval(86_400)
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }
}

struct LedgerWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: LedgerEntry

    private var hoursText: String {
        // One decimal under 100 hours; whole numbers after — the number
        // stays readable as it grows into the "measured in days" register.
        entry.hoursReclaimed < 100
            ? String(format: "%.1f", entry.hoursReclaimed)
            : String(format: "%.0f", entry.hoursReclaimed)
    }

    var body: some View {
        switch family {
        case .accessoryInline:
            Text("\(hoursText) hours reclaimed")
                .widgetContainerBackground()

        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 2) {
                Text(hoursText)
                    .font(TitheTypography.headlineSmall)
                    .monospacedDigit()
                Text("hours reclaimed")
                    .font(TitheTypography.captionLarge)
                    .opacity(TitheOpacity.intense)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            .widgetContainerBackground()

        default: // .systemSmall
            VStack(alignment: .leading, spacing: TitheSpacing.xs) {
                Text("TITHE")
                    .font(TitheTypography.captionLarge)
                    .tracking(3)
                    .foregroundColor(TitheColors.secondaryText)
                Spacer(minLength: 0)
                Text(hoursText)
                    .font(TitheTypography.displayMedium)
                    .monospacedDigit()
                    .foregroundColor(TitheColors.primaryText)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                Text("hours reclaimed")
                    .font(TitheTypography.bodySmall)
                    .foregroundColor(TitheColors.secondaryText)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(TitheSpacing.md)
            .accessibilityElement(children: .combine)
            .widgetContainerBackground(TitheColors.background)
        }
    }
}

// MARK: - Container-background compatibility

private extension View {
    /// iOS 17 requires containerBackground on widget content.
    @ViewBuilder
    func widgetContainerBackground(_ color: Color? = nil) -> some View {
        if let color {
            containerBackground(color, for: .widget)
        } else {
            containerBackground(.clear, for: .widget)
        }
    }
}
