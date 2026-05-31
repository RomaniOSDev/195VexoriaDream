import SwiftUI

struct ThemeOrganizerView: View {
    @EnvironmentObject private var store: AppDataStore
    @StateObject private var viewModel = ThemeOrganizerViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()

                VStack(spacing: 0) {
                    CustomSegmentBar(
                        items: ThemeSortOrder.allCases,
                        selection: $store.sortOrder,
                        icon: { order in
                            order == .alphabetical ? "textformat.abc" : "list.number"
                        }
                    )
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)

                    Group {
                        if store.themes.isEmpty {
                            ScrollView {
                                AppEmptyState(
                                    icon: "bookmark.circle.fill",
                                    title: "Organize your thoughts",
                                    message: "Create themes to group notes by topic, character, or idea."
                                )
                                .padding(.top, 40)
                            }
                        } else {
                            List {
                                ForEach(Array(store.sortedThemes().enumerated()), id: \.element.id) { index, theme in
                                    ThemeCellView(
                                        theme: theme,
                                        noteCount: store.noteCount(forTheme: theme.name),
                                        rank: index + 1
                                    )
                                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                                    .listRowSeparator(.hidden)
                                    .listRowBackground(Color.clear)
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        FeedbackService.lightTap()
                                        viewModel.openEditTheme(theme)
                                    }
                                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                        Button(role: .destructive) {
                                            FeedbackService.lightTap()
                                            store.deleteTheme(id: theme.id)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }

                                        Button {
                                            FeedbackService.lightTap()
                                            viewModel.openEditTheme(theme)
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
                }

                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        FloatingActionButton {
                            viewModel.openAddTheme()
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 16)
                    }
                }

                SuccessCheckmarkOverlay(isVisible: $viewModel.showSuccessCheckmark)
            }
            .navigationTitle("Themes")
            .navigationBarTitleDisplayMode(.large)
            .appNavigationStyle()
            .sheet(isPresented: $viewModel.showingEditor) {
                ThemeEditorView(
                    theme: viewModel.editingTheme,
                    onSave: { theme, isNew in
                        if isNew {
                            store.addTheme(theme)
                        } else {
                            store.updateTheme(theme)
                        }
                        viewModel.themeSaved(isNew: isNew)
                    }
                )
            }
        }
    }
}

extension ThemeSortOrder: Identifiable {
    var id: String { rawValue }
}
