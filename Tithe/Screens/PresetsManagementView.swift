import SwiftUI

struct PresetsManagementView: View {

    @Environment(\.colorScheme) var colorScheme
    @State private var presets: [SessionPreset] = []
    @State private var editingPreset: SessionPreset?
    @State private var editName: String = ""

    // MARK: - Colors (Adaptive)

    private var backgroundColor: Color {
        colorScheme == .dark ? DashboardColors.deepOlive : DashboardColors.cream
    }

    private var surfaceColor: Color {
        colorScheme == .dark ? DashboardColors.oliveSurface : Color.white
    }

    private var primaryText: Color {
        colorScheme == .dark ? DashboardColors.warmWhite : DashboardColors.ink
    }

    private var secondaryText: Color {
        DashboardColors.sage
    }

    private var accentColor: Color {
        DashboardColors.courtGreen
    }

    private var dividerColor: Color {
        colorScheme == .dark
            ? DashboardColors.sage.opacity(0.2)
            : DashboardColors.ink.opacity(0.08)
    }

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if presets.isEmpty {
                    emptyState
                } else {
                    ForEach(presets) { preset in
                        presetRow(preset)
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 40)
        }
        .background(backgroundColor.ignoresSafeArea())
        .navigationTitle("Presets")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { presets = PresetStore().load() }
        .alert("Rename Preset", isPresented: Binding(
            get: { editingPreset != nil },
            set: { if !$0 { editingPreset = nil } }
        )) {
            TextField("Name", text: $editName)
            Button("Save") { saveRename() }
            Button("Cancel", role: .cancel) { editingPreset = nil }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 12) {
            Text("No presets yet")
                .font(.custom("Inter-Medium", size: 16))
                .foregroundColor(primaryText)
            Text("Complete a session to save it as a preset.")
                .font(.custom("Inter-Regular", size: 14))
                .foregroundColor(secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
    }

    // MARK: - Preset Row

    private func presetRow(_ preset: SessionPreset) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(preset.name)
                    .font(.custom("Inter-Medium", size: 15))
                    .foregroundColor(primaryText)

                Text("\(preset.durationMinutes) min \u{00B7} \(preset.selectedAppNames.count) apps")
                    .font(.custom("Inter-Regular", size: 13))
                    .foregroundColor(secondaryText)
            }

            Spacer()

            // Edit (rename) button
            Button {
                editingPreset = preset
                editName = preset.name
            } label: {
                Image(systemName: "pencil")
                    .font(.system(size: 14))
                    .foregroundColor(secondaryText)
            }

            // Delete button
            Button {
                deletePreset(preset)
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 14))
                    .foregroundColor(DashboardColors.sage.opacity(0.6))
            }
            .padding(.leading, 12)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(surfaceColor)
        .cornerRadius(12)
    }

    // MARK: - Actions

    private func deletePreset(_ preset: SessionPreset) {
        presets.removeAll { $0.id == preset.id }
        PresetStore().save(presets)
    }

    private func saveRename() {
        guard let editing = editingPreset,
              let idx = presets.firstIndex(where: { $0.id == editing.id }) else {
            editingPreset = nil
            return
        }
        let trimmed = editName.trimmingCharacters(in: .whitespaces)
        if !trimmed.isEmpty {
            presets[idx].name = trimmed
            PresetStore().save(presets)
        }
        editingPreset = nil
    }
}

#Preview {
    NavigationStack {
        PresetsManagementView()
            .preferredColorScheme(.dark)
    }
}
