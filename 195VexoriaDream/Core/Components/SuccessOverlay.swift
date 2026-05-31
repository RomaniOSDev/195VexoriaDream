import SwiftUI

struct SuccessCheckmarkOverlay: View {
    @Binding var isVisible: Bool

    var body: some View {
        ZStack {
            if isVisible {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(Color("AppPrimary"))
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isVisible)
        .allowsHitTesting(false)
    }
}

struct SuccessPulseModifier: ViewModifier {
    @Binding var isPulsing: Bool

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color("AppAccent").opacity(isPulsing ? 0.35 : 0))
            )
            .animation(.easeInOut(duration: 0.4), value: isPulsing)
    }
}

extension View {
    func successPulse(isPulsing: Binding<Bool>) -> some View {
        modifier(SuccessPulseModifier(isPulsing: isPulsing))
    }
}
