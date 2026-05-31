import SwiftUI

struct NoteCellView: View {
    let note: Note
    var book: Book?
    var compact: Bool = false

    private var accentColor: Color {
        if note.isPinned { return Color("AppPrimary") }
        if note.isFavorite { return Color("AppAccent") }
        if note.kind == .quote { return Color("AppAccent") }
        return Color("AppPrimary")
    }

    private var typeIcon: String {
        if note.kind == .quote { return "quote.opening" }
        if let template = note.template { return template.systemImage }
        return "note.text"
    }

    var body: some View {
        AppCardContainer(accent: accentColor) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 12) {
                    AppIconBadge(systemImage: typeIcon, size: compact ? 38 : 44, tint: accentColor)

                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Text(note.title)
                                .font(compact ? .subheadline.weight(.bold) : .headline)
                                .foregroundStyle(Color("AppTextPrimary"))
                                .lineLimit(2)
                                .minimumScaleFactor(0.7)

                            Spacer(minLength: 0)

                            HStack(spacing: 4) {
                                if note.isPinned {
                                    Image(systemName: "pin.fill")
                                        .font(.caption2)
                                        .foregroundStyle(Color("AppPrimary"))
                                }
                                if note.isFavorite {
                                    Image(systemName: "star.fill")
                                        .font(.caption2)
                                        .foregroundStyle(Color("AppAccent"))
                                }
                            }
                        }

                        if let bookTitle = book?.title ?? (note.bookTitle.isEmpty ? nil : note.bookTitle) {
                            HStack(spacing: 4) {
                                Image(systemName: "book.closed.fill")
                                    .font(.caption2)
                                Text(bookTitle)
                                    .font(.caption)
                                    .lineLimit(1)
                            }
                            .foregroundStyle(Color("AppTextSecondary"))
                        }
                    }
                }

                if !note.excerpt.isEmpty {
                    Text(note.excerpt)
                        .font(.subheadline)
                        .foregroundStyle(Color("AppTextSecondary"))
                        .lineLimit(compact ? 2 : 3)
                        .lineSpacing(2)
                }

                if note.kind == .quote && (!note.chapter.isEmpty || !note.pageReference.isEmpty) {
                    HStack(spacing: 8) {
                        if !note.chapter.isEmpty {
                            metaLabel(icon: "text.book.closed", text: "Ch. \(note.chapter)")
                        }
                        if !note.pageReference.isEmpty {
                            metaLabel(icon: "doc.text", text: "p. \(note.pageReference)")
                        }
                    }
                }

                HStack {
                    if !note.themes.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(note.themes.prefix(3), id: \.self) { theme in
                                    AppBadge(text: theme, style: .accent)
                                }
                                if note.themes.count > 3 {
                                    AppBadge(text: "+\(note.themes.count - 3)", style: .muted)
                                }
                            }
                        }
                    }

                    Spacer(minLength: 0)

                    HStack(spacing: 8) {
                        if !note.linkedNoteIds.isEmpty {
                            Image(systemName: "link")
                                .font(.caption2)
                                .foregroundStyle(Color("AppPrimary"))
                        }
                        Text(note.updatedAt.formatted(date: .abbreviated, time: .omitted))
                            .font(.caption2)
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                }
            }
            .padding(14)
        }
    }

    private func metaLabel(icon: String, text: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
            Text(text)
        }
        .font(.caption2.weight(.medium))
        .foregroundStyle(Color("AppTextSecondary"))
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            Capsule(style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color("AppBackground").opacity(0.5), Color("AppBackground").opacity(0.25)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
    }
}

struct BookCellView: View {
    let book: Book
    let noteCount: Int
    var readingMinutes: Int = 0
    var showChevron: Bool = true

    var body: some View {
        AppCardContainer(accent: statusColor) {
            HStack(spacing: 14) {
                bookSpine

                VStack(alignment: .leading, spacing: 8) {
                    Text(book.title)
                        .font(.headline)
                        .foregroundStyle(Color("AppTextPrimary"))
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)

                    if !book.author.isEmpty {
                        Text(book.author)
                            .font(.subheadline)
                            .foregroundStyle(Color("AppTextSecondary"))
                            .lineLimit(1)
                    }

                    HStack(spacing: 8) {
                        AppBadge(text: book.status.rawValue, style: .primary)
                        AppBadge(text: "\(noteCount) notes", style: .muted)
                    }

                    AppProgressBar(progress: Double(book.progressPercent) / 100)

                    HStack {
                        Text("\(book.progressPercent)% complete")
                            .font(.caption2)
                            .foregroundStyle(Color("AppTextSecondary"))
                        Spacer()
                        if readingMinutes > 0 {
                            Text("\(readingMinutes) min read")
                                .font(.caption2)
                                .foregroundStyle(Color("AppTextSecondary"))
                        }
                    }
                }

                if showChevron {
                    VStack {
                        CircularProgressRing(
                            progress: Double(book.progressPercent) / 100,
                            lineWidth: 4,
                            size: 52
                        )
                        Image(systemName: "chevron.right")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                }
            }
            .padding(14)
        }
    }

