import SwiftUI

struct BookEditorView: View {
    @Environment(\.dismiss) private var dismiss

    let book: Book?
    let onSave: (Book, Bool) -> Void

    @State private var title = ""
    @State private var author = ""
    @State private var status: BookStatus = .planned
    @State private var progressPercent = 0.0
    @State private var titleError = ""
    @State private var shakeTitle = false

    private var isNew: Bool { book == nil }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()

                Form {
                    Section {
                        TextField("Title", text: $title)
                            .foregroundStyle(Color("AppTextPrimary"))
                            .shake(trigger: $shakeTitle)

                        if !titleError.isEmpty {
                            Text(titleError)
                                .font(.caption)
                                .foregroundStyle(.red)
                        }

                        TextField("Author", text: $author)
                            .foregroundStyle(Color("AppTextPrimary"))
                    } header: {
                        Text("Book Details")
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                    .listRowBackground(Color("AppSurface"))

                    Section {
                        Picker("Status", selection: $status) {
                            ForEach(BookStatus.allCases) { s in
                                Text(s.rawValue).tag(s)
                            }
                        }
                        .foregroundStyle(Color("AppTextPrimary"))

                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                CircularProgressRing(
                                    progress: progressPercent / 100,
                                    lineWidth: 6,
                                    size: 64
                                )
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("\(Int(progressPercent))%")
                                        .font(.title2.bold())
                                        .foregroundStyle(Color("AppPrimary"))
                                    Text("Reading progress")
                                        .font(.caption)
                                        .foregroundStyle(Color("AppTextSecondary"))
                                }
                                Spacer()
                            }

                            Slider(value: $progressPercent, in: 0...100, step: 1)
                                .tint(Color("AppPrimary"))
                        }
                    } header: {
                        Text("Reading Status")
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                    .listRowBackground(Color("AppSurface"))
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle(isNew ? "Add Book" : "Edit Book")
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
                        saveBook()
                    }
                    .foregroundStyle(Color("AppPrimary"))
                    .fontWeight(.semibold)
                }
            }
            .onAppear {
                if let book {
                    title = book.title
                    author = book.author
                    status = book.status
                    progressPercent = Double(book.progressPercent)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func saveBook() {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            titleError = "Title is required."
            shakeTitle = true
            FeedbackService.warning()
            return
        }

        titleError = ""
        FeedbackService.mediumTap()

        if var existing = book {
            existing.title = trimmed
            existing.author = author.trimmingCharacters(in: .whitespacesAndNewlines)
            existing.status = status
            existing.progressPercent = Int(progressPercent)
            existing.updatedAt = Date()
            onSave(existing, false)
        } else {
            let newBook = Book(
                title: trimmed,
                author: author.trimmingCharacters(in: .whitespacesAndNewlines),
                status: status,
                progressPercent: Int(progressPercent)
            )
            onSave(newBook, true)
        }

        dismiss()
    }
}
