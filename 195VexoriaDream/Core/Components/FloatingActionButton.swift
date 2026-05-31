import SwiftUI

struct FloatingActionButton: View {
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button {
            FeedbackService.lightTap()
            action()
        } label: {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color("AppAccent"),
                                Color("AppPrimary"),
                                Color("AppPrimary").opacity(0.85)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 58, height: 58)
                    .overlay(
                        Circle()
                            .stroke(Color("AppTextPrimary").opacity(0.18), lineWidth: 1)
                    )

                Image(systemName: "plus")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Color("AppBackground"))
            }
            .compositingGroup()
            .shadow(color: Color("AppPrimary").opacity(isPressed ? 0.2 : 0.4), radius: isPressed ? 4 : 8, y: isPressed ? 2 : 5)
            .scaleEffect(isPressed ? 0.92 : 1)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.75)) {
                        isPressed = true
                    }
                }
                .onEnded { _ in
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.75)) {
                        isPressed = false
                    }
                }
        )
        .accessibilityLabel("Add")
    }
}
