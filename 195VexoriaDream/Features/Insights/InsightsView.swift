import SwiftUI

struct InsightsView: View {
    @EnvironmentObject private var store: AppDataStore
    @EnvironmentObject private var tabRouter: TabRouter
    @StateObject private var viewModel = InsightsViewModel()
    @State private var sortMode: InsightSortMode = .frequency

    private var themeNotes: [ThemeNote] {
        store.themeNotes(mode: sortMode)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()

                ScrollView {
                    VStack(spacing: 20) {
                    CustomSegmentBar(
                        items: InsightSortMode.allCases,
                        selection: $sortMode,
                        icon: { $0.icon }
                    )
                    .padding(.horizontal, 16)

                    if store.notes.isEmpty {
                        chartEmptyState
                    } else if sortMode == .forgotten && themeNotes.isEmpty {
                        infoCard(icon: "checkmark.seal.fill", title: "All themes are active", message: "Every theme was updated within the last 30 days.")
                    } else if sortMode == .topWeek && themeNotes.isEmpty {
                        infoCard(icon: "calendar", title: "Quiet week", message: "No notes were updated this week. Keep reading!")
                    } else if !themeNotes.isEmpty {
                        ThemeFrequencyChart(themeNotes: themeNotes, title: chartTitle)
                            .frame(height: min(CGFloat(themeNotes.prefix(6).count) * 36 + 48, 240))
                            .padding(.horizontal, 16)
                    } else {
                        chartEmptyState
                    }

                    if !themeNotes.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            AppSectionHeader(title: "Theme Breakdown", subtitle: sortMode.rawValue, icon: sortMode.icon)
                                .padding(.horizontal, 16)

                            LazyVStack(spacing: 12) {
                                ForEach(Array(themeNotes.enumerated()), id: \.element.id) { index, themeNote in
                                    NavigationLink(value: themeNote) {
                                        InsightThemeCellView(
                                            themeNote: themeNote,
                                            sortMode: sortMode,
                                            rank: index + 1
                                        )
                                    }
                                    .buttonStyle(PressableCardStyle())
                                    .simultaneousGesture(TapGesture().onEnded {
                                        FeedbackService.lightTap()
                                        store.currentThemeIndex = index
                                        store.completeSession()
                                    })
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }

                    AppPrimaryButton(title: "Add New Note", icon: "plus") {
                        viewModel.triggerAddNoteAnimation()
                        tabRouter.selectedTab = .notes
                        tabRouter.notesSegment = .notes
                        tabRouter.shouldOpenAddNote = true
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 100)
                }
                .padding(.top, 8)
            }
            }
            .navigationTitle("Insights")
            .navigationBarTitleDisplayMode(.large)
            .appNavigationStyle()
            .navigationDestination(for: ThemeNote.self) { themeNote in
                ThemeDetailView(themeNote: themeNote)
            }
        }
    }

    private var chartTitle: String {
        switch sortMode {
        case .frequency: return "Notes by Theme"
        case .topWeek: return "Top Themes This Week"
        case .forgotten: return "Forgotten Themes"
        }
    }

    private var chartEmptyState: some View {
        AppCardContainer(accent: Color("AppPrimary"), showAccentBar: false, elevated: true) {
            AppEmptyState(
                icon: "chart.bar.fill",
                title: "Insights await",
                message: "Add notes with themes to unlock visual breakdowns of your reading."
            )
            .padding(.vertical, 8)
        }
        .padding(.horizontal, 16)
    }

    private func infoCard(icon: String, title: String, message: String) -> some View {
        AppCardContainer(accent: Color("AppAccent"), showAccentBar: false, elevated: true) {
            HStack(spacing: 14) {
                AppIconBadge(systemImage: icon, size: 44, tint: Color("AppAccent"))
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(Color("AppTextPrimary"))
                    Text(message)
                        .font(.subheadline)
                        .foregroundStyle(Color("AppTextSecondary"))
                }
            }
            .padding(14)
        }
        .padding(.horizontal, 16)
    }
}

private struct ThemeFrequencyChart: View {
    let themeNotes: [ThemeNote]
    let title: String

    private var maxCount: Int {
        themeNotes.map(\.noteCount).max() ?? 1
    }

    var body: some View {
        AppCardContainer(accent: Color("AppPrimary"), showAccentBar: false, elevated: true) {
            VStack(alignment: .leading, spacing: 14) {
                AppSectionHeader(title: title, icon: "chart.bar.fill")

                ForEach(Array(themeNotes.prefix(6).enumerated()), id: \.element.id) { index, themeNote in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(themeNote.title)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color("AppTextPrimary"))
                                .lineLimit(1)
                            Spacer()
                            Text("\(themeNote.noteCount)")
                                .font(.caption.bold())
                                .foregroundStyle(Color("AppPrimary"))
                        }

                        AppProgressBar(
                            progress: Double(themeNote.noteCount) / Double(max(maxCount, 1)),
                            height: 10,
                            colors: barColors(for: index)
                        )
                    }
                }
            }
            .padding(14)
        }
    }

    private func barColors(for index: Int) -> [Color] {
        index % 2 == 0
            ? [Color("AppPrimary"), Color("AppAccent")]
            : [Color("AppAccent"), Color("AppPrimary")]
    }
}
