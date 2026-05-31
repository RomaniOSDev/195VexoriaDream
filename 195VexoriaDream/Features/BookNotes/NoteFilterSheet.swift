import SwiftUI

struct NoteFilterSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: AppDataStore

    @Binding var filter: NoteFilter

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()

                ScrollView {
                    VStack(spacing: 16) {
                        AppCardContainer(accent: Color("AppPrimary"), showAccentBar: false) {
                            VStack(alignment: .leading, spacing: 14) {
                                AppSectionHeader(title: "Date & Favorites", icon: "calendar")

                                Picker("Date", selection: $filter.dateRange) {
                                    ForEach(DateFilterRange.allCases) { range in
                                        Text(range.rawValue).tag(range)
                                    }
                                }
                                .tint(Color("AppPrimary"))

                                Toggle(isOn: $filter.favoritesOnly) {
                                    Text("Favorites Only")
                                        .foregroundStyle(Color("AppTextPrimary"))
                                }
                                .tint(Color("AppPrimary"))
                            }
                            .padding(14)
                        }

                        AppCardContainer(accent: Color("AppAccent"), showAccentBar: false) {
                            VStack(alignment: .leading, spacing: 14) {
                                AppSectionHeader(title: "Book & Theme", icon: "books.vertical")

                                Picker("Book", selection: bookSelection) {
                                    Text("All Books").tag("")
                                    ForEach(store.books) { book in
                                        Text(book.title).tag(book.id.uuidString)
                                    }
                                }
                                .tint(Color("AppPrimary"))

                                Picker("Theme", selection: themeSelection) {
                                    Text("All Themes").tag("")
                                    ForEach(store.sortedThemes()) { theme in
                                        Text(theme.name).tag(theme.name)
                                    }
                                }
                                .tint(Color("AppPrimary"))
                            }
                            .padding(14)
                        }

                        AppSecondaryButton(title: "Reset Filters", icon: "arrow.counterclockwise") {
                            filter = NoteFilter()
                            dismiss()
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .appNavigationStyle()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        FeedbackService.lightTap()
                        dismiss()
                    }
                    .foregroundStyle(Color("AppPrimary"))
                    .fontWeight(.semibold)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private var bookSelection: Binding<String> {
        Binding(
            get: { filter.bookId?.uuidString ?? "" },
            set: { newValue in
                filter.bookId = newValue.isEmpty ? nil : UUID(uuidString: newValue)
            }
        )
    }

    private var themeSelection: Binding<String> {
        Binding(
            get: { filter.theme ?? "" },
            set: { newValue in
                filter.theme = newValue.isEmpty ? nil : newValue
            }
        )
    }
}
