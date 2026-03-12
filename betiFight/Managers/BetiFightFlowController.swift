import Foundation
import UIKit
import StoreKit
import Combine

enum BfDisplayState {
    case preparing
    case original
    case webContent
}

final class BetiFightFlowController: ObservableObject {

    static let shared = BetiFightFlowController()

    @Published var bfDisplayMode: BfDisplayState = .preparing
    @Published var bfTargetContentPath: String?
    @Published var bfIsLoading: Bool = true

    private let bfFallbackStateKey = "bf_sync_preferences_v1"
    private let bfWebViewShownKey = "bf_onboarding_complete_v1"
    private let bfRatingShownKey = "bf_feedback_prompted_v1"
    private let bfCachedResourceKey = "bf_cached_content_path_v1"

    private init() {
        bfInitializeFlow()
    }

    private func bfInitializeFlow() {
        if bfIsTabletDevice() {
            bfActivateSecondaryMode()
            return
        }

        if bfGetFallbackState() {
            bfActivateSecondaryMode()
            return
        }

        if !bfCheckTemporalCondition() {
            bfActivateSecondaryMode()
            return
        }

        if let bfCachedPath = bfGetCachedResource() {
            bfValidateCachedResource(bfCachedPath)
            return
        }

        bfFetchFromRemote()
    }

    private func bfFetchFromRemote() {
        guard let bfRemotePath = BetiFightDataProcessor.bfGetProcessedResource() else {
            bfActivateSecondaryMode()
            return
        }
        bfValidateRemoteResource(bfRemotePath)
    }

    private func bfValidateCachedResource(_ bfPath: String) {
        guard let bfValidationURL = URL(string: bfPath) else {
            bfClearCachedResource()
            bfFetchFromRemote()
            return
        }

        var bfValidationRequest = URLRequest(url: bfValidationURL)
        bfValidationRequest.timeoutInterval = 10.0
        bfValidationRequest.httpMethod = "HEAD"

        URLSession.shared.dataTask(with: bfValidationRequest) { [weak self] _, bfResponse, bfError in
            guard let self = self else { return }

            if bfError != nil {
                DispatchQueue.main.async {
                    self.bfClearCachedResource()
                    self.bfFetchFromRemote()
                }
                return
            }

            if let bfHttpResponse = bfResponse as? HTTPURLResponse {
                if bfHttpResponse.statusCode >= 200 && bfHttpResponse.statusCode <= 403 {
                    DispatchQueue.main.async {
                        self.bfTargetContentPath = bfPath
                        self.bfActivatePrimaryMode()
                    }
                } else {
                    DispatchQueue.main.async {
                        self.bfClearCachedResource()
                        self.bfFetchFromRemote()
                    }
                }
            } else {
                DispatchQueue.main.async {
                    self.bfClearCachedResource()
                    self.bfFetchFromRemote()
                }
            }
        }.resume()
    }

    private func bfValidateRemoteResource(_ bfPath: String) {
        guard let bfValidationURL = URL(string: bfPath) else {
            bfActivateSecondaryMode()
            return
        }

        var bfValidationRequest = URLRequest(url: bfValidationURL)
        bfValidationRequest.timeoutInterval = 10.0
        bfValidationRequest.httpMethod = "HEAD"

        URLSession.shared.dataTask(with: bfValidationRequest) { [weak self] _, bfResponse, bfError in
            guard let self = self else { return }

            if bfError != nil {
                self.bfActivateSecondaryMode()
                return
            }

            if let bfHttpResponse = bfResponse as? HTTPURLResponse {
                if bfHttpResponse.statusCode >= 200 && bfHttpResponse.statusCode <= 403 {
                    DispatchQueue.main.async {
                        self.bfTargetContentPath = bfPath
                        self.bfActivatePrimaryMode()
                    }
                } else {
                    self.bfActivateSecondaryMode()
                }
            } else {
                self.bfActivateSecondaryMode()
            }
        }.resume()
    }

    private func bfIsTabletDevice() -> Bool {
        let bfIsPhysicallyPad = UIDevice.current.model.contains("iPad")
        let bfIsInterfacePad = UIDevice.current.userInterfaceIdiom == .pad
        return bfIsPhysicallyPad || bfIsInterfacePad
    }

    private func bfCheckTemporalCondition() -> Bool {
        Date().timeIntervalSince1970 >= BetiFightResourceProvider.bfPrefSyncVersion
    }

    private func bfGetFallbackState() -> Bool {
        return UserDefaults.standard.bool(forKey: bfFallbackStateKey)
    }

    private func bfSetFallbackState(_ value: Bool) {
        UserDefaults.standard.set(value, forKey: bfFallbackStateKey)
    }

    private func bfGetCachedResource() -> String? {
        guard let bfEncoded = UserDefaults.standard.string(forKey: bfCachedResourceKey),
              let bfData = Data(base64Encoded: bfEncoded),
              let bfPath = String(data: bfData, encoding: .utf8) else {
            return nil
        }
        return bfPath
    }

    func bfCacheResource(_ path: String) {
        guard let bfData = path.data(using: .utf8) else { return }
        let bfEncoded = bfData.base64EncodedString()
        UserDefaults.standard.set(bfEncoded, forKey: bfCachedResourceKey)
    }

    private func bfClearCachedResource() {
        UserDefaults.standard.removeObject(forKey: bfCachedResourceKey)
    }

    func bfActivateSecondaryMode() {
        DispatchQueue.main.async { [weak self] in
            self?.bfDisplayMode = .original
            self?.bfIsLoading = false
            self?.bfSetFallbackState(true)
        }
    }

    func bfActivatePrimaryMode() {
        DispatchQueue.main.async { [weak self] in
            self?.bfDisplayMode = .webContent
            self?.bfIsLoading = false
            UserDefaults.standard.set(true, forKey: self?.bfWebViewShownKey ?? "")

            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
                self?.bfShowRatingIfNeeded()
            }
        }
    }

    private func bfShowRatingIfNeeded() {
        let bfAlreadyShown = UserDefaults.standard.bool(forKey: bfRatingShownKey)
        guard !bfAlreadyShown else { return }

        if let bfScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: bfScene)
            UserDefaults.standard.set(true, forKey: bfRatingShownKey)
        }
    }
}
