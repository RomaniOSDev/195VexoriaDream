import Foundation

enum NoteKind: String, Codable, CaseIterable, Identifiable {
    case standard = "Standard"
    case quote = "Quote"

    var id: String { rawValue }
}

enum NoteTemplate: String, Codable, CaseIterable, Identifiable {
    case keyQuote = "Key Quote"
    case character = "Character"
    case theme = "Theme"
    case question = "Question"
    case summary = "Summary"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .keyQuote: return "quote.opening"
        case .character: return "person.fill"
        case .theme: return "tag.fill"
        case .question: return "questionmark.circle.fill"
        case .summary: return "doc.text.fill"
        }
    }

    var presetTitle: String { rawValue }

    var presetContent: String {
        switch self {
        case .keyQuote: return "Quote:\n\nMy thoughts:"
        case .character: return "Character name:\n\nTraits:\n\nRole in story:"
        case .theme: return "Theme:\n\nEvidence from the text:\n\nPersonal reflection:"
        case .question: return "Question:\n\nWhy it matters:"
        case .summary: return "Chapter/section summary:\n\nKey takeaways:"
        }
    }

    var suggestedKind: NoteKind {
        self == .keyQuote ? .quote : .standard
    }
}
