import Combine
import Foundation
import SwiftUI

@MainActor
final class MyBooksViewModel: ObservableObject {
    @Published var showingEditor = false
    @Published var editingBook: Book?
    @Published var shareItem: ShareableItem?

    func openAddBook() {
        editingBook = nil
        showingEditor = true
    }

    func openEditBook(_ book: Book) {
        editingBook = book
        showingEditor = true
    }

    func exportBook(_ book: Book, notes: [Note]) {
        let text = ExportService.textForBook(book, notes: notes)
        if let url = ExportService.temporaryFileURL(text: text, filename: book.title, extension: "txt") {
            shareItem = ShareableItem(items: [url])
        } else {
            shareItem = ShareableItem(items: [text])
        }
    }
}
