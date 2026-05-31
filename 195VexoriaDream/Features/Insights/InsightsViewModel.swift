import Combine
import Foundation
import SwiftUI

@MainActor
final class InsightsViewModel: ObservableObject {
    @Published var showScaleEffect = false

    func triggerAddNoteAnimation() {
        FeedbackService.insightAdded()
        showScaleEffect = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.showScaleEffect = false
        }
    }
}
