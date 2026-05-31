import Combine
import Foundation
import SwiftUI

@MainActor
final class ThemeOrganizerViewModel: ObservableObject {
    @Published var showingEditor = false
    @Published var editingTheme: Theme?
    @Published var showSuccessCheckmark = false

    func openAddTheme() {
        editingTheme = nil
        showingEditor = true
    }

    func openEditTheme(_ theme: Theme) {
        editingTheme = theme
        showingEditor = true
    }

    func themeSaved(isNew: Bool) {
        if isNew {
            FeedbackService.themeAdded()
        } else {
            FeedbackService.success()
        }
        showSuccessCheckmark = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.showSuccessCheckmark = false
        }
    }
}
