import SwiftUI

struct ShakeEffect: GeometryEffect {
    var amount: CGFloat = 8
    var shakes: CGFloat = 0

    var animatableData: CGFloat {
        get { shakes }
        set { shakes = newValue }
    }

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(
            CGAffineTransform(translationX: amount * sin(shakes * .pi * 2), y: 0)
        )
    }
}

struct ShakeModifier: ViewModifier {
    @Binding var trigger: Bool

    @State private var shakes: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .modifier(ShakeEffect(shakes: shakes))
            .onChange(of: trigger) { newValue in
                guard newValue else { return }
                withAnimation(.default) {
                    shakes = 1
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    shakes = 0
                    trigger = false
                }
            }
    }
}

extension View {
    func shake(trigger: Binding<Bool>) -> some View {
        modifier(ShakeModifier(trigger: trigger))
    }
}
