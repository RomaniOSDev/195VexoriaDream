import Foundation

enum BookStatus: String, Codable, CaseIterable, Identifiable {
    case reading = "Reading"
    case finished = "Finished"
    case planned = "Planned"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .reading: return "book.fill"
        case .finished: return "checkmark.circle.fill"
        case .planned: return "bookmark.fill"
        }
    }
}

struct Book: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    var title: String
    var author: String
    var status: BookStatus
    var progressPercent: Int
    var totalReadingMinutes: Int
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        author: String = "",
        status: BookStatus = .planned,
        progressPercent: Int = 0,
        totalReadingMinutes: Int = 0,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.author = author
        self.status = status
        self.progressPercent = min(max(progressPercent, 0), 100)
        self.totalReadingMinutes = totalReadingMinutes
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
