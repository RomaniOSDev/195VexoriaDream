import SwiftUI

// MARK: - Depth tokens (static, no per-frame cost)

enum AppDepth {
    static let cardRadius: CGFloat = 16
    static let cardShadowRadius: CGFloat = 5
    static let cardShadowY: CGFloat = 3

    static var surfaceGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color("AppSurface"),
                Color("AppSurface").opacity(0.88),
                Color("AppBackground").opacity(0.55)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static func cardFill(accent: Color) -> LinearGradient {
        LinearGradient(
            colors: [
                Color("AppSurface"),
                Color("AppSurface").opacity(0.9),
                accent.opacity(0.07)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static func topHighlight(accent: Color) -> LinearGradient {
        LinearGradient(
            colors: [
                accent.opacity(0.22),
                Color("AppTextPrimary").opacity(0.06),
                Color.clear
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static func borderGradient(accent: Color) -> LinearGradient {
        LinearGradient(
            colors: [
                accent.opacity(0.45),
                Color("AppTextSecondary").opacity(0.1),
                accent.opacity(0.08)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Reusable depth modifier

struct DepthCardModifier: ViewModifier {
    var accent: Color
    var cornerRadius: CGFloat
    var elevated: Bool

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(AppDepth.cardFill(accent: accent))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(AppDepth.topHighlight(accent: accent))
                    .allowsHitTesting(false)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(AppDepth.borderGradient(accent: accent), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .modifier(ConditionalShadow(elevated: elevated, accent: accent, cornerRadius: cornerRadius))
    }
}

private struct ConditionalShadow: ViewModifier {
    let elevated: Bool
    let accent: Color
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        if elevated {
            content
                .compositingGroup()
                .shadow(color: accent.opacity(0.18), radius: AppDepth.cardShadowRadius, y: AppDepth.cardShadowY)
                .shadow(color: .black.opacity(0.14), radius: 2, y: 1)
        } else {
            content
        }
    }
}

extension View {
    func depthCard(accent: Color = Color("AppPrimary"), cornerRadius: CGFloat = AppDepth.cardRadius, elevated: Bool = false) -> some View {
        modifier(DepthCardModifier(accent: accent, cornerRadius: cornerRadius, elevated: elevated))
    }
}

// MARK: - Components

struct AppCardContainer<Content: View>: View {
    var accent: Color = Color("AppPrimary")
    var showAccentBar: Bool = true
    /// `false` in scroll lists — depth via gradients only (no shadow GPU cost)
    var elevated: Bool = false
    @ViewBuilder let content: () -> Content

    var body: some View {
        HStack(spacing: 0) {
            if showAccentBar {
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [accent, accent.opacity(0.45)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 4)
                    .padding(.vertical, 10)
            }

            content()
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .depthCard(accent: accent, elevated: elevated)
    }
}

struct PressableCardStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.978 : 1)
            .brightness(configuration.isPressed ? -0.03 : 0)
            .animation(.spring(response: 0.28, dampingFraction: 0.78), value: configuration.isPressed)
    }
}

struct AppIconBadge: View {
    let systemImage: String
    var size: CGFloat = 44
    var iconSize: Font = .body
    var tint: Color = Color("AppPrimary")

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [tint.opacity(0.32), tint.opacity(0.1), Color("AppBackground").opacity(0.3)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
                .overlay(
                    RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                        .stroke(tint.opacity(0.35), lineWidth: 1)
                )

            Image(systemName: systemImage)
                .font(iconSize.weight(.semibold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [tint, tint.opacity(0.75)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
        }
    }
}

struct AppBadge: View {
    let text: String
    var style: BadgeStyle = .accent

    enum BadgeStyle {
        case accent, primary, muted, status
    }

    var body: some View {
        Text(text)
            .font(.caption2.weight(.bold))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .foregroundStyle(foreground)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(
                Capsule(style: .continuous)
                    .fill(backgroundGradient)
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(foreground.opacity(style == .muted ? 0 : 0.25), lineWidth: 0.5)
            )
    }

    private var foreground: Color {
        switch style {
        case .accent, .primary: return Color("AppBackground")
        case .muted: return Color("AppTextSecondary")
        case .status: return Color("AppPrimary")
        }
    }

    private var backgroundGradient: LinearGradient {
        switch style {
        case .accent:
            return LinearGradient(colors: [Color("AppAccent"), Color("AppPrimary").opacity(0.85)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .primary:
            return LinearGradient(colors: [Color("AppPrimary"), Color("AppAccent")], startPoint: .leading, endPoint: .trailing)
        case .muted:
            return LinearGradient(colors: [Color("AppBackground").opacity(0.45), Color("AppBackground").opacity(0.25)], startPoint: .top, endPoint: .bottom)
        case .status:
            return LinearGradient(colors: [Color("AppPrimary").opacity(0.22), Color("AppPrimary").opacity(0.08)], startPoint: .top, endPoint: .bottom)
        }
    }
}

struct AppSectionHeader: View {
    let title: String
    var subtitle: String?
    var icon: String?

    var body: some View {
        HStack(spacing: 10) {
            if let icon {
                AppIconBadge(systemImage: icon, size: 36, iconSize: .caption)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(Color("AppTextPrimary"))
                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(Color("AppTextSecondary"))
                }
            }
            Spacer()
        }
    }
}

struct AppStatBlock: View {
    let icon: String
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(Color("AppPrimary"))
            Text(value)
                .font(.title3.bold())
                .foregroundStyle(Color("AppTextPrimary"))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(.caption2)
                .foregroundStyle(Color("AppTextSecondary"))
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .depthCard(accent: Color("AppPrimary"), cornerRadius: 12, elevated: false)
    }
}

struct AppEmptyState: View {
    let icon: String
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color("AppPrimary").opacity(0.25), Color.clear],
                            center: .center,
                            startRadius: 8,
                            endRadius: 56
                        )
                    )
                    .frame(width: 112, height: 112)

                AppIconBadge(systemImage: icon, size: 68, iconSize: .largeTitle)
            }

            VStack(spacing: 8) {
                Text(title)
                    .font(.title3.bold())
                    .foregroundStyle(Color("AppTextPrimary"))
                    .multilineTextAlignment(.center)

                Text(message)
                    .font(.body)
                    .foregroundStyle(Color("AppTextSecondary"))
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 24)

            if let actionTitle, let action {
                Button(action: {
                    FeedbackService.lightTap()
                    action()
                }) {
                    Text(actionTitle)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color("AppBackground"))
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(
                            Capsule(style: .continuous)
                                .fill(LinearGradient(colors: [Color("AppPrimary"), Color("AppAccent")], startPoint: .leading, endPoint: .trailing))
                        )
                }
                .buttonStyle(PressableCardStyle())
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
    }
}

struct AppPrimaryButton: View {
    let title: String
    var icon: String?
    let action: () -> Void

    var body: some View {
        Button {
            FeedbackService.lightTap()
            action()
        } label: {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon)
                }
                Text(title)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .font(.headline)
            .foregroundStyle(Color("AppBackground"))
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color("AppPrimary"), Color("AppAccent"), Color("AppPrimary").opacity(0.9)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color("AppTextPrimary").opacity(0.15), lineWidth: 1)
            )
            .compositingGroup()
            .shadow(color: Color("AppPrimary").opacity(0.35), radius: 6, y: 3)
        }
        .buttonStyle(PressableCardStyle())
        .frame(minHeight: 44)
    }
}

