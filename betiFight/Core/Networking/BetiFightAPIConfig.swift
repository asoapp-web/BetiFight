import Foundation

enum BetiFightAPIConfig {
    private static func fromPlist(_ key: String) -> String? {
        Bundle.main.object(forInfoDictionaryKey: key) as? String
    }

    static var footballDataOrgKey: String? {
        fromPlist("FOOTBALL_DATA_ORG_KEY") ?? "b69a6b0edc884938a955cdfd41a40b26"
    }

    static var newsAPIKey: String? {
        fromPlist("NEWSAPI_KEY") ?? "6385493c5daf458496239cc802161b36"
    }

    static let newsAPIBaseURL = "https://newsapi.org/v2"
    static let espnRSSURL = "https://www.espn.com/espn/rss/soccer/news"
}
