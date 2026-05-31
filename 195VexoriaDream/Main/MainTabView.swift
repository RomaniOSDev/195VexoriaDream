import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var store: AppDataStore
    @StateObject private var tabRouter = TabRouter()

    var body: some View {
        ZStack(alignment: .top) {
            AppBackgroundView()

            VStack(spacing: 0) {
                Group {
                    switch tabRouter.selectedTab {
                    case .notes:
                        NotesContainerView()
                    case .organize:
                        OrganizeContainerView()
                    case .settings:
                        SettingsView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                CustomTabBar(selectedTab: $tabRouter.selectedTab)
            }

            if let achievement = store.pendingAchievementBanner {
                AchievementBannerView(achievement: achievement) {
                    store.dismissAchievementBanner()
                }
                .padding(.top, 8)
                .zIndex(10)
            }
        }
        .environmentObject(tabRouter)
    }
}

struct OrganizeContainerView: View {
    @EnvironmentObject private var tabRouter: TabRouter

    var body: some View {
        VStack(spacing: 0) {
            CustomSegmentBar(
                items: OrganizeSegment.allCases,
                selection: $tabRouter.organizeSegment,
                icon: { $0.icon }
            )
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 6)

            switch tabRouter.organizeSegment {
            case .themes:
                ThemeOrganizerView()
            case .insights:
                InsightsView()
            }
        }
    }
}