struct AppSecondaryButton: View {
    let title: String
    var icon: String?
    var tint: Color = Color("AppPrimary")
    let action: () -> Void

    var body: some View {
        Button {
            FeedbackService.lightTap()
            action()
        } label: {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon)
                }
                Text(title)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .font(.headline)
            .foregroundStyle(tint)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .depthCard(accent: tint, cornerRadius: 14, elevated: false)
        }
        .buttonStyle(PressableCardStyle())
        .frame(minHeight: 44)
    }
}

struct CustomSegmentBar<Item: Hashable & Identifiable>: View where Item: RawRepresentable, Item.RawValue == String {
    let items: [Item]
    @Binding var selection: Item
    var icon: (Item) -> String

    var body: some View {
        HStack(spacing: 6) {
            ForEach(items) { item in
                Button {
                    FeedbackService.tick()
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                        selection = item
                    }
                } label: {
                    segmentLabel(for: item)
                }
                .buttonStyle(PressableCardStyle())
            }
        }
        .padding(4)
        .depthCard(accent: Color("AppPrimary"), cornerRadius: 14, elevated: true)
    }

    @ViewBuilder
    private func segmentLabel(for item: Item) -> some View {
        let isSelected = selection == item
        HStack(spacing: 6) {
            Image(systemName: icon(item))
                .font(.caption.weight(.semibold))
            Text(item.rawValue)
                .font(.caption.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .foregroundStyle(isSelected ? Color("AppBackground") : Color("AppTextSecondary"))
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity)
        .background(
            Group {
                if isSelected {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color("AppPrimary"), Color("AppAccent")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(Color("AppTextPrimary").opacity(0.12), lineWidth: 0.5)
                        )
                } else {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color("AppBackground").opacity(0.25))
                }
            }
        )
    }
}

