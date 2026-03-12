import SwiftUI
import WebKit

struct BetiFightDisplayView: View {
    @StateObject private var bfFlow = BetiFightFlowController.shared

    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()

            if let bfContentPath = bfFlow.bfTargetContentPath {
                BetiFightWebView(bfSource: bfContentPath)
                    .ignoresSafeArea(edges: .bottom)
            }
        }
    }
}

struct BetiFightWebView: UIViewRepresentable {
    let bfSource: String

    private static let bfUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 18_4 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.0 Mobile/15E148 Safari/604.1"
    private static let bfCookiesKey = "bf_saved_cookies_v1"

    func makeCoordinator() -> BetiFightCoordinator {
        BetiFightCoordinator()
    }

    func makeUIView(context: Context) -> WKWebView {
        let bfConfig = WKWebViewConfiguration()
        bfConfig.allowsInlineMediaPlayback = true
        bfConfig.mediaTypesRequiringUserActionForPlayback = []
        bfConfig.allowsAirPlayForMediaPlayback = true
        bfConfig.allowsPictureInPictureMediaPlayback = true
        bfConfig.websiteDataStore = WKWebsiteDataStore.default()
        bfConfig.defaultWebpagePreferences.allowsContentJavaScript = true

        let bfWebView = WKWebView(frame: .zero, configuration: bfConfig)
        bfWebView.customUserAgent = Self.bfUserAgent
        bfWebView.allowsBackForwardNavigationGestures = true
        bfWebView.scrollView.keyboardDismissMode = .interactive
        bfWebView.allowsLinkPreview = false
        bfWebView.navigationDelegate = context.coordinator
        bfWebView.uiDelegate = context.coordinator

        let bfRefresh = UIRefreshControl()
        bfRefresh.addTarget(context.coordinator, action: #selector(BetiFightCoordinator.bfHandleRefresh(_:)), for: .valueChanged)
        bfWebView.scrollView.refreshControl = bfRefresh

        context.coordinator.bfWebView = bfWebView

        bfLoadCookies(into: bfWebView) {
            if let bfURL = URL(string: self.bfSource) {
                bfWebView.load(URLRequest(url: bfURL))
            }
        }

        return bfWebView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    private func bfLoadCookies(into webView: WKWebView, completion: @escaping () -> Void) {
        guard let cookiesData = UserDefaults.standard.data(forKey: Self.bfCookiesKey),
              let cookiesArray = try? NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(cookiesData) as? [[String: Any]] else {
            completion()
            return
        }

        let group = DispatchGroup()
        for cookieDict in cookiesArray {
            var convertedDict: [HTTPCookiePropertyKey: Any] = [:]
            for (key, value) in cookieDict {
                convertedDict[HTTPCookiePropertyKey(key)] = value
            }
            if let cookie = HTTPCookie(properties: convertedDict) {
                group.enter()
                webView.configuration.websiteDataStore.httpCookieStore.setCookie(cookie) {
                    group.leave()
                }
            }
        }
        group.notify(queue: .main, execute: completion)
    }
}

final class BetiFightCoordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
    private static let bfCookiesKey = "bf_saved_cookies_v1"

    var bfWebView: WKWebView?

    @objc func bfHandleRefresh(_ sender: UIRefreshControl) {
        bfWebView?.reload()
    }

    private func bfSaveCookies(from webView: WKWebView) {
        webView.configuration.websiteDataStore.httpCookieStore.getAllCookies { cookies in
            let bfProps: [[String: Any]] = cookies.compactMap { cookie in
                guard let props = cookie.properties else { return nil }
                var dict: [String: Any] = [:]
                for (k, v) in props {
                    dict[k.rawValue] = v
                }
                return dict
            }
            guard let bfData = try? NSKeyedArchiver.archivedData(withRootObject: bfProps, requiringSecureCoding: false) else { return }
            UserDefaults.standard.set(bfData, forKey: Self.bfCookiesKey)
        }
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        // Keep reference
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        webView.scrollView.refreshControl?.endRefreshing()
        bfSaveCookies(from: webView)

        if let bfFinalPath = webView.url?.absoluteString {
            BetiFightFlowController.shared.bfCacheResource(bfFinalPath)
        }
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        webView.scrollView.refreshControl?.endRefreshing()
        BetiFightFlowController.shared.bfActivateSecondaryMode()
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        BetiFightFlowController.shared.bfActivateSecondaryMode()
    }

    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let bfUrl = navigationAction.request.url else {
            decisionHandler(.allow)
            return
        }
        let bfScheme = (bfUrl.scheme ?? "").lowercased()
        if bfScheme != "http" && bfScheme != "https" {
            UIApplication.shared.open(bfUrl)
            decisionHandler(.cancel)
            return
        }
        decisionHandler(.allow)
    }

    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let bfTarget = navigationAction.targetFrame, !bfTarget.isMainFrame {
            return nil
        }
        if let bfUrl = navigationAction.request.url {
            webView.load(URLRequest(url: bfUrl))
        }
        return nil
    }

    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
        let bfAlert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        bfAlert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler() })
        bfPresentAlert(bfAlert)
    }

    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
        let bfAlert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        bfAlert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler(true) })
        bfAlert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completionHandler(false) })
        bfPresentAlert(bfAlert)
    }

    private func bfPresentAlert(_ alert: UIAlertController) {
        guard let bfRoot = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap(\.windows)
            .first(where: { $0.isKeyWindow })?.rootViewController else { return }
        var bfTop = bfRoot
        while let presented = bfTop.presentedViewController {
            bfTop = presented
        }
        bfTop.present(alert, animated: true)
    }
}
