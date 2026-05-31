import Combine
import Foundation
import SwiftUI

@MainActor
final class AppDataStore: ObservableObject {
    static let shared = AppDataStore()

    @Published var hasSeenOnboarding: Bool {
        didSet { defaults.set(hasSeenOnboarding, forKey: Keys.hasSeenOnboarding) }
    }

    @Published var notes: [Note] {
        didSet { saveNotes() }
    }

    @Published var books: [Book] {
        didSet { saveBooks() }
    }

    @Published var themes: [Theme] {
        didSet { saveThemes() }
    }

    @Published var readingSessions: [ReadingSession] {
        didSet { saveReadingSessions() }
    }

    @Published var selectedBookId: String? {
        didSet {
            if let selectedBookId {
                defaults.set(selectedBookId, forKey: Keys.selectedBookId)
            } else {
                defaults.removeObject(forKey: Keys.selectedBookId)
            }
        }
    }

    @Published var sortOrder: ThemeSortOrder {
        didSet { defaults.set(sortOrder.rawValue, forKey: Keys.sortOrder) }
    }

    @Published var currentThemeIndex: Int {
        didSet { defaults.set(currentThemeIndex, forKey: Keys.currentThemeIndex) }
    }

    @Published var totalSessionsCompleted: Int {
        didSet { defaults.set(totalSessionsCompleted, forKey: Keys.totalSessionsCompleted) }
    }

    @Published var totalMinutesUsed: Int {
        didSet { defaults.set(totalMinutesUsed, forKey: Keys.totalMinutesUsed) }
    }

    @Published var streakDays: Int {
        didSet { defaults.set(streakDays, forKey: Keys.streakDays) }
    }

    @Published var lastActivityDate: Date? {
        didSet {
            if let lastActivityDate {
                defaults.set(lastActivityDate, forKey: Keys.lastActivityDate)
            } else {
                defaults.removeObject(forKey: Keys.lastActivityDate)
            }
        }
    }

    @Published var achievementsUnlocked: [String: Date] {
        didSet { saveAchievements() }
    }

    @Published var pendingAchievementBanner: Achievement?
    @Published var activeReadingSessionId: UUID?

    private var achievementQueue: [Achievement] = []
    private let defaults = UserDefaults.standard
    private var cancellables = Set<AnyCancellable>()

    var itemsCreated: Int { notes.count }

    var uniqueBooksCount: Int {
        max(books.count, Set(notes.compactMap(\.bookId)).count)
    }

    var uniqueThemesInNotesCount: Int {
        Set(notes.flatMap(\.themes)).count
    }

    var activeReadingSession: ReadingSession? {
        guard let id = activeReadingSessionId else { return nil }
        return readingSessions.first { $0.id == id && $0.isActive }
    }

    private enum Keys {
        static let hasSeenOnboarding = "hasSeenOnboarding"
        static let notes = "notes"
        static let books = "books"
        static let themes = "themes"
        static let readingSessions = "readingSessions"
        static let activeReadingSessionId = "activeReadingSessionId"
        static let selectedBookId = "selectedBookId"
        static let sortOrder = "sortOrder"
        static let currentThemeIndex = "currentThemeIndex"
        static let totalSessionsCompleted = "totalSessionsCompleted"
        static let totalMinutesUsed = "totalMinutesUsed"
        static let streakDays = "streakDays"
        static let lastActivityDate = "lastActivityDate"
        static let achievementsUnlocked = "achievementsUnlocked"
    }

