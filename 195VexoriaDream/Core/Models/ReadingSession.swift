import Foundation

struct ReadingSession: Identifiable, Codable, Equatable {
    let id: UUID
    var bookId: UUID
    var startedAt: Date
    var endedAt: Date?
    var elapsedSeconds: Int
    var notesCreatedCount: Int

    init(
        id: UUID = UUID(),
        bookId: UUID,
        startedAt: Date = Date(),
        endedAt: Date? = nil,
        elapsedSeconds: Int = 0,
        notesCreatedCount: Int = 0
    ) {
        self.id = id
        self.bookId = bookId
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.elapsedSeconds = elapsedSeconds
        self.notesCreatedCount = notesCreatedCount
    }

    var durationMinutes: Int {
        max(elapsedSeconds / 60, endedAt == nil ? 0 : 1)
    }

    var isActive: Bool {
        endedAt == nil
    }
}
