import SwiftUI

/// Optimized background: single rasterized layer, one Canvas pass, no blur filters.
struct AppBackgroundView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color("AppBackground"),
                    Color("AppSurface").opacity(0.9),
                    Color("AppBackground"),
                    Color("AppSurface").opacity(0.65)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Soft orbs — RadialGradient only (no .blur)
            orb(color: Color("AppPrimary"), opacity: 0.2)
                .frame(width: 340, height: 340)
                .offset(x: 130, y: -280)

            orb(color: Color("AppAccent"), opacity: 0.16)
                .frame(width: 300, height: 300)
                .offset(x: -150, y: 320)

            orb(color: Color("AppSurface"), opacity: 0.25)
                .frame(width: 220, height: 220)
                .offset(x: 40, y: 80)

            BackgroundPatternCanvas()
        }
        .drawingGroup(opaque: false)
        .ignoresSafeArea()
    }

    private func orb(color: Color, opacity: Double) -> some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [color.opacity(opacity), color.opacity(opacity * 0.25), .clear],
                    center: .center,
                    startRadius: 0,
                    endRadius: 170
                )
            )
            .allowsHitTesting(false)
    }
}

/// All decorative paths in one Canvas → one draw call, cached via parent drawingGroup.
private struct BackgroundPatternCanvas: View {
    var body: some View {
        Canvas { context, size in
            drawWaves(context: context, size: size)
            drawPageSilhouettes(context: context, size: size)
            drawDotGrid(context: context, size: size)
        }
        .allowsHitTesting(false)
    }

    private func drawWaves(context: GraphicsContext, size: CGSize) {
        var wave = Path()
        wave.move(to: CGPoint(x: 0, y: size.height * 0.28))
        wave.addCurve(
            to: CGPoint(x: size.width, y: size.height * 0.2),
            control1: CGPoint(x: size.width * 0.3, y: size.height * 0.08),
            control2: CGPoint(x: size.width * 0.72, y: size.height * 0.36)
        )
        wave.addLine(to: CGPoint(x: size.width, y: size.height))
        wave.addLine(to: CGPoint(x: 0, y: size.height))
        wave.closeSubpath()
        context.fill(wave, with: .color(Color("AppPrimary").opacity(0.045)))

        var wave2 = Path()
        wave2.move(to: CGPoint(x: 0, y: size.height * 0.68))
        wave2.addCurve(
            to: CGPoint(x: size.width, y: size.height * 0.74),
            control1: CGPoint(x: size.width * 0.38, y: size.height * 0.88),
            control2: CGPoint(x: size.width * 0.62, y: size.height * 0.58)
        )
        wave2.addLine(to: CGPoint(x: size.width, y: size.height))
        wave2.addLine(to: CGPoint(x: 0, y: size.height))
        wave2.closeSubpath()
        context.fill(wave2, with: .color(Color("AppAccent").opacity(0.035)))
    }

    private func drawPageSilhouettes(context: GraphicsContext, size: CGSize) {
        var topRight = Path()
        topRight.addRoundedRect(
            in: CGRect(x: size.width * 0.68, y: -16, width: 88, height: 116),
            cornerSize: CGSize(width: 8, height: 8)
        )
        context.fill(topRight, with: .color(Color("AppTextSecondary").opacity(0.04)))
        context.stroke(topRight, with: .color(Color("AppPrimary").opacity(0.07)), lineWidth: 1)

        var bottomLeft = Path()
        bottomLeft.addRoundedRect(
            in: CGRect(x: -20, y: size.height * 0.64, width: 104, height: 132),
            cornerSize: CGSize(width: 10, height: 10)
        )
        context.fill(bottomLeft, with: .color(Color("AppTextSecondary").opacity(0.04)))
        context.stroke(bottomLeft, with: .color(Color("AppAccent").opacity(0.07)), lineWidth: 1)
    }

    private func drawDotGrid(context: GraphicsContext, size: CGSize) {
        let spacing: CGFloat = 28
        var x = spacing * 0.5
        while x < size.width {
            var y = spacing * 0.5
            while y < size.height {
                let rect = CGRect(x: x, y: y, width: 1.4, height: 1.4)
                context.fill(Path(ellipseIn: rect), with: .color(Color("AppTextSecondary").opacity(0.065)))
                y += spacing
            }
            x += spacing
        }
    }
}

struct AppScreenBackgroundModifier: ViewModifier {
    var includeBackground: Bool

    func body(content: Content) -> some View {
        ZStack {
            if includeBackground {
                AppBackgroundView()
            }
            content
        }
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

extension View {
    func appScreenBackground(includeBackground: Bool = false) -> some View {
        modifier(AppScreenBackgroundModifier(includeBackground: includeBackground))
    }

    func appNavigationStyle() -> some View {
        self
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .background(Color.clear)
    }
}
