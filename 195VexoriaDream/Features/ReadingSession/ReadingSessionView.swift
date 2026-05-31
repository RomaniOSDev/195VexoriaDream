import SwiftUI

struct ReadingSessionView: View {
    @EnvironmentObject private var store: AppDataStore
    @EnvironmentObject private var tabRouter: TabRouter
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var viewModel = ReadingSessionViewModel()

    private var activeSession: ReadingSession? {
        store.activeReadingSession
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()

                ScrollView {
                    VStack(spacing: 24) {
                    if store.books.isEmpty {
                        AppEmptyState(
                            icon: "book.closed.fill",
                            title: "No books yet",
                            message: "Add a book to your library before starting a reading session."
                        )
                        .padding(.top, 40)
                    } else if let session = activeSession, let book = store.book(for: session.bookId) {
                        activeSessionView(session: session, book: book)
                    } else {
                        startSessionView
                    }

                    if !store.readingSessions.filter({ !$0.isActive }).isEmpty {
                        recentSessionsSection
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 100)
            }
            }
            .navigationTitle("Reading")
            .navigationBarTitleDisplayMode(.large)
            .appNavigationStyle()
            .onAppear {
                viewModel.bind(to: store, scenePhase: scenePhase)
            }
            .onChange(of: scenePhase) { phase in
                viewModel.bind(to: store, scenePhase: phase)
            }
            .onChange(of: store.activeReadingSessionId) { _ in
                viewModel.bind(to: store, scenePhase: scenePhase)
            }
        }
    }

    private var startSessionView: some View {
        VStack(alignment: .leading, spacing: 16) {
            AppSectionHeader(
                title: "Pick a book",
                subtitle: "Start a focused reading session",
                icon: "timer"
            )

            ForEach(store.books) { book in
                Button {
                    FeedbackService.mediumTap()
                    store.startReadingSession(bookId: book.id)
                    viewModel.bind(to: store, scenePhase: scenePhase)
                } label: {
                    BookCellView(
                        book: book,
                        noteCount: store.notes(for: book.id).count,
                        readingMinutes: store.readingMinutes(for: book.id),
                        showChevron: false
                    )
                }
                .buttonStyle(PressableCardStyle())
            }
        }
    }

    private func activeSessionView(session: ReadingSession, book: Book) -> some View {
        VStack(spacing: 20) {
            AppCardContainer(accent: Color("AppPrimary"), elevated: true) {
                VStack(spacing: 16) {
                    AppBadge(text: "Reading Now", style: .primary)

                    Text(book.title)
                        .font(.title2.bold())
                        .foregroundStyle(Color("AppTextPrimary"))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)

                    ZStack {
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color("AppPrimary").opacity(0.22),
                                        Color("AppAccent").opacity(0.08)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 14
                            )
                            .frame(width: 180, height: 180)

                        Circle()
                            .stroke(Color("AppBackground").opacity(0.5), lineWidth: 10)
                            .frame(width: 150, height: 150)

                        Circle()
                            .trim(from: 0, to: min(Double(session.elapsedSeconds) / 3600, 1))
                            .stroke(
                                LinearGradient(colors: [Color("AppPrimary"), Color("AppAccent")], startPoint: .top, endPoint: .bottom),
                                style: StrokeStyle(lineWidth: 10, lineCap: .round)
                            )
                            .frame(width: 150, height: 150)
                            .rotationEffect(.degrees(-90))

                        VStack(spacing: 4) {
                            Text(viewModel.formattedTime(viewModel.elapsedSeconds))
                                .font(.system(size: 32, weight: .light, design: .monospaced))
                                .foregroundStyle(Color("AppPrimary"))
                            Text("elapsed")
                                .font(.caption2)
                                .foregroundStyle(Color("AppTextSecondary"))
                        }
                    }
                    .padding(.vertical, 8)
                }
                .padding(20)
                .frame(maxWidth: .infinity)
            }

            HStack(spacing: 10) {
                AppStatBlock(icon: "note.text", value: "\(session.notesCreatedCount)", label: "Notes")
                AppStatBlock(icon: "clock.fill", value: "\(session.elapsedSeconds / 60)", label: "Minutes")
                AppStatBlock(icon: "book.fill", value: book.status.rawValue, label: "Status")
            }

            AppPrimaryButton(title: "Add Note", icon: "plus") {
                tabRouter.pendingBookIdForNote = book.id
                tabRouter.shouldOpenAddNote = true
                tabRouter.notesSegment = .notes
            }

            AppSecondaryButton(title: "End Session", icon: "stop.fill", tint: .red) {
                FeedbackService.mediumTap()
                store.endReadingSession(sessionId: session.id)
                FeedbackService.success()
                viewModel.bind(to: store, scenePhase: scenePhase)
            }
        }
    }

    private var recentSessionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            AppSectionHeader(title: "Recent Sessions", icon: "clock.arrow.circlepath")

            ForEach(store.readingSessions.filter { !$0.isActive }.prefix(5)) { session in
                if let book = store.book(for: session.bookId) {
                    SessionHistoryCellView(
                        bookTitle: book.title,
                        date: session.startedAt,
                        minutes: max(session.elapsedSeconds / 60, 1),
                        notesCount: session.notesCreatedCount
                    )
                }
            }
        }
    }
}
