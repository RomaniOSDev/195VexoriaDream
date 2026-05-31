import SwiftUI

struct AchievementsGridView: View {
    @EnvironmentObject private var store: AppDataStore

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    private var unlockedCount: Int {
        store.achievementsUnlocked.count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            AppSectionHeader(
                title: "Achievements",
                subtitle: "\(unlockedCount) of \(Achievement.all.count) unlocked",
                icon: "trophy.fill"
            )

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(Achievement.all) { achievement in
                    AchievementCellView(
                        achievement: achievement,
                        isUnlocked: store.achievementsUnlocked[achievement.id] != nil
                    )
                }
            }
        }
    }
}

struct StatsSummaryCard: View {
    @EnvironmentObject private var store: AppDataStore

    var body: some View {
        AppCardContainer(accent: Color("AppPrimary"), showAccentBar: false, elevated: true) {
            VStack(alignment: .leading, spacing: 12) {
                AppSectionHeader(title: "Summary", icon: "chart.bar.fill")
                HStack(spacing: 0) {
                    statItem(value: "\(store.itemsCreated)", label: "Notes")
                    statItem(value: "\(store.totalMinutesUsed)", label: "Minutes")
                    statItem(value: "\(store.streakDays)", label: "Streak")
                }
            }
            .padding(14)
        }
    }

    private func statItem(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2.bold())
                .foregroundStyle(Color("AppPrimary"))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(.caption)
                .foregroundStyle(Color("AppTextSecondary"))
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
    }
}
