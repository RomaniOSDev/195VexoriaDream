import SwiftUI

struct BookDetailView: View {
    @EnvironmentObject private var store: AppDataStore
    @EnvironmentObject private var tabRouter: TabRouter

    let book: Book

    @State private var showingEditor = false
    @State private var showingNoteEditor = false
    @State private var shareItem: ShareableItem?

    private var currentBook: Book {
        store.book(for: book.id) ?? book
    }

    private var bookNotes: [Note] {
        store.sortNotes(store.notes(for: book.id))
    }

    var body: some View {
        ZStack {
            AppBackgroundView()

            ScrollView {
                VStack(spacing: 16) {
                heroHeader
                statsGrid
                themesSection
                notesSection
                actionButtons
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 40)
        }
        }
        .navigationTitle(currentBook.title)
        .navigationBarTitleDisplayMode(.inline)
        .appNavigationStyle()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    FeedbackService.lightTap()
                    showingEditor = true
                } label: {
                    Image(systemName: "pencil.circle.fill")
                        .font(.title3)
                        .foregroundStyle(Color("AppPrimary"))
                }
                .frame(minWidth: 44, minHeight: 44)
            }
        }
        .sheet(isPresented: $showingEditor) {
            BookEditorView(book: currentBook) { updated, _ in
                store.updateBook(updated)
                FeedbackService.success()
            }
        }
        .sheet(isPresented: $showingNoteEditor) {
            NoteEditorView(
                note: nil,
                presetBookId: book.id,
                onSave: { note, isNew in
                    if isNew { store.addNote(note) }
                    FeedbackService.noteAdded()
                }
            )
        }
        .sheet(item: $shareItem) { item in
            ShareSheet(items: item.items)
        }
    }

    private var heroHeader: some View {
        AppCardContainer(accent: Color("AppPrimary"), elevated: true) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(
                            LinearGradient(
                                colors: [Color("AppPrimary").opacity(0.4), Color("AppAccent").opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 72, height: 100)

                    VStack(spacing: 6) {
                        Image(systemName: currentBook.status.systemImage)
                            .font(.title)
                            .foregroundStyle(Color("AppPrimary"))
                        Text("\(currentBook.progressPercent)%")
                            .font(.caption.bold())
                            .foregroundStyle(Color("AppTextPrimary"))
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    if !currentBook.author.isEmpty {
                        Text("by \(currentBook.author)")
                            .font(.subheadline)
                            .foregroundStyle(Color("AppTextSecondary"))
                    }

                    AppBadge(text: currentBook.status.rawValue, style: .primary)

                    AppProgressBar(progress: Double(currentBook.progressPercent) / 100, height: 8)

                    if let last = store.lastActivity(for: book.id) {
                        Text("Last active \(last.formatted(date: .abbreviated, time: .omitted))")
                            .font(.caption2)
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                }
            }
            .padding(16)
        }
    }

    private var statsGrid: some View {
        HStack(spacing: 10) {
            AppStatBlock(icon: "note.text", value: "\(bookNotes.count)", label: "Notes")
            AppStatBlock(icon: "timer", value: "\(store.readingMinutes(for: book.id))", label: "Minutes")
            AppStatBlock(icon: "tag.fill", value: "\(store.themes(for: book.id).count)", label: "Themes")
        }
    }

    @ViewBuilder
    private var themesSection: some View {
        let themes = store.themes(for: book.id)
        if !themes.isEmpty {
            AppCardContainer(accent: Color("AppAccent"), showAccentBar: false, elevated: true) {
                VStack(alignment: .leading, spacing: 10) {
                    AppSectionHeader(title: "Themes", icon: "tag.fill")
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(themes, id: \.self) { theme in
                                AppBadge(text: theme, style: .accent)
                            }
                        }
                    }
                }
                .padding(14)
            }
        }
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            AppSectionHeader(title: "Notes", subtitle: "\(bookNotes.count) total", icon: "note.text")

            if bookNotes.isEmpty {
                Text("No notes for this book yet.")
                    .font(.subheadline)
                    .foregroundStyle(Color("AppTextSecondary"))
                    .padding(.horizontal, 4)
            } else {
                ForEach(bookNotes.prefix(10)) { note in
                    NoteCellView(note: note, book: currentBook, compact: true)
                }
                if bookNotes.count > 10 {
                    AppBadge(text: "+\(bookNotes.count - 10) more", style: .muted)
                }
            }
        }
    }

    private var actionButtons: some View {
        VStack(spacing: 12) {
            AppPrimaryButton(title: "Add Note", icon: "plus") {
                showingNoteEditor = true
            }

            AppSecondaryButton(title: "Start Reading Session", icon: "timer") {
                tabRouter.notesSegment = .reading
                store.startReadingSession(bookId: book.id)
            }

            Button {
                FeedbackService.lightTap()
                let text = ExportService.textForBook(currentBook, notes: bookNotes)
                if let url = ExportService.temporaryFileURL(text: text, filename: currentBook.title, extension: "txt") {
                    shareItem = ShareableItem(items: [url])
                } else {
                    shareItem = ShareableItem(items: [text])
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "square.and.arrow.up")
                    Text("Export All Notes")
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color("AppTextSecondary"))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            }
            .buttonStyle(.plain)
            .frame(minHeight: 44)
        }
    }
}
