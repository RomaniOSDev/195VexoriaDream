import SwiftUI

struct ThemeEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: AppDataStore

    let theme: Theme?
    let onSave: (Theme, Bool) -> Void

    @State private var name = ""
    @State private var nameError = ""
    @State private var shakeName = false

    private var isNew: Bool { theme == nil }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()

                Form {
                    Section {
                        TextField("Theme name", text: $name)
                            .foregroundStyle(Color("AppTextPrimary"))
                            .shake(trigger: $shakeName)

                        if !nameError.isEmpty {
                            Text(nameError)
                                .font(.caption)
                                .foregroundStyle(.red)
                        }
                    }
                    .listRowBackground(Color("AppSurface"))
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle(isNew ? "New Theme" : "Edit Theme")
            .navigationBarTitleDisplayMode(.inline)
            .appNavigationStyle()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        FeedbackService.lightTap()
                        dismiss()
                    }
                    .foregroundStyle(Color("AppTextSecondary"))
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveTheme()
                    }
                    .foregroundStyle(Color("AppPrimary"))
                    .fontWeight(.semibold)
                }
            }
            .onAppear {
                if let theme {
                    name = theme.name
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func saveTheme() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            nameError = "Theme name is required."
            shakeName = true
            FeedbackService.warning()
            return
        }

        let duplicate = store.themes.contains {
            $0.name.lowercased() == trimmed.lowercased() && $0.id != theme?.id
        }
        if duplicate {
            nameError = "A theme with this name already exists."
            shakeName = true
            FeedbackService.warning()
            return
        }

        nameError = ""
        FeedbackService.mediumTap()

        if var existing = theme {
            existing.name = trimmed
            onSave(existing, false)
        } else {
            let order = store.themes.count
            let newTheme = Theme(name: trimmed, customOrder: order)
            onSave(newTheme, true)
        }

        dismiss()
    }
}
