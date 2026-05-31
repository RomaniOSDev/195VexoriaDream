import Combine
import Foundation
import SwiftUI

@MainActor
final class ReadingSessionViewModel: ObservableObject {
    @Published var selectedBookId: UUID?
    @Published var elapsedSeconds: Int = 0

    private var timerCancellable: AnyCancellable?

    func bind(to store: AppDataStore, scenePhase: ScenePhase) {
        timerCancellable?.cancel()

        if let session = store.activeReadingSession {
            selectedBookId = session.bookId
            elapsedSeconds = session.elapsedSeconds
        }

        guard scenePhase == .active, store.activeReadingSession != nil else { return }

        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak store] _ in
                guard let store, let sessionId = store.activeReadingSessionId else { return }
                store.tickReadingSession(sessionId: sessionId)
                if let session = store.activeReadingSession {
                    self.elapsedSeconds = session.elapsedSeconds
                }
            }
    }

    func formattedTime(_ seconds: Int) -> String {
        let h = seconds / 3600
        let m = (seconds % 3600) / 60
        let s = seconds % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%02d:%02d", m, s)
    }
}