    private var statusColor: Color {
        switch book.status {
        case .reading: return Color("AppPrimary")
        case .finished: return Color("AppAccent")
        case .planned: return Color("AppTextSecondary")
        }
    }

    private var bookSpine: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 6)
                .fill(
                    LinearGradient(
                        colors: [statusColor.opacity(0.5), statusColor.opacity(0.15)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: 52, height: 72)

            RoundedRectangle(cornerRadius: 2)
                .fill(statusColor.opacity(0.6))
                .frame(width: 4, height: 72)
                .offset(x: 8)

            VStack(spacing: 4) {
                Image(systemName: book.status.systemImage)
                    .font(.title3)
                    .foregroundStyle(statusColor)
            }
            .frame(width: 52, height: 72)
        }
    }
}

struct ThemeCellView: View {
    let theme: Theme
    let noteCount: Int
    var rank: Int?

    var body: some View {
        AppCardContainer(accent: Color("AppAccent")) {
            HStack(spacing: 14) {
                if let rank {
                    Text("\(rank)")
                        .font(.caption.bold())
                        .foregroundStyle(Color("AppBackground"))
                        .frame(width: 24, height: 24)
                        .background(
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color("AppPrimary"), Color("AppAccent")],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        )
                }

                AppIconBadge(systemImage: "tag.fill", size: 44, tint: Color("AppAccent"))

                VStack(alignment: .leading, spacing: 4) {
                    Text(theme.name)
                        .font(.headline)
                        .foregroundStyle(Color("AppTextPrimary"))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)

                    Text("\(noteCount) note\(noteCount == 1 ? "" : "s") linked")
                        .font(.subheadline)
                        .foregroundStyle(Color("AppTextSecondary"))
                }

                Spacer(minLength: 0)

                VStack(spacing: 4) {
                    Text("\(noteCount)")
                        .font(.title3.bold())
                        .foregroundStyle(Color("AppPrimary"))
                    Image(systemName: "chevron.right")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(Color("AppTextSecondary"))
                }
            }
            .padding(14)
        }
    }
}

struct InsightThemeCellView: View {
    let themeNote: ThemeNote
    let sortMode: InsightSortMode
    var rank: Int?

    private var formattedDate: String {
        themeNote.lastUpdated.formatted(date: .abbreviated, time: .omitted)
    }

    private var subtitle: String {
        switch sortMode {
        case .frequency:
            return "\(themeNote.noteCount) note\(themeNote.noteCount == 1 ? "" : "s")"
        case .topWeek:
            return "\(themeNote.noteCount) this week"
        case .forgotten:
            let days = Calendar.current.dateComponents([.day], from: themeNote.lastUpdated, to: Date()).day ?? 0
            return "Inactive \(days)d"
        }
    }

    private var accent: Color {
        sortMode == .forgotten ? Color("AppAccent") : Color("AppPrimary")
    }

    var body: some View {
        AppCardContainer(accent: accent) {
            HStack(spacing: 12) {
                if let rank {
                    Text("#\(rank)")
                        .font(.caption.bold())
                        .foregroundStyle(Color("AppBackground"))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(accent)
                        .clipShape(Capsule())
                }

                AppIconBadge(systemImage: sortMode.icon, size: 40, tint: accent)

                VStack(alignment: .leading, spacing: 4) {
                    Text(themeNote.title)
                        .font(.headline)
                        .foregroundStyle(Color("AppTextPrimary"))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)

                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(sortMode == .forgotten ? Color("AppAccent") : Color("AppTextSecondary"))

                    Text("Updated \(formattedDate)")
                        .font(.caption2)
                        .foregroundStyle(Color("AppTextSecondary"))
                }

                Spacer(minLength: 0)

                barIndicator
            }
            .padding(14)
        }
    }

    private var barIndicator: some View {
        VStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 3)
                .fill(accent)
                .frame(width: 8, height: CGFloat(min(themeNote.noteCount * 8, 48)))
            Image(systemName: "chevron.right")
                .font(.caption2)
                .foregroundStyle(Color("AppTextSecondary"))
        }
    }
}

struct SessionHistoryCellView: View {
    let bookTitle: String
    let date: Date
    let minutes: Int
    let notesCount: Int