    private init() {
        hasSeenOnboarding = defaults.bool(forKey: Keys.hasSeenOnboarding)
        notes = Self.loadNotes(from: defaults)
        books = Self.loadBooks(from: defaults)
        themes = Self.loadThemes(from: defaults)
        readingSessions = Self.loadReadingSessions(from: defaults)
        activeReadingSessionId = defaults.string(forKey: Keys.activeReadingSessionId).flatMap(UUID.init)
        selectedBookId = defaults.string(forKey: Keys.selectedBookId)
        sortOrder = ThemeSortOrder(rawValue: defaults.string(forKey: Keys.sortOrder) ?? "") ?? .alphabetical
        currentThemeIndex = defaults.integer(forKey: Keys.currentThemeIndex)
        totalSessionsCompleted = defaults.integer(forKey: Keys.totalSessionsCompleted)
        totalMinutesUsed = defaults.integer(forKey: Keys.totalMinutesUsed)
        streakDays = defaults.integer(forKey: Keys.streakDays)
        lastActivityDate = defaults.object(forKey: Keys.lastActivityDate) as? Date
        achievementsUnlocked = Self.loadAchievements(from: defaults)

        migrateLegacyBookReferences()

        NotificationCenter.default.publisher(for: .dataReset)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.reloadFromDefaults()
            }
            .store(in: &cancellables)
    }

    // MARK: - Books

    func book(for id: UUID?) -> Book? {
        guard let id else { return nil }
        return books.first { $0.id == id }
    }

    func notes(for bookId: UUID) -> [Note] {
        notes.filter { $0.bookId == bookId }
    }

    func sortedNotes(for bookId: UUID? = nil, filter: NoteFilter = NoteFilter()) -> [Note] {
        var result = notes
        if let bookId {
            result = result.filter { $0.bookId == bookId }
        }
        result = applyFilter(result, filter: filter)
        return sortNotes(result)
    }

    func addBook(_ book: Book) {
        books.insert(book, at: 0)
        checkAchievements()
    }

    func updateBook(_ book: Book) {
        guard let index = books.firstIndex(where: { $0.id == book.id }) else { return }
        books[index] = book
        notes = notes.map { note in
            guard note.bookId == book.id else { return note }
            var updated = note
            updated.bookTitle = book.title
            return updated
        }
        checkAchievements()
    }

    func deleteBook(id: UUID) {
        books.removeAll { $0.id == id }
        notes = notes.map { note in
            guard note.bookId == id else { return note }
            var updated = note
            updated.bookId = nil
            return updated
        }
        readingSessions.removeAll { $0.bookId == id }
        if activeReadingSession?.bookId == id {
            activeReadingSessionId = nil
            defaults.removeObject(forKey: Keys.activeReadingSessionId)
        }
        checkAchievements()
    }

    func readingMinutes(for bookId: UUID) -> Int {
        let sessionMinutes = readingSessions
            .filter { $0.bookId == bookId }
            .reduce(0) { $0 + max($1.durationMinutes, $1.elapsedSeconds / 60) }
        let bookMinutes = book(for: bookId)?.totalReadingMinutes ?? 0
        return max(sessionMinutes, bookMinutes)
    }

    func lastActivity(for bookId: UUID) -> Date? {
        let noteDates = notes.filter { $0.bookId == bookId }.map(\.updatedAt)
        let sessionDates = readingSessions.filter { $0.bookId == bookId }.map(\.startedAt)
        return (noteDates + sessionDates).max()
    }

    func themes(for bookId: UUID) -> [String] {
        Array(Set(notes.filter { $0.bookId == bookId }.flatMap(\.themes))).sorted()
    }

    // MARK: - Notes filtering & sorting

    func applyFilter(_ source: [Note], filter: NoteFilter) -> [Note] {
        source.filter { note in
            if filter.favoritesOnly && !note.isFavorite { return false }
            if let bookId = filter.bookId, note.bookId != bookId { return false }
            if let theme = filter.theme, !note.themes.contains(theme) { return false }
            if !filter.dateRange.contains(note.updatedAt) { return false }
            if !note.matchesSearch(filter.searchText) { return false }
            return true
        }
    }

    func sortNotes(_ source: [Note]) -> [Note] {
        source.sorted { lhs, rhs in
            if lhs.isPinned != rhs.isPinned { return lhs.isPinned }
            if lhs.isFavorite != rhs.isFavorite { return lhs.isFavorite }
            return lhs.updatedAt > rhs.updatedAt
        }
    }

    func noteCount(forTheme name: String) -> Int {
        notes.filter { $0.themes.contains(name) }.count
    }

    func sortedThemes() -> [Theme] {
        switch sortOrder {
        case .alphabetical:
            return themes.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        case .customOrder:
            return themes.sorted { $0.customOrder < $1.customOrder }
        }
    }

    func themeNotes(mode: InsightSortMode = .frequency) -> [ThemeNote] {
        let all = buildThemeNotes()
        switch mode {
        case .frequency:
            return all.sorted { $0.noteCount > $1.noteCount }
        case .topWeek:
            let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date.distantPast
            return all
                .map { tn -> ThemeNote in
                    let recent = tn.notes.filter { $0.updatedAt >= weekAgo }
                    return ThemeNote(id: tn.id, title: tn.title, notes: recent, lastUpdated: tn.lastUpdated)
                }
                .filter { $0.noteCount > 0 }
                .sorted { $0.noteCount > $1.noteCount }
        case .forgotten:
            let monthAgo = Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date.distantPast
            return all
                .filter { $0.lastUpdated < monthAgo }
                .sorted { $0.lastUpdated < $1.lastUpdated }
        }
    }

    private func buildThemeNotes() -> [ThemeNote] {
        let themeNames = Set(notes.flatMap(\.themes))
        return themeNames.map { name in
            let related = notes.filter { $0.themes.contains(name) }
            let lastUpdated = related.map(\.updatedAt).max() ?? Date.distantPast
            return ThemeNote(id: name, title: name, notes: related, lastUpdated: lastUpdated)
        }
    }

    func addNote(_ note: Note) {
        notes.insert(note, at: 0)
        if let bookId = note.bookId, let index = books.firstIndex(where: { $0.id == bookId }) {
            books[index].updatedAt = Date()
        }
        if var session = activeReadingSession {
            session.notesCreatedCount += 1
            updateReadingSession(session)
        }
        recordActivity(minutes: 2)
        checkAchievements()
    }

    func updateNote(_ note: Note) {
        guard let index = notes.firstIndex(where: { $0.id == note.id }) else { return }
        notes[index] = note
        recordActivity(minutes: 1)
        checkAchievements()
    }

    func deleteNote(id: UUID) {
        notes.removeAll { $0.id == id }
        notes = notes.map { note in
            var updated = note
            updated.linkedNoteIds.removeAll { $0 == id }
            return updated
        }
        checkAchievements()
    }

    func togglePin(noteId: UUID) {
        guard let index = notes.firstIndex(where: { $0.id == noteId }) else { return }
        notes[index].isPinned.toggle()
        notes[index].updatedAt = Date()
    }

    func toggleFavorite(noteId: UUID) {
        guard let index = notes.firstIndex(where: { $0.id == noteId }) else { return }
        notes[index].isFavorite.toggle()
        notes[index].updatedAt = Date()
    }

    func linkedNotes(for note: Note) -> [Note] {
        note.linkedNoteIds.compactMap { id in notes.first { $0.id == id } }
    }

    // MARK: - Themes

    func addTheme(_ theme: Theme) {
        themes.append(theme)
        checkAchievements()
    }

    func updateTheme(_ theme: Theme) {
        guard let index = themes.firstIndex(where: { $0.id == theme.id }) else { return }
        let oldName = themes[index].name
        themes[index] = theme
        if oldName != theme.name {
            notes = notes.map { note in
                var updated = note
                updated.themes = note.themes.map { $0 == oldName ? theme.name : $0 }
                return updated
            }
        }
        checkAchievements()
    }

    func deleteTheme(id: UUID) {
        guard let theme = themes.first(where: { $0.id == id }) else { return }
        themes.removeAll { $0.id == id }
        notes = notes.map { note in
            var updated = note
            updated.themes.removeAll { $0 == theme.name }
            return updated
        }
        checkAchievements()
    }

    // MARK: - Reading sessions

    func startReadingSession(bookId: UUID) {
        if let existing = activeReadingSession {
            endReadingSession(sessionId: existing.id)
        }
        let session = ReadingSession(bookId: bookId)
        readingSessions.insert(session, at: 0)
        activeReadingSessionId = session.id
        defaults.set(session.id.uuidString, forKey: Keys.activeReadingSessionId)
        selectedBookId = bookId.uuidString
    }

    func updateReadingSession(_ session: ReadingSession) {
        guard let index = readingSessions.firstIndex(where: { $0.id == session.id }) else { return }
        readingSessions[index] = session
    }

    func tickReadingSession(sessionId: UUID) {
        guard var session = readingSessions.first(where: { $0.id == sessionId && $0.isActive }) else { return }
        session.elapsedSeconds += 1
        updateReadingSession(session)
    }

    func endReadingSession(sessionId: UUID) {
        guard var session = readingSessions.first(where: { $0.id == sessionId }) else { return }
        session.endedAt = Date()
        let minutes = max(session.elapsedSeconds / 60, 1)
        updateReadingSession(session)

        if let index = books.firstIndex(where: { $0.id == session.bookId }) {
            books[index].totalReadingMinutes += minutes
            books[index].updatedAt = Date()
            if books[index].status == .planned {
                books[index].status = .reading
            }
        }

        totalMinutesUsed += minutes
        totalSessionsCompleted += 1
        activeReadingSessionId = nil
        defaults.removeObject(forKey: Keys.activeReadingSessionId)
        updateStreak()
        checkAchievements()
    }

    func sessions(for bookId: UUID) -> [ReadingSession] {
        readingSessions.filter { $0.bookId == bookId && !$0.isActive }
    }

    // MARK: - General

    func completeSession(minutes: Int = 1) {
        totalSessionsCompleted += 1
        recordActivity(minutes: minutes)
        checkAchievements()
    }

    func completeOnboarding() {
        hasSeenOnboarding = true
    }

    func resetAllData() {
        let domain = Bundle.main.bundleIdentifier ?? ""
        defaults.removePersistentDomain(forName: domain)
        defaults.synchronize()
        NotificationCenter.default.post(name: .dataReset, object: nil)
    }

    func ensureBook(for title: String) -> Book {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let name = trimmed.isEmpty ? "General" : trimmed
        if let existing = books.first(where: { $0.title.caseInsensitiveCompare(name) == .orderedSame }) {
            return existing
        }
        let book = Book(title: name, status: .reading)
        addBook(book)
        return book
    }

    // MARK: - Private

    private func migrateLegacyBookReferences() {
        var changed = false
        for index in notes.indices {
            if notes[index].bookId == nil {
                let title = notes[index].bookTitle
                let book = ensureBook(for: title)
                notes[index].bookId = book.id
                notes[index].bookTitle = book.title
                changed = true
            }
        }
        if changed {
            saveNotes()
        }
    }

    private func reloadFromDefaults() {
        hasSeenOnboarding = defaults.bool(forKey: Keys.hasSeenOnboarding)
        notes = Self.loadNotes(from: defaults)
        books = Self.loadBooks(from: defaults)
        themes = Self.loadThemes(from: defaults)
        readingSessions = Self.loadReadingSessions(from: defaults)
        activeReadingSessionId = defaults.string(forKey: Keys.activeReadingSessionId).flatMap(UUID.init)
        selectedBookId = defaults.string(forKey: Keys.selectedBookId)
        sortOrder = ThemeSortOrder(rawValue: defaults.string(forKey: Keys.sortOrder) ?? "") ?? .alphabetical
        currentThemeIndex = defaults.integer(forKey: Keys.currentThemeIndex)
        totalSessionsCompleted = defaults.integer(forKey: Keys.totalSessionsCompleted)
        totalMinutesUsed = defaults.integer(forKey: Keys.totalMinutesUsed)
        streakDays = defaults.integer(forKey: Keys.streakDays)
        lastActivityDate = defaults.object(forKey: Keys.lastActivityDate) as? Date
        achievementsUnlocked = Self.loadAchievements(from: defaults)
        pendingAchievementBanner = nil
        achievementQueue.removeAll()
        migrateLegacyBookReferences()
    }

    private func recordActivity(minutes: Int) {
        totalMinutesUsed += minutes
        updateStreak()
    }

    private func updateStreak() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        if let last = lastActivityDate {
            let lastDay = calendar.startOfDay(for: last)
            let dayDiff = calendar.dateComponents([.day], from: lastDay, to: today).day ?? 0
            if dayDiff == 0 {
                return
            } else if dayDiff == 1 {
                streakDays += 1
            } else {
                streakDays = 1
            }
        } else {
            streakDays = 1
        }

        lastActivityDate = Date()
        checkAchievements()
    }

    private func checkAchievements() {
        for achievement in Achievement.all {
            guard achievementsUnlocked[achievement.id] == nil else { continue }
            guard achievement.condition(self) else { continue }
            achievementsUnlocked[achievement.id] = Date()
            enqueueAchievement(achievement)
        }
    }

    private func enqueueAchievement(_ achievement: Achievement) {
        FeedbackService.achievementUnlocked()
        if pendingAchievementBanner == nil {
            pendingAchievementBanner = achievement
        } else {
            achievementQueue.append(achievement)
        }
    }

    func dismissAchievementBanner() {
        if achievementQueue.isEmpty {
            pendingAchievementBanner = nil
        } else {
            pendingAchievementBanner = achievementQueue.removeFirst()
        }
    }

    private func saveNotes() {
        if let data = try? JSONEncoder().encode(notes) {
            defaults.set(data, forKey: Keys.notes)
        }
    }

    private func saveBooks() {
        if let data = try? JSONEncoder().encode(books) {
            defaults.set(data, forKey: Keys.books)
        }
    }

    private func saveThemes() {
        if let data = try? JSONEncoder().encode(themes) {
            defaults.set(data, forKey: Keys.themes)
        }
    }

    private func saveReadingSessions() {
        if let data = try? JSONEncoder().encode(readingSessions) {
            defaults.set(data, forKey: Keys.readingSessions)
        }
    }

    private func saveAchievements() {
        if let data = try? JSONEncoder().encode(achievementsUnlocked) {
            defaults.set(data, forKey: Keys.achievementsUnlocked)
        }
    }

    private static func loadNotes(from defaults: UserDefaults) -> [Note] {
        guard let data = defaults.data(forKey: Keys.notes),
              let decoded = try? JSONDecoder().decode([Note].self, from: data) else {
            return []
        }
        return decoded
    }

    private static func loadBooks(from defaults: UserDefaults) -> [Book] {
        guard let data = defaults.data(forKey: Keys.books),
              let decoded = try? JSONDecoder().decode([Book].self, from: data) else {
            return []
        }
        return decoded
    }

    private static func loadThemes(from defaults: UserDefaults) -> [Theme] {
        guard let data = defaults.data(forKey: Keys.themes),
              let decoded = try? JSONDecoder().decode([Theme].self, from: data) else {
            return []
        }
        return decoded
    }

    private static func loadReadingSessions(from defaults: UserDefaults) -> [ReadingSession] {
        guard let data = defaults.data(forKey: Keys.readingSessions),
              let decoded = try? JSONDecoder().decode([ReadingSession].self, from: data) else {
            return []
        }
        return decoded
    }

    private static func loadAchievements(from defaults: UserDefaults) -> [String: Date] {
        guard let data = defaults.data(forKey: Keys.achievementsUnlocked),
              let decoded = try? JSONDecoder().decode([String: Date].self, from: data) else {
            return [:]
        }
        return decoded
    }
}
