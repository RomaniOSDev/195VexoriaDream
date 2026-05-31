import SwiftUI

private enum OnboardingPageKind: Int, CaseIterable, Identifiable {
    case welcome
    case notes
    case library

    var id: Int { rawValue }

    var stepLabel: String {
        "Step \(rawValue + 1) of \(Self.allCases.count)"
    }

    var headline: String {
        switch self {
        case .welcome: return "Your reading hub"
        case .notes: return "Capture every insight"
        case .library: return "Ready when you are"
        }
    }

    var description: String {
        switch self {
        case .welcome:
            return "Organize books, themes, and notes in one calm workspace built for focused reading."
        case .notes:
            return "Tap Add Note to save quotes, reflections, and ideas while you read."
        case .library:
            return "Pick a book from your library and start your first note in seconds."
        }
    }

    var icon: String {
        switch self {
        case .welcome: return "books.vertical.fill"
        case .notes: return "note.text"
        case .library: return "book.fill"
        }
    }

    var accent: Color {
        switch self {
        case .welcome: return Color("AppPrimary")
        case .notes: return Color("AppAccent")
        case .library: return Color("AppPrimary")
        }
    }
}

struct OnboardingView: View {
    @EnvironmentObject private var store: AppDataStore

    @State private var currentPage = 0
    @State private var heroScale: CGFloat = 0.88
    @State private var heroOpacity: Double = 0
    @State private var textOffset: CGFloat = 16

    private var page: OnboardingPageKind {
        OnboardingPageKind(rawValue: currentPage) ?? .welcome
    }

    private var isLastPage: Bool {
        currentPage >= OnboardingPageKind.allCases.count - 1
    }

    var body: some View {
        ZStack {
            AppBackgroundView()

            VStack(spacing: 0) {
                headerBar
                    .padding(.horizontal, 24)
                    .padding(.top, 12)

                TabView(selection: $currentPage) {
                    ForEach(OnboardingPageKind.allCases) { kind in
                        onboardingPage(kind: kind)
                            .tag(kind.rawValue)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.3), value: currentPage)

                footer
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
            }
        }
        .onAppear { playPageTransition() }
        .onChange(of: currentPage) { _ in playPageTransition() }
    }

    private var headerBar: some View {
        HStack {
            AppBadge(text: page.stepLabel, style: .muted)

            Spacer()

            if !isLastPage {
                Button("Skip") {
                    FeedbackService.lightTap()
                    store.completeOnboarding()
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color("AppTextSecondary"))
                .frame(minHeight: 44)
            }
        }
    }

    private var footer: some View {
        VStack(spacing: 20) {
            pageIndicator

            AppPrimaryButton(
                title: isLastPage ? "Get Started" : "Continue",
                icon: isLastPage ? "checkmark" : "arrow.right"
            ) {
                if isLastPage {
                    FeedbackService.mediumTap()
                    store.completeOnboarding()
                } else {
                    FeedbackService.lightTap()
                    withAnimation(.easeInOut(duration: 0.3)) {
                        currentPage += 1
                    }
                }
            }
        }
    }

    private var pageIndicator: some View {
        HStack(spacing: 6) {
            ForEach(OnboardingPageKind.allCases) { kind in
                Capsule(style: .continuous)
                    .fill(indicatorFill(isActive: kind.rawValue == currentPage))
                    .frame(width: kind.rawValue == currentPage ? 28 : 8, height: 8)
                    .animation(.spring(response: 0.4, dampingFraction: 0.75), value: currentPage)
            }
        }
    }