    var body: some View {
        AppCardContainer(accent: Color("AppPrimary"), showAccentBar: false) {
            HStack(spacing: 12) {
                AppIconBadge(systemImage: "clock.fill", size: 40, tint: Color("AppPrimary"))

                VStack(alignment: .leading, spacing: 4) {
                    Text(bookTitle)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color("AppTextPrimary"))
                        .lineLimit(1)
                    Text(date.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption)
                        .foregroundStyle(Color("AppTextSecondary"))
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    AppBadge(text: "\(minutes) min", style: .status)
                    Text("\(notesCount) notes")
                        .font(.caption2)
                        .foregroundStyle(Color("AppTextSecondary"))
                }
            }
            .padding(14)
        }
    }
}

struct SettingsRowCell: View {
    let title: String
    let icon: String
    var tint: Color = Color("AppPrimary")
    var isDestructive: Bool = false

    var body: some View {
        HStack(spacing: 14) {
            AppIconBadge(
                systemImage: icon,
                size: 40,
                tint: isDestructive ? .red : tint
            )

            Text(title)
                .font(.body.weight(.medium))
                .foregroundStyle(isDestructive ? .red : Color("AppTextPrimary"))
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color("AppTextSecondary"))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(minHeight: 44)
    }
}

struct AchievementCellView: View {
    let achievement: Achievement
    let isUnlocked: Bool

    var body: some View {
        AppCardContainer(
            accent: isUnlocked ? Color("AppPrimary") : Color("AppTextSecondary"),
            showAccentBar: false,
            elevated: true
        ) {
            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(
                            isUnlocked
                                ? LinearGradient(colors: [Color("AppPrimary"), Color("AppAccent")], startPoint: .topLeading, endPoint: .bottomTrailing)
                                : LinearGradient(colors: [Color("AppSurface"), Color("AppBackground")], startPoint: .top, endPoint: .bottom)
                        )
                        .frame(width: 52, height: 52)

                    Image(systemName: achievement.systemImage)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(isUnlocked ? Color("AppBackground") : Color("AppTextSecondary").opacity(0.5))
                }

                Text(achievement.title)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(isUnlocked ? Color("AppTextPrimary") : Color("AppTextSecondary"))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)

                Text(achievement.description)
                    .font(.caption2)
                    .foregroundStyle(Color("AppTextSecondary"))
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.7)

                if isUnlocked {
                    AppBadge(text: "Unlocked", style: .primary)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 150)
        }
        .opacity(isUnlocked ? 1 : 0.7)
    }
}

struct ThemeNoteDetailCellView: View {
    let note: Note
    var book: Book?
    var linkedNotes: [Note] = []
    var onShare: () -> Void

    var body: some View {
        AppCardContainer(accent: note.kind == .quote ? Color("AppAccent") : Color("AppPrimary")) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    AppIconBadge(
                        systemImage: note.kind == .quote ? "quote.opening" : "note.text",
                        size: 36,
                        tint: Color("AppPrimary")
                    )

                    VStack(alignment: .leading, spacing: 2) {
                        Text(note.title)
                            .font(.headline)
                            .foregroundStyle(Color("AppTextPrimary"))
                            .lineLimit(2)
                        if let book {
                            Text(book.title)
                                .font(.caption)
                                .foregroundStyle(Color("AppTextSecondary"))
                        }
                    }

                    Spacer()

                    Button(action: {
                        FeedbackService.lightTap()
                        onShare()
                    }) {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundStyle(Color("AppPrimary"))
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                }

                if note.kind == .quote, !note.quote.isEmpty {
                    Text("\"\(note.quote)\"")
                        .font(.body.italic())
                        .foregroundStyle(Color("AppTextPrimary"))
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color("AppBackground").opacity(0.35))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                if !note.content.isEmpty {
                    Text(note.content)
                        .font(.body)
                        .foregroundStyle(Color("AppTextSecondary"))
                        .lineSpacing(3)
                }

                if !linkedNotes.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Linked")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color("AppTextSecondary"))
                        ForEach(linkedNotes) { linked in
                            HStack(spacing: 6) {
                                Image(systemName: "link")
                                    .font(.caption2)
                                Text(linked.title)
                                    .font(.caption)
                                    .lineLimit(1)
                            }
                            .foregroundStyle(Color("AppPrimary"))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color("AppPrimary").opacity(0.12))
                            .clipShape(Capsule())
                        }
                    }
                }

                Text(note.updatedAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption2)
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            .padding(14)
        }
    }
}

struct TemplateChipView: View {
    let template: NoteTemplate
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                AppIconBadge(
                    systemImage: template.systemImage,
                    size: 48,
                    iconSize: .title3,
                    tint: isSelected ? Color("AppBackground") : Color("AppPrimary")
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 13)
                        .stroke(isSelected ? Color("AppPrimary") : Color.clear, lineWidth: 2)
                )

                Text(template.rawValue)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(isSelected ? Color("AppPrimary") : Color("AppTextSecondary"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .padding(8)
            .background(isSelected ? Color("AppPrimary").opacity(0.15) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(PressableCardStyle())
    }
}
