import Foundation

struct ThemeNote: Identifiable, Equatable, Hashable {
    let id: String
    let title: String
    let notes: [Note]
    let lastUpdated: Date

    var noteCount: Int {
        notes.count
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
