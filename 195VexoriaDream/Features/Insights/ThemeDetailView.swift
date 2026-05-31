import SwiftUI

struct ThemeDetailView: View {
    @EnvironmentObject private var store: AppDataStore
    let themeNote: ThemeNote

    @State private var shareItem: ShareableItem?

    var body: some View {
        ZStack {
            AppBackgroundView()

            ScrollView {
                VStack(spacing: 14) {
                AppCardContainer(accent: Color("AppAccent"), showAccentBar: false, elevated: true) {
                    HStack(spacing: 14) {
                        AppIconBadge(systemImage: "tag.fill", size: 48, tint: Color("AppAccent"))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(themeNote.title)
                                .font(.title3.bold())
                                .foregroundStyle(Color("AppTextPrimary"))
                            Text("\(themeNote.noteCount) note\(themeNote.noteCount == 1 ? "" : "s")")
                                .font(.subheadline)
                                .foregroundStyle(Color("AppTextSecondary"))
                            Text("Updated \(themeNote.lastUpdated.formatted(date: .abbreviated, time: .omitted))")
                                .font(.caption)
                                .foregroundStyle(Color("AppTextSecondary"))
                        }
                        Spacer()
                    }
                    .padding(14)
                }

                ForEach(themeNote.notes) { note in
                    ThemeNoteDetailCellView(
                        note: note,
                        book: store.book(for: note.bookId),
                        linkedNotes: store.linkedNotes(for: note),
                        onShare: {
                            let text = ExportService.textForNote(note, book: store.book(for: note.bookId))
                            shareItem = ShareableItem(items: [text])
                        }
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .padding(.bottom, 40)
        }
        }
        .navigationTitle(themeNote.title)
        .navigationBarTitleDisplayMode(.inline)
        .appNavigationStyle()
        .sheet(item: $shareItem) { item in
            ShareSheet(items: item.items)
        }
        .onAppear {
            store.completeSession()
        }
    }
}
