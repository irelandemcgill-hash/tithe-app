import SwiftUI

// MARK: - SessionSetupView
// Full-screen session configuration: duration pills, mock app list, tithe preview, Start button.
// Presented via fullScreenCover from DashboardView (Plan 03).

struct SessionSetupView: View {

    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var onboardingState: OnboardingState
    @Environment(\.dismiss) var dismiss

    // MARK: - Local State

    @State private var durationMinutes: Int = 25
    @State private var currentAppNames: [String] = []
    @State private var showCustomStepper: Bool = false
    @State private var newAppName: String = ""

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                headerSection
                durationSection
                appSelectionSection
                tithePreviewSection
                Spacer(minLength: 20)
                startButton
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 40)
        }
        .background(DashboardColors.deepOlive.ignoresSafeArea())
        .onAppear {
            durationMinutes = sessionService.durationMinutes
            currentAppNames = sessionService.selectedAppNames

            // Pre-fill from persisted preferences if sessionService has defaults
            if currentAppNames.isEmpty,
               let saved = SessionPreferencesStore().loadSelectedApps() {
                currentAppNames = saved
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack(alignment: .top) {
            Text("Set Your Focus")
                .font(.custom("CormorantGaramond-SemiBold", size: 28))
                .foregroundColor(DashboardColors.warmWhite)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button(action: { dismiss() }) {
                Image(systemName: "xmark")
                    .font(.system(size: 17, weight: .light))
                    .foregroundColor(DashboardColors.sage)
                    .padding(8)
            }
        }
    }

    // MARK: - Duration

    private var durationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Duration")
                .font(.custom("Inter-Medium", size: 14))
                .foregroundColor(DashboardColors.sage)

            HStack(spacing: 10) {
                ForEach([15, 25, 45, 60], id: \.self) { minutes in
                    durationPill(minutes: minutes)
                }
            }

            Button(action: {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showCustomStepper.toggle()
                }
            }) {
                Text(showCustomStepper ? "- Custom" : "+ Custom")
                    .font(.custom("Inter-Medium", size: 14))
                    .foregroundColor(DashboardColors.heritageGold)
            }

            if showCustomStepper {
                Stepper(value: $durationMinutes, in: 5...120, step: 5) {
                    Text("\(durationMinutes) min")
                        .font(.custom("Inter-Regular", size: 14))
                        .foregroundColor(DashboardColors.warmWhite)
                }
                .tint(DashboardColors.courtGreen)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }

    private func durationPill(minutes: Int) -> some View {
        let isSelected = durationMinutes == minutes
        return Button(action: {
            durationMinutes = minutes
            showCustomStepper = false
        }) {
            Text("\(minutes)m")
                .font(.custom("Inter-Medium", size: 14))
                .foregroundColor(isSelected ? DashboardColors.warmWhite : DashboardColors.sage)
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(isSelected ? DashboardColors.courtGreen : DashboardColors.oliveSurface)
                .cornerRadius(20)
        }
    }

    // MARK: - App Selection

    private var appSelectionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Apps to Block")
                .font(.custom("Inter-Medium", size: 14))
                .foregroundColor(DashboardColors.sage)

            if currentAppNames.isEmpty {
                Text("No apps added yet.")
                    .font(.custom("Inter-Regular", size: 14))
                    .foregroundColor(DashboardColors.sage.opacity(0.6))
                    .padding(.vertical, 4)
            } else {
                VStack(spacing: 8) {
                    ForEach(currentAppNames, id: \.self) { name in
                        appNameRow(name: name)
                    }
                }
            }

            addAppRow
        }
    }

    private func appNameRow(name: String) -> some View {
        HStack {
            Text(name)
                .font(.custom("Inter-Regular", size: 15))
                .foregroundColor(DashboardColors.warmWhite)
            Spacer()
            Button(action: {
                currentAppNames.removeAll { $0 == name }
            }) {
                Image(systemName: "minus.circle")
                    .font(.system(size: 18, weight: .light))
                    .foregroundColor(DashboardColors.sage)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(DashboardColors.oliveSurface)
        .cornerRadius(8)
    }

    private var addAppRow: some View {
        HStack(spacing: 10) {
            TextField("Add app name", text: $newAppName)
                .font(.custom("Inter-Regular", size: 15))
                .foregroundColor(DashboardColors.warmWhite)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(DashboardColors.oliveSurface)
                .cornerRadius(8)
                .tint(DashboardColors.courtGreen)

            Button(action: addApp) {
                Text("Add")
                    .font(.custom("Inter-Medium", size: 14))
                    .foregroundColor(DashboardColors.warmWhite)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(DashboardColors.courtGreen)
                    .cornerRadius(8)
            }
            .disabled(newAppName.trimmingCharacters(in: .whitespaces).isEmpty)
        }
    }

    private func addApp() {
        let trimmed = newAppName.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        if !currentAppNames.contains(trimmed) {
            currentAppNames.append(trimmed)
        }
        newAppName = ""
    }

    // MARK: - Tithe Preview

    private var tithePreviewSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Your Tithe")
                .font(.custom("Inter-Medium", size: 14))
                .foregroundColor(DashboardColors.sage)

            if let method = onboardingState.selectedMethod {
                tithePreviewContent(method: method)
            } else {
                Text("Set up your tithe in Settings to enable consequences.")
                    .font(.custom("Inter-Regular", size: 14))
                    .foregroundColor(DashboardColors.sage.opacity(0.6))
            }
        }
    }

    private func tithePreviewContent(method: TitheMethod) -> some View {
        let amountText = String(format: "$%.0f", onboardingState.titheAmount)
        let destination = methodDestination(method: method)

        return HStack(spacing: 4) {
            Text("If you leave early:")
                .font(.custom("Inter-Regular", size: 15))
                .foregroundColor(DashboardColors.sage)
            Text(amountText)
                .font(.custom("Inter-Medium", size: 15))
                .foregroundColor(DashboardColors.courtGreen)
            Text("to \(destination)")
                .font(.custom("Inter-Regular", size: 15))
                .foregroundColor(DashboardColors.sage)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DashboardColors.oliveSurface)
        .cornerRadius(8)
    }

    private func methodDestination(method: TitheMethod) -> String {
        switch method {
        case .future:    return "savings"
        case .cause:     return "charity"
        case .wellbeing: return "a fitness goal"
        }
    }

    // MARK: - Start Button

    private var startButton: some View {
        let canStart = durationMinutes > 0 && !currentAppNames.isEmpty

        return Button(action: {
            SessionPreferencesStore().saveSelectedApps(currentAppNames)
            sessionService.startSession(
                durationMinutes: durationMinutes,
                selectedAppNames: currentAppNames
            )
            dismiss()
        }) {
            Text("Begin Focus")
                .font(.custom("CormorantGaramond-SemiBold", size: 22))
                .foregroundColor(DashboardColors.warmWhite)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(canStart ? DashboardColors.courtGreen : DashboardColors.oliveSurface)
                .cornerRadius(12)
        }
        .disabled(!canStart)
    }
}

// MARK: - Preview

#Preview {
    SessionSetupView()
        .environmentObject(SessionService())
        .environmentObject(OnboardingState())
        .preferredColorScheme(.dark)
}