extension NotesSegment {
    var icon: String {
        switch self {
        case .notes: return "note.text"
        case .library: return "books.vertical.fill"
        case .reading: return "timer"
        }
    }
}

extension OrganizeSegment {
    var icon: String {
        switch self {
        case .themes: return "tag.fill"
        case .insights: return "chart.bar.fill"
        }
    }
}

extension InsightSortMode {
    var icon: String {
        switch self {
        case .frequency: return "chart.bar.fill"
        case .topWeek: return "flame.fill"
        case .forgotten: return "clock.badge.exclamationmark"
        }
    }
}

struct FilterChipBar: View {
    let filter: NoteFilter
    var onClear: () -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                if filter.favoritesOnly {
                    AppBadge(text: "Favorites", style: .primary)
                }
                if filter.dateRange != .all {
                    AppBadge(text: filter.dateRange.rawValue, style: .accent)
                }
                if filter.bookId != nil {
                    AppBadge(text: "Book", style: .muted)
                }
                if filter.theme != nil {
                    AppBadge(text: filter.theme ?? "", style: .muted)
                }

                Button(action: onClear) {
                    HStack(spacing: 4) {
                        Image(systemName: "xmark.circle.fill")
                        Text("Clear")
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color("AppPrimary"))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
        }
    }
}

struct QuickStatsStrip: View {
    let notes: Int
    let books: Int
    let pinned: Int

    var body: some View {
        HStack(spacing: 10) {
            miniStat(icon: "note.text", value: "\(notes)", label: "Notes")
            miniStat(icon: "books.vertical", value: "\(books)", label: "Books")
            miniStat(icon: "pin.fill", value: "\(pinned)", label: "Pinned")
        }
        .padding(12)
        .depthCard(accent: Color("AppAccent"), cornerRadius: 14, elevated: true)
    }

    private func miniStat(icon: String, value: String, label: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(Color("AppPrimary"))
                .frame(width: 28, height: 28)
                .background(
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color("AppPrimary").opacity(0.2), Color("AppPrimary").opacity(0.06)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )

            VStack(alignment: .leading, spacing: 0) {
                Text(value)
                    .font(.subheadline.bold())
                    .foregroundStyle(Color("AppTextPrimary"))
                Text(label)
                    .font(.caption2)
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity)
    }
}

struct AppProgressBar: View {
    let progress: Double
    var height: CGFloat = 6
    var colors: [Color] = [Color("AppPrimary"), Color("AppAccent")]

    private var displayProgress: Double {
        progress > 0 ? max(min(progress, 1), 0.04) : 0
    }

    var body: some View {
        Capsule(style: .continuous)
            .fill(Color("AppBackground").opacity(0.5))
            .frame(height: height)
            .overlay(alignment: .leading) {
                Capsule(style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: colors,
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(maxWidth: .infinity)
                    .scaleEffect(x: displayProgress, y: 1, anchor: .leading)
            }
            .frame(height: height)
    }
}

struct CircularProgressRing: View {
    let progress: Double
    var lineWidth: CGFloat = 8
    var size: CGFloat = 80

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color("AppBackground").opacity(0.5), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    LinearGradient(
                        colors: [Color("AppPrimary"), Color("AppAccent")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))

            Text("\(Int(progress * 100))%")
                .font(.caption.bold())
                .foregroundStyle(Color("AppTextPrimary"))
        }
        .frame(width: size, height: size)
    }
}
