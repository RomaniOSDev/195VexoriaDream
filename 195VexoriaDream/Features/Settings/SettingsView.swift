import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: AppDataStore

    @State private var showResetAlert = false

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    var body: some View {
        NavigationStack {
            ZStack{
                AppBackgroundView()
                
                ScrollView {
                    VStack(spacing: 20) {
                        enhancedStatsCard
                            .padding(.horizontal, 16)
                        
                        settingsCard
                            .padding(.horizontal, 16)
                        
                        AchievementsGridView()
                            .padding(.horizontal, 16)
                        
                        Text("Version \(appVersion)")
                            .font(.caption)
                            .foregroundStyle(Color("AppTextSecondary"))
                            .frame(maxWidth: .infinity)
                            .padding(.top, 8)
                            .padding(.bottom, 100)
                    }
                    .padding(.top, 8)
                }
                .navigationTitle("Settings")
                .navigationBarTitleDisplayMode(.large)
                .appNavigationStyle()
                .alert("Reset All Data?", isPresented: $showResetAlert) {
                    Button("Cancel", role: .cancel) {
                        FeedbackService.lightTap()
                    }
                    Button("Reset", role: .destructive) {
                        FeedbackService.mediumTap()
                        store.resetAllData()
                    }
                } message: {
                    Text("This will permanently delete all notes, themes, and progress. This action cannot be undone.")
                }
            }
        }
    }

    private var enhancedStatsCard: some View {
        AppCardContainer(accent: Color("AppPrimary"), showAccentBar: false, elevated: true) {
            VStack(alignment: .leading, spacing: 14) {
                AppSectionHeader(title: "Your Progress", subtitle: "Reading activity overview", icon: "chart.line.uptrend.xyaxis")

                HStack(spacing: 10) {
                    AppStatBlock(icon: "note.text", value: "\(store.itemsCreated)", label: "Notes")
                    AppStatBlock(icon: "clock.fill", value: "\(store.totalMinutesUsed)", label: "Minutes")
                    AppStatBlock(icon: "flame.fill", value: "\(store.streakDays)", label: "Streak")
                }

                HStack(spacing: 10) {
                    AppStatBlock(icon: "books.vertical.fill", value: "\(store.books.count)", label: "Books")
                    AppStatBlock(icon: "tag.fill", value: "\(store.themes.count)", label: "Themes")
                    AppStatBlock(icon: "trophy.fill", value: "\(store.achievementsUnlocked.count)", label: "Badges")
                }
            }
            .padding(14)
        }
    }

    private var settingsCard: some View {
        AppCardContainer(accent: Color("AppAccent"), showAccentBar: false, elevated: true) {
            VStack(spacing: 0) {
                Button {
                    FeedbackService.lightTap()
                    AppExternalLink.privacyPolicy.open()
                } label: {
                    SettingsRowCell(title: "Privacy Policy", icon: "hand.raised.fill")
                }
                .buttonStyle(.plain)

                divider

                Button {
                    FeedbackService.lightTap()
                    AppExternalLink.rateApp()
                } label: {
                    SettingsRowCell(title: "Rate App", icon: "star.fill", tint: Color("AppAccent"))
                }
                .buttonStyle(.plain)

                divider

                Button {
                    FeedbackService.lightTap()
                    AppExternalLink.support.open()
                } label: {
                    SettingsRowCell(title: "Support", icon: "envelope.fill")
                }
                .buttonStyle(.plain)

                divider

                Button {
                    FeedbackService.lightTap()
                    showResetAlert = true
                } label: {
                    SettingsRowCell(title: "Reset All Data", icon: "trash.fill", isDestructive: true)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(Color("AppBackground").opacity(0.6))
            .frame(height: 1)
            .padding(.leading, 68)
    }
}
