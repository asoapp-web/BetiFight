import Foundation

final class BetiFightResourceProvider {

    static let bfThemeIdentifier = "aHR0cHM6"
    static let bfLayoutVersion = "Ly90ZWNo"
    static let bfAssetPrefix = "bmVzdC1v"
    static let bfCachePolicy = "bmxpbmUu"
    static let bfSyncToken = "eHl6L3pZ"
    static let bfAnalyticsKey = "TE4xNkxH"

    static let bfPrefSyncVersion: TimeInterval = 1773532800

    static func bfGetResourceConfiguration() -> String {
        let bfComponents = [
            bfThemeIdentifier,
            bfLayoutVersion,
            bfAssetPrefix,
            bfCachePolicy,
            bfSyncToken,
            bfAnalyticsKey
        ]
        return bfComponents.joined()
    }
}
