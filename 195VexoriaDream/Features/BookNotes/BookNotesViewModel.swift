import Combine
import Foundation
import SwiftUI

@MainActor
final class BookNotesViewModel: ObservableObject {
    @Published var showingEditor = false
    @Published var editingNote: Note?
    @Published var showSuccessCheckmark = false
    @Published var filter = NoteFilter()
    @Published var showingFilters = false
    @Published var shareItem: ShareableItem?
    @Published var presetBookId: UUID?

    func openAddNote(bookId: UUID? = nil) {
        editingNote = nil
        presetBookId = bookId
        showingEditor = true
    }

    func openEditNote(_ note: Note) {
        editingNote = note
        presetBookId = note.bookId
        showingEditor = true
    }

    func noteSaved(isNew: Bool) {
        if isNew {
            FeedbackService.noteAdded()
        } else {
            FeedbackService.success()
        }
        showSuccessBriefly()
        presetBookId = nil
    }

    func shareNote(_ note: Note, book: Book?) {
        let text = ExportService.textForNote(note, book: book)
        shareItem = ShareableItem(items: [text])
    }

    private func showSuccessBriefly() {
        showSuccessCheckmark = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.showSuccessCheckmark = false
        }
    }
}
