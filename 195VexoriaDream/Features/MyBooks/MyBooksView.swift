import SwiftUI

struct MyBooksView: View {
    @EnvironmentObject private var store: AppDataStore
    @StateObject private var viewModel = MyBooksViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()

                Group {
                    if store.books.isEmpty {
                        ScrollView {
                            AppEmptyState(
                                icon: "books.vertical.fill",
                                title: "Build your library",
                                message: "Add the books you're reading, planning to read, or have finished."
                            )
                            .padding(.top, 40)
                        }
                    } else {
                        List {
                            Section {
                                HStack(spacing: 10) {
                                    AppStatBlock(icon: "book.fill", value: "\(store.books.count)", label: "Books")
                                    AppStatBlock(
                                        icon: "book.circle.fill",
                                        value: "\(store.books.filter { $0.status == .reading }.count)",
                                        label: "Reading"
                                    )
                                    AppStatBlock(
                                        icon: "checkmark.circle.fill",
                                        value: "\(store.books.filter { $0.status == .finished }.count)",
                                        label: "Done"
                                    )
                                }
                                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 8, trailing: 16))
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                            }

                            ForEach(store.books) { book in
                                NavigationLink(value: book) {
                                    BookCellView(
                                        book: book,
                                        noteCount: store.notes(for: book.id).count,
                                        readingMinutes: store.readingMinutes(for: book.id),
                                        showChevron: false
                                    )
                                }
                                .buttonStyle(PressableCardStyle())
                                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button(role: .destructive) {
                                        FeedbackService.lightTap()
                                        store.deleteBook(id: book.id)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }

                                    Button {
                                        FeedbackService.lightTap()
                                        viewModel.openEditBook(book)
                                    } label: {
                                        Label("Edit", systemImage: "pencil")
                                    }
                                    .tint(Color("AppPrimary"))

                                    Button {
                                        FeedbackService.lightTap()
                                        viewModel.exportBook(book, notes: store.notes(for: book.id))
                                    } label: {
                                        Label("Export", systemImage: "square.and.arrow.up")
                                    }
                                    .tint(Color("AppAccent"))
                                }
                            }
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                        .padding(.bottom, 80)
                    }
                }

                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        FloatingActionButton {
                            viewModel.openAddBook()
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 16)
                    }
                }
            }
            .navigationTitle("My Books")
            .navigationBarTitleDisplayMode(.large)
            .appNavigationStyle()
            .navigationDestination(for: Book.self) { book in
                BookDetailView(book: book)
            }
            .sheet(isPresented: $viewModel.showingEditor) {
                BookEditorView(book: viewModel.editingBook) { book, isNew in
                    if isNew {
                        store.addBook(book)
                        FeedbackService.success()
                    } else {
                        store.updateBook(book)
                        FeedbackService.success()
                    }
                }
            }
            .sheet(item: $viewModel.shareItem) { item in
                ShareSheet(items: item.items)
            }
        }
    }
}
