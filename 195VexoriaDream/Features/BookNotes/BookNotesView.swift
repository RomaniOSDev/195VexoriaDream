import SwiftUI

struct BookNotesView: View {
    @EnvironmentObject private var store: AppDataStore
    @EnvironmentObject private var tabRouter: TabRouter
    @StateObject private var viewModel = BookNotesViewModel()

    private var displayedNotes: [Note] {
        store.sortedNotes(filter: viewModel.filter)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()

                Group {
                    if store.notes.isEmpty {
                        ScrollView {
                            AppEmptyState(
                                icon: "book",
                                title: "Your notes live here",
                                message: "Capture insights, quotes, and ideas from the books you read."
                            )
                            .padding(.top, 40)
                        }
                    } else if displayedNotes.isEmpty {
                        ScrollView {
                            AppEmptyState(
                                icon: "magnifyingglass",
                                title: "No matches found",
                                message: "Try adjusting your search or filters to find what you need.",
                                actionTitle: "Clear Filters",
                                action: { viewModel.filter = NoteFilter() }
                            )
                            .padding(.top, 40)
                        }
                    } else {
                        List {
                            Section {
                                QuickStatsStrip(
                                    notes: store.notes.count,
                                    books: store.books.count,
                                    pinned: store.notes.filter(\.isPinned).count
                                )
                                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                            }

                            if viewModel.filter.isActive {
                                Section {
                                    FilterChipBar(filter: viewModel.filter) {
                                        FeedbackService.lightTap()
                                        viewModel.filter = NoteFilter()
                                    }
                                    .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 8, trailing: 0))
                                    .listRowSeparator(.hidden)
                                    .listRowBackground(Color.clear)
                                }
                            }

                            ForEach(displayedNotes) { note in
                                NoteCellView(note: note, book: store.book(for: note.bookId))
                                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                                    .listRowSeparator(.hidden)
                                    .listRowBackground(Color.clear)
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        FeedbackService.lightTap()
                                        viewModel.openEditNote(note)
                                    }
                                    .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                        Button {
                                            FeedbackService.lightTap()
                                            store.togglePin(noteId: note.id)
                                        } label: {
                                            Label(note.isPinned ? "Unpin" : "Pin", systemImage: note.isPinned ? "pin.slash" : "pin")
                                        }
                                        .tint(Color("AppAccent"))

                                        Button {
                                            FeedbackService.lightTap()
                                            store.toggleFavorite(noteId: note.id)
                                        } label: {
                                            Label(note.isFavorite ? "Unstar" : "Star", systemImage: note.isFavorite ? "star.slash" : "star")
                                        }
                                        .tint(Color("AppPrimary"))
                                    }
                                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                        Button(role: .destructive) {
                                            FeedbackService.lightTap()
                                            store.deleteNote(id: note.id)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }

                                        Button {
                                            FeedbackService.lightTap()
                                            viewModel.shareNote(note, book: store.book(for: note.bookId))
                                        } label: {
                                            Label("Share", systemImage: "square.and.arrow.up")
                                        }
                                        .tint(Color("AppAccent"))

                                        Button {
                                            FeedbackService.lightTap()
                                            viewModel.openEditNote(note)
                                        } label: {
                                            Label("Edit", systemImage: "pencil")
                                        }
                                        .tint(Color("AppPrimary"))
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
                            viewModel.openAddNote(bookId: tabRouter.pendingBookIdForNote)
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 16)
                    }
                }

                SuccessCheckmarkOverlay(isVisible: $viewModel.showSuccessCheckmark)
            }
            .navigationTitle("Book Notes")
            .navigationBarTitleDisplayMode(.large)
            .appNavigationStyle()
            .searchable(text: $viewModel.filter.searchText, prompt: "Search notes")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        FeedbackService.lightTap()
                        viewModel.showingFilters = true
                    } label: {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: viewModel.filter.isActive ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                                .font(.title3)
                                .foregroundStyle(Color("AppPrimary"))
                            if viewModel.filter.isActive {
                                Circle()
                                    .fill(Color("AppAccent"))
                                    .frame(width: 8, height: 8)
                                    .offset(x: 2, y: -2)
                            }
                        }
                    }
                    .frame(minWidth: 44, minHeight: 44)
                }
            }
            .sheet(isPresented: $viewModel.showingEditor) {
                NoteEditorView(
                    note: viewModel.editingNote,
                    presetBookId: viewModel.presetBookId ?? tabRouter.pendingBookIdForNote,
                    onSave: { note, isNew in
                        if isNew {
                            store.addNote(note)
                        } else {
                            store.updateNote(note)
                        }
                        viewModel.noteSaved(isNew: isNew)
                    }
                )
            }
            .sheet(isPresented: $viewModel.showingFilters) {
                NoteFilterSheet(filter: $viewModel.filter)
            }
            .sheet(item: $viewModel.shareItem) { item in
                ShareSheet(items: item.items)
            }
            .onChange(of: tabRouter.shouldOpenAddNote) { shouldOpen in
                if shouldOpen {
                    viewModel.openAddNote(bookId: tabRouter.pendingBookIdForNote)
                    tabRouter.shouldOpenAddNote = false
                    tabRouter.pendingBookIdForNote = nil
                }
            }
        }
    }
}
