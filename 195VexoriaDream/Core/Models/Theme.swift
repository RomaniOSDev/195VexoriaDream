import Foundation

struct Theme: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var customOrder: Int

    init(id: UUID = UUID(), name: String, customOrder: Int = 0) {
        self.id = id
        self.name = name
        self.customOrder = customOrder
    }
}

enum ThemeSortOrder: String, Codable, CaseIterable {
    case alphabetical = "Alphabetical"
    case customOrder = "Custom Order"
}
