import SwiftUI

struct NoteEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: AppDataStore

    let note: Note?
    var presetBookId: UUID?
    let onSave: (Note, Bool) -> Void

    @State private var title = ""
    @State private var content = ""
    @State private var selectedBookId: UUID?
    @State private var kind: NoteKind = .standard
    @State private var quote = ""
    @State private var pageReference = ""
    @State private var chapter = ""
    @State private var selectedThemes: Set<String> = []
    @State private var linkedNoteIds: Set<UUID> = []
    @State private var selectedTemplate: NoteTemplate?
    @State private var titleError = ""
    @State private var shakeTitle = false

    private var isNew: Bool { note == nil }

    private var otherNotes: [Note] {
        store.notes.filter { $0.id != note?.id }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()

                Form {
                    if isNew {
                        Section {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 4) {
                                    ForEach(NoteTemplate.allCases) { template in
                                        TemplateChipView(
                                            template: template,
                                            isSelected: selectedTemplate == template
                                        ) {
                                            FeedbackService.lightTap()
                                            applyTemplate(template)
                                        }
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                        } header: {
                            Text("Templates")
                                .foregroundStyle(Color("AppTextSecondary"))
                        }
                        .listRowBackground(Color.clear)
                    }

                    Section {
                        TextField("Title", text: $title)
                            .foregroundStyle(Color("AppTextPrimary"))
                            .shake(trigger: $shakeTitle)

                        if !titleError.isEmpty {
                            Text(titleError)
                                .font(.caption)
                                .foregroundStyle(.red)
                        }

                        Picker("Book", selection: $selectedBookId) {
                            Text("Select a book").tag(UUID?.none)
                            ForEach(store.books) { book in
                                Text(book.title).tag(Optional(book.id))
                            }
                        }
                        .foregroundStyle(Color("AppTextPrimary"))

                        Picker("Type", selection: $kind) {
                            ForEach(NoteKind.allCases) { k in
                                Text(k.rawValue).tag(k)
                            }
                        }
                        .foregroundStyle(Color("AppTextPrimary"))
                    } header: {
                        Text("Details")
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                    .listRowBackground(Color("AppSurface"))

                    if kind == .quote {
                        Section {
                            TextEditor(text: $quote)
                                .frame(minHeight: 80)
                                .foregroundStyle(Color("AppTextPrimary"))
                                .scrollContentBackground(.hidden)

                            TextField("Chapter", text: $chapter)
                                .foregroundStyle(Color("AppTextPrimary"))

                            TextField("Page", text: $pageReference)
                                .foregroundStyle(Color("AppTextPrimary"))
                        } header: {
                            Text("Quote")
                                .foregroundStyle(Color("AppTextSecondary"))
                        }
                        .listRowBackground(Color("AppSurface"))
                    }

                    Section {
                        TextEditor(text: $content)
                            .frame(minHeight: 120)
                            .foregroundStyle(Color("AppTextPrimary"))
                            .scrollContentBackground(.hidden)
                    } header: {
                        Text(kind == .quote ? "Your Comment" : "Content")
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                    .listRowBackground(Color("AppSurface"))

                    Section {
                        if store.themes.isEmpty {
                            Text("Create themes in the Organize tab to tag notes.")
                                .font(.caption)
                                .foregroundStyle(Color("AppTextSecondary"))
                        } else {
                            ForEach(store.sortedThemes()) { theme in
                                Button {
                                    FeedbackService.lightTap()
                                    toggleTheme(theme.name)
                                } label: {
                                    HStack {
                                        Text(theme.name)
                                            .foregroundStyle(Color("AppTextPrimary"))
                                        Spacer()
                                        if selectedThemes.contains(theme.name) {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundStyle(Color("AppPrimary"))
                                        }
                                    }
                                }
                            }
                        }
                    } header: {
                        Text("Themes")
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                    .listRowBackground(Color("AppSurface"))

                    if !otherNotes.isEmpty {
                        Section {
                            ForEach(otherNotes) { other in
                                Button {
                                    FeedbackService.lightTap()
                                    toggleLinkedNote(other.id)
                                } label: {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(other.title)
                                                .foregroundStyle(Color("AppTextPrimary"))
                                                .lineLimit(1)
                                            Text(other.excerpt)
                                                .font(.caption)
                                                .foregroundStyle(Color("AppTextSecondary"))
                                                .lineLimit(1)
                                        }
                                        Spacer()
                                        if linkedNoteIds.contains(other.id) {
                                            Image(systemName: "link.circle.fill")
                                                .foregroundStyle(Color("AppPrimary"))
                                        }
                                    }
                                }
                            }
                        } header: {
                            Text("Linked Notes")
                                .foregroundStyle(Color("AppTextSecondary"))
                        }
                        .listRowBackground(Color("AppSurface"))
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle(isNew ? "Add Note" : "Edit Note")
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
                        saveNote()
                    }
                    .foregroundStyle(Color("AppPrimary"))
                    .fontWeight(.semibold)
                }
            }
            .onAppear {
                populateFields()
            }
        }
        .presentationDetents([.large])
    }

    private func populateFields() {
        if let note {
            title = note.title
            content = note.content
            selectedBookId = note.bookId
            kind = note.kind
            quote = note.quote
            pageReference = note.pageReference
            chapter = note.chapter
            selectedThemes = Set(note.themes)
            linkedNoteIds = Set(note.linkedNoteIds)
            selectedTemplate = note.template
        } else if let presetBookId {
            selectedBookId = presetBookId
        }
    }

    private func applyTemplate(_ template: NoteTemplate) {
        selectedTemplate = template
        title = template.presetTitle
        content = template.presetContent
        kind = template.suggestedKind
    }

    private func toggleTheme(_ name: String) {
        if selectedThemes.contains(name) {
            selectedThemes.remove(name)
        } else {
            selectedThemes.insert(name)
        }
    }

    private func toggleLinkedNote(_ id: UUID) {
        if linkedNoteIds.contains(id) {
            linkedNoteIds.remove(id)
        } else {
            linkedNoteIds.insert(id)
        }
    }

    private func saveNote() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else {
            titleError = "Title is required."
            shakeTitle = true
            FeedbackService.warning()
            return
        }

        titleError = ""
        FeedbackService.mediumTap()

        let book = selectedBookId.flatMap { store.book(for: $0) }
        let bookTitle = book?.title ?? "General"

        if var existing = note {
            existing.title = trimmedTitle
            existing.content = content
            existing.bookId = selectedBookId
            existing.bookTitle = bookTitle
            existing.kind = kind
            existing.quote = quote
            existing.pageReference = pageReference
            existing.chapter = chapter
            existing.themes = Array(selectedThemes)
            existing.linkedNoteIds = Array(linkedNoteIds)
            existing.template = selectedTemplate
            existing.updatedAt = Date()
            onSave(existing, false)
        } else {
            let newNote = Note(
                title: trimmedTitle,
                content: content,
                themes: Array(selectedThemes),
                bookId: selectedBookId,
                bookTitle: bookTitle,
                kind: kind,
                quote: quote,
                pageReference: pageReference,
                chapter: chapter,
                linkedNoteIds: Array(linkedNoteIds),
                template: selectedTemplate
            )
            onSave(newNote, true)
        }

        dismiss()
    }
}
