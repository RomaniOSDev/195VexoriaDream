import Foundation

struct Note: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var content: String
    var themes: [String]
    var bookId: UUID?
    var bookTitle: String
    var kind: NoteKind
    var quote: String
    var pageReference: String
    var chapter: String
    var isPinned: Bool
    var isFavorite: Bool
    var linkedNoteIds: [UUID]
    var template: NoteTemplate?
    var createdAt: Date
    var updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id, title, content, themes, bookId, bookTitle, kind
        case quote, pageReference, chapter, isPinned, isFavorite
        case linkedNoteIds, template, createdAt, updatedAt
    }

    init(
        id: UUID = UUID(),
        title: String,
        content: String,
        themes: [String] = [],
        bookId: UUID? = nil,
        bookTitle: String = "General",
        kind: NoteKind = .standard,
        quote: String = "",
        pageReference: String = "",
        chapter: String = "",
        isPinned: Bool = false,
        isFavorite: Bool = false,
        linkedNoteIds: [UUID] = [],
        template: NoteTemplate? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.content = content
        self.themes = themes
        self.bookId = bookId
        self.bookTitle = bookTitle
        self.kind = kind
        self.quote = quote
        self.pageReference = pageReference
        self.chapter = chapter
        self.isPinned = isPinned
        self.isFavorite = isFavorite
        self.linkedNoteIds = linkedNoteIds
        self.template = template
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        content = try container.decode(String.self, forKey: .content)
        themes = try container.decodeIfPresent([String].self, forKey: .themes) ?? []
        bookId = try container.decodeIfPresent(UUID.self, forKey: .bookId)
        bookTitle = try container.decodeIfPresent(String.self, forKey: .bookTitle) ?? "General"
        kind = try container.decodeIfPresent(NoteKind.self, forKey: .kind) ?? .standard
        quote = try container.decodeIfPresent(String.self, forKey: .quote) ?? ""
        pageReference = try container.decodeIfPresent(String.self, forKey: .pageReference) ?? ""
        chapter = try container.decodeIfPresent(String.self, forKey: .chapter) ?? ""
        isPinned = try container.decodeIfPresent(Bool.self, forKey: .isPinned) ?? false
        isFavorite = try container.decodeIfPresent(Bool.self, forKey: .isFavorite) ?? false
        linkedNoteIds = try container.decodeIfPresent([UUID].self, forKey: .linkedNoteIds) ?? []
        template = try container.decodeIfPresent(NoteTemplate.self, forKey: .template)
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
        updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt) ?? Date()
    }

    var excerpt: String {
        if kind == .quote, !quote.isEmpty {
            let trimmed = quote.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.count <= 80 { return trimmed }
            let index = trimmed.index(trimmed.startIndex, offsetBy: 80)
            return String(trimmed[..<index]) + "…"
        }
        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.count <= 80 { return trimmed }
        let index = trimmed.index(trimmed.startIndex, offsetBy: 80)
        return String(trimmed[..<index]) + "…"
    }

    func matchesSearch(_ query: String) -> Bool {
        let q = query.lowercased()
        guard !q.isEmpty else { return true }
        return title.lowercased().contains(q)
            || content.lowercased().contains(q)
            || quote.lowercased().contains(q)
            || pageReference.lowercased().contains(q)
            || chapter.lowercased().contains(q)
            || bookTitle.lowercased().contains(q)
    }
}
