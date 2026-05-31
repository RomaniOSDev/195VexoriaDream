import StoreKit
import UIKit

enum AppExternalLink: String {
    case privacyPolicy = "https://vexoria195dream.site/privacy/221"
    case support = "https://vexoria195dream.site/terms/221"

    var url: URL? {
        URL(string: rawValue)
    }

    func open() {
        guard let url else { return }
        UIApplication.shared.open(url)
    }

    static func rateApp() {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene else { return }
        SKStoreReviewController.requestReview(in: windowScene)
    }
}
