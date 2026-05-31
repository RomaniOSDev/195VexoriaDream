import Combine
import SwiftUI

enum AppTab: Int, CaseIterable {
    case notes = 0
    case organize = 1
    case settings = 2

    var title: String {
        switch self {
        case .notes: return "Notes"
        case .organize: return "Organize"
        case .settings: return "Settings"
        }
    }

    var icon: String {
        switch self {
        case .notes: return "book.fill"
        case .organize: return "square.grid.2x2.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

enum NotesSegment: String, CaseIterable, Identifiable {
    case notes = "Notes"
    case library = "My Books"
    case reading = "Reading"

    var id: String { rawValue }
}

enum OrganizeSegment: String, CaseIterable, Identifiable {
    case themes = "Themes"
    case insights = "Insights"

    var id: String { rawValue }
}

@MainActor
final class TabRouter: ObservableObject {
    @Published var selectedTab: AppTab = .notes
    @Published var notesSegment: NotesSegment = .notes
    @Published var organizeSegment: OrganizeSegment = .themes
    @Published var shouldOpenAddNote = false
    @Published var pendingBookIdForNote: UUID?
}

struct CustomTabBar: View {
    @Binding var selectedTab: AppTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases, id: \.rawValue) { tab in
                TabBarButton(tab: tab, isSelected: selectedTab == tab) {
                    FeedbackService.lightTap()
                    withAnimation(.easeInOut(duration: 0.3)) {
                        selectedTab = tab
                    }
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
        .depthCard(accent: Color("AppPrimary"), cornerRadius: 20, elevated: true)
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }
}

private struct TabBarButton: View {
    let tab: AppTab
    let isSelected: Bool
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: tab.icon)
                    .font(.system(size: 20, weight: .semibold))
                Text(tab.title)
                    .font(.caption2.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundStyle(isSelected ? Color("AppBackground") : Color("AppTextSecondary"))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(
                Group {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color("AppPrimary"), Color("AppAccent")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(Color("AppTextPrimary").opacity(0.12), lineWidth: 0.5)
                            )
                    } else {
                        Color.clear
                    }
                }
            )
            .scaleEffect(isPressed ? 0.95 : 1)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        isPressed = true
                    }
                }
                .onEnded { _ in
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        isPressed = false
                    }
                }
        )
        .frame(minHeight: 44)
    }
}
