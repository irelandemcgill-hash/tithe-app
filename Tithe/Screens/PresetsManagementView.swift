import SwiftUI

struct PresetsManagementView: View {

    @State private var presets: [SessionPreset] = []
    @State private var editingPreset: SessionPreset?
    @State private var editName: String = ""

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
        .background(TitheColors.background.ignoresSafeArea())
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
                .font(TitheTypography.bodyMedium)
                .foregroundColor(TitheColors.primaryText)
            Text("Complete a session to save it as a preset.")
                .font(TitheTypography.bodyXSmall)
                .foregroundColor(TitheColors.secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
    }

    // MARK: - Preset Row

    private func presetRow(_ preset: SessionPreset) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(preset.name)
                    .font(TitheTypography.labelMedium)
                    .foregroundColor(TitheColors.primaryText)

                Text("\(preset.durationMinutes) min \u{00B7} \(preset.selectedAppNames.count) apps")
                    .font(TitheTypography.labelXSmall)
                    .foregroundColor(TitheColors.secondaryText)
            }

            Spacer()

            // Edit (rename) button
            Button {
                editingPreset = preset
                editName = preset.name
            } label: {
                Image(systemName: "pencil")
                    .font(.system(size: 14))
                    .foregroundColor(TitheColors.secondaryText)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("Edit \(preset.name)")

            // Delete button
            Button {
                deletePreset(preset)
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 14))
                    .foregroundColor(TitheColors.secondaryText.opacity(TitheOpacity.heavy))
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("Delete \(preset.name)")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(TitheColors.surface)
        .cornerRadius(TitheRadius.md)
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