    private func indicatorFill(isActive: Bool) -> LinearGradient {
        if isActive {
            return LinearGradient(
                colors: [Color("AppPrimary"), Color("AppAccent")],
                startPoint: .leading,
                endPoint: .trailing
            )
        }
        return LinearGradient(
            colors: [
                Color("AppTextSecondary").opacity(0.35),
                Color("AppTextSecondary").opacity(0.18)
            ],
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    @ViewBuilder
    private func onboardingPage(kind: OnboardingPageKind) -> some View {
        VStack(spacing: 28) {
            Spacer(minLength: 8)

            OnboardingHeroPanel(kind: kind)
                .scaleEffect(heroScale)
                .opacity(heroOpacity)

            AppCardContainer(accent: kind.accent, elevated: true) {
                VStack(spacing: 14) {
                    HStack(spacing: 12) {
                        AppIconBadge(systemImage: kind.icon, size: 44, tint: kind.accent)

                        Text(kind.headline)
                            .font(.title3.bold())
                            .foregroundStyle(Color("AppTextPrimary"))
                            .multilineTextAlignment(.leading)
                            .lineLimit(2)
                            .minimumScaleFactor(0.7)

                        Spacer(minLength: 0)
                    }

                    Text(kind.description)
                        .font(.body)
                        .foregroundStyle(Color("AppTextSecondary"))
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(18)
            }
            .offset(y: textOffset)

            Spacer(minLength: 8)
        }
    }

    private func playPageTransition() {
        heroScale = 0.88
        heroOpacity = 0
        textOffset = 16
        withAnimation(.spring(response: 0.45, dampingFraction: 0.78)) {
            heroScale = 1
            heroOpacity = 1
            textOffset = 0
        }
    }
}

// MARK: - Hero panel

private struct OnboardingHeroPanel: View {
    let kind: OnboardingPageKind

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [kind.accent.opacity(0.28), kind.accent.opacity(0.06), .clear],
                        center: .center,
                        startRadius: 10,
                        endRadius: 110
                    )
                )
                .frame(width: 220, height: 220)
                .allowsHitTesting(false)

            VStack(spacing: 0) {
                switch kind {
                case .welcome:
                    WelcomeOnboardingArt()
                case .notes:
                    NotesOnboardingArt()
                case .library:
                    LibraryOnboardingArt()
                }
            }
            .frame(height: 170)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .padding(.horizontal, 28)
        .depthCard(accent: kind.accent, cornerRadius: 24, elevated: true)
        .padding(.horizontal, 24)
    }
}

// MARK: - Illustrations

private struct WelcomeOnboardingArt: View {
    var body: some View {
        HStack(spacing: 16) {
            bookSpine(tint: Color("AppPrimary"))
            bookSpine(tint: Color("AppAccent"))
                .scaleEffect(0.92)
                .offset(y: 8)

            VStack(spacing: 10) {
                AppIconBadge(systemImage: "note.text", size: 48, tint: Color("AppPrimary"))
                AppBadge(text: "Themes", style: .primary)
            }
        }
    }

    private func bookSpine(tint: Color) -> some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [tint.opacity(0.45), tint.opacity(0.12)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: 56, height: 80)

            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(tint.opacity(0.65))
                .frame(width: 4, height: 80)
                .offset(x: 8)

            Image(systemName: "book.closed.fill")
                .font(.title3)
                .foregroundStyle(tint)
                .frame(width: 56, height: 80)
        }
    }
}

private struct NotesOnboardingArt: View {
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    AppIconBadge(systemImage: "quote.opening", size: 36, tint: Color("AppAccent"))
                    AppBadge(text: "Quote", style: .accent)
                }

                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(Color("AppBackground").opacity(0.45))
                    .frame(height: 8)
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(Color("AppBackground").opacity(0.35))
                    .frame(width: 120, height: 8)
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(Color("AppBackground").opacity(0.25))
                    .frame(width: 90, height: 8)
            }
            .padding(16)
            .frame(width: 190, alignment: .leading)
            .depthCard(accent: Color("AppAccent"), cornerRadius: 16, elevated: false)

            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color("AppPrimary"), Color("AppAccent")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 52, height: 52)

                Image(systemName: "pencil")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Color("AppBackground"))
                    .rotationEffect(.degrees(-18))
            }
            .compositingGroup()
            .shadow(color: Color("AppPrimary").opacity(0.3), radius: 5, y: 3)
            .offset(x: 12, y: 12)
        }
        .frame(height: 150)
    }
}

private struct LibraryOnboardingArt: View {
    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 10) {
                statChip(icon: "books.vertical", value: "12", label: "Books")
                statChip(icon: "note.text", value: "48", label: "Notes")
            }

            AppProgressBar(progress: 0.62, height: 8)
                .frame(width: 180)

            HStack(spacing: 8) {
                AppBadge(text: "Reading", style: .primary)
                AppBadge(text: "62%", style: .status)
            }
        }
    }

    private func statChip(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(Color("AppPrimary"))
            Text(value)
                .font(.subheadline.bold())
                .foregroundStyle(Color("AppTextPrimary"))
            Text(label)
                .font(.caption2)
                .foregroundStyle(Color("AppTextSecondary"))
        }
        .frame(width: 72)
        .padding(.vertical, 10)
        .depthCard(accent: Color("AppPrimary"), cornerRadius: 12, elevated: false)
    }
}
