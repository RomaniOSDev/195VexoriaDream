import SwiftUI

struct PrivacyPolicyView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var policyText = ""

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()

                ScrollView {
                    if policyText.isEmpty {
                        ProgressView()
                            .tint(Color("AppPrimary"))
                            .padding(.top, 40)
                    } else if let attributed = try? AttributedString(markdown: policyText) {
                        Text(attributed)
                            .foregroundStyle(Color("AppTextPrimary"))
                            .tint(Color("AppPrimary"))
                            .padding(16)
                    } else {
                        Text(policyText)
                            .foregroundStyle(Color("AppTextPrimary"))
                            .padding(16)
                    }
                }
            }
            .navigationTitle("Privacy Policy")
            .navigationBarTitleDisplayMode(.inline)
            .appNavigationStyle()
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        FeedbackService.lightTap()
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                    .frame(minWidth: 44, minHeight: 44)
                }
            }
            .onAppear {
                loadPolicy()
            }
        }
    }

    private func loadPolicy() {
        guard let url = Bundle.main.url(forResource: "privacy_policy", withExtension: "md"),
              let content = try? String(contentsOf: url, encoding: .utf8) else {
            policyText = "# Privacy Policy\n\nUnable to load policy."
            return
        }
        policyText = content
    }
}
