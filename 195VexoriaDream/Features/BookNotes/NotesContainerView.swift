import SwiftUI

struct NotesContainerView: View {
    @EnvironmentObject private var tabRouter: TabRouter

    var body: some View {
        VStack(spacing: 0) {
            CustomSegmentBar(
                items: NotesSegment.allCases,
                selection: $tabRouter.notesSegment,
                icon: { $0.icon }
            )
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 6)

            switch tabRouter.notesSegment {
            case .notes:
                BookNotesView()
            case .library:
                MyBooksView()
            case .reading:
                ReadingSessionView()
            }
        }
    }
}
