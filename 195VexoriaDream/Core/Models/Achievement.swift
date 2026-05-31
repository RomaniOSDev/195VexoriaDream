import Foundation

struct Achievement: Identifiable {
    let id: String
    let title: String
    let description: String
    let systemImage: String
    let condition: (AppDataStore) -> Bool

    static let all: [Achievement] = [
        Achievement(
            id: "first_note",
            title: "First Note",
            description: "You recorded your first note.",
            systemImage: "note.text",
            condition: { $0.itemsCreated >= 1 }
        ),
        Achievement(
            id: "daily_reader",
            title: "Daily Reader",
            description: "You took notes three days in a row.",
            systemImage: "calendar",
            condition: { $0.streakDays >= 3 }
        ),
        Achievement(
            id: "avid_recorder",
            title: "Avid Recorder",
            description: "You created notes for five different books.",
            systemImage: "books.vertical",
            condition: { $0.itemsCreated >= 5 }
        ),
        Achievement(
            id: "twenty_notes",
            title: "'20s Notes Master",
            description: "You have written twenty separate notes.",
            systemImage: "pencil.and.list.clipboard",
            condition: { $0.itemsCreated >= 20 }
        ),
        Achievement(
            id: "explorers_habit",
            title: "Explorer's Habit",
            description: "Note-taking sessions completed ten times.",
            systemImage: "figure.walk",
            condition: { $0.totalSessionsCompleted >= 10 }
        ),
        Achievement(
            id: "consistency_keeper",
            title: "Consistency Keeper",
            description: "Five-day streak of daily note-taking achieved.",
            systemImage: "flame.fill",
            condition: { $0.streakDays >= 5 }
        ),
        Achievement(
            id: "organizer",
            title: "Organizer",
            description: "Ten themed categories established in notes.",
            systemImage: "tag.fill",
            condition: { $0.itemsCreated >= 10 }
        ),
        Achievement(
            id: "insightful_scholar",
            title: "Insightful Scholar",
            description: "Reviewed insights derived from all noted themes.",
            systemImage: "lightbulb.fill",
            condition: { $0.totalSessionsCompleted >= 30 }
        )
    ]
}
