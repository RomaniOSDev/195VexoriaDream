import UIKit

enum ExportService {
    static func textForNote(_ note: Note, book: Book?) -> String {
        var lines: [String] = []
        lines.append(note.title)
        lines.append(String(repeating: "─", count: 40))
        if let book {
            lines.append("Book: \(book.title)")
            if !book.author.isEmpty { lines.append("Author: \(book.author)") }
        } else if !note.bookTitle.isEmpty {
            lines.append("Book: \(note.bookTitle)")
        }
        if note.kind == .quote {
            if !note.quote.isEmpty { lines.append("\nQuote:\n\(note.quote)") }
            if !note.chapter.isEmpty { lines.append("Chapter: \(note.chapter)") }
            if !note.pageReference.isEmpty { lines.append("Page: \(note.pageReference)") }
            if !note.content.isEmpty { lines.append("\nComment:\n\(note.content)") }
        } else {
            lines.append("\n\(note.content)")
        }
        if !note.themes.isEmpty {
            lines.append("\nThemes: \(note.themes.joined(separator: ", "))")
        }
        if let template = note.template {
            lines.append("Template: \(template.rawValue)")
        }
        lines.append("\nCreated: \(note.createdAt.formatted())")
        return lines.joined(separator: "\n")
    }

    static func textForBook(_ book: Book, notes: [Note]) -> String {
        var lines: [String] = []
        lines.append(book.title)
        if !book.author.isEmpty { lines.append("by \(book.author)") }
        lines.append("Status: \(book.status.rawValue) · Progress: \(book.progressPercent)%")
        lines.append(String(repeating: "═", count: 40))
        lines.append("")
        for (index, note) in notes.enumerated() {
            if index > 0 { lines.append("\n" + String(repeating: "─", count: 40) + "\n") }
            lines.append(textForNote(note, book: book))
        }
        return lines.joined(separator: "\n")
    }

    static func pdfData(for text: String, title: String) -> Data? {
        let pageRect = CGRect(x: 0, y: 0, width: 612, height: 792)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)
        return renderer.pdfData { context in
            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 12),
                .foregroundColor: UIColor.label
            ]
            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 18),
                .foregroundColor: UIColor.label
            ]

            let margin: CGFloat = 48
            let maxWidth = pageRect.width - margin * 2
            var y: CGFloat = margin

            context.beginPage()
            let titleString = NSAttributedString(string: title + "\n\n", attributes: titleAttributes)
            let titleRect = CGRect(x: margin, y: y, width: maxWidth, height: 40)
            titleString.draw(in: titleRect)
            y += 44

            let body = title + "\n\n" + text
            let bodyString = NSAttributedString(string: body, attributes: attributes)
            let bounding = bodyString.boundingRect(
                with: CGSize(width: maxWidth, height: .greatestFiniteMagnitude),
                options: [.usesLineFragmentOrigin, .usesFontLeading],
                context: nil
            )
            var drawY = y
            var remaining = bodyString
            while drawY < pageRect.height - margin {
                let availableHeight = pageRect.height - margin - drawY
                let drawRect = CGRect(x: margin, y: drawY, width: maxWidth, height: availableHeight)
                remaining.draw(in: drawRect)
                if bounding.height <= availableHeight { break }
                context.beginPage()
                drawY = margin
                break
            }
            _ = remaining
            bodyString.draw(in: CGRect(x: margin, y: y, width: maxWidth, height: pageRect.height - margin * 2))
        }
    }

    static func temporaryFileURL(text: String, filename: String, extension ext: String) -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(filename).\(ext)")
        do {
            try text.write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }
}
