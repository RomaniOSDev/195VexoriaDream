import Foundation

enum DateFilterRange: String, CaseIterable, Identifiable {
    case all = "All Time"
    case today = "Today"
    case week = "This Week"
    case month = "This Month"

    var id: String { rawValue }

    func contains(_ date: Date) -> Bool {
        let calendar = Calendar.current
        let now = Date()
        switch self {
        case .all:
            return true
        case .today:
            return calendar.isDate(date, inSameDayAs: now)
        case .week:
            guard let weekAgo = calendar.date(byAdding: .day, value: -7, to: now) else { return true }
            return date >= weekAgo
        case .month:
            guard let monthAgo = calendar.date(byAdding: .month, value: -1, to: now) else { return true }
            return date >= monthAgo
        }
    }
}

struct NoteFilter: Equatable {
    var searchText: String = ""
    var bookId: UUID?
    var theme: String?
    var dateRange: DateFilterRange = .all
    var favoritesOnly: Bool = false

    var isActive: Bool {
        !searchText.isEmpty || bookId != nil || theme != nil || dateRange != .all || favoritesOnly
    }
}

enum InsightSortMode: String, CaseIterable, Identifiable {
    case frequency = "By Frequency"
    case topWeek = "Top This Week"
    case forgotten = "Forgotten Themes"

    var id: String { rawValue }
}
