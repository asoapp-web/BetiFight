import Foundation

final class FootballDataOrgClient {
    static let shared = FootballDataOrgClient()

    private let baseURL = "https://api.football-data.org/v4"
    private let session: URLSession
    private var requestTimestamps: [Date] = []
    private let rateLimit = 10
    private let rateWindow: TimeInterval = 60

    private var apiKey: String {
        BetiFightAPIConfig.footballDataOrgKey ?? "b69a6b0edc884938a955cdfd41a40b26"
    }

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        session = URLSession(configuration: config)
    }

    func fetch<T: Decodable>(endpoint: String, as type: T.Type) async throws -> T {
        try await waitForRateLimit()
        guard let url = URL(string: "\(baseURL)/\(endpoint)") else {
            throw BetiFightAPIError.invalidURL
        }
        var request = URLRequest(url: url)
        request.setValue(apiKey, forHTTPHeaderField: "X-Auth-Token")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        let (data, response) = try await session.data(for: request)
        requestTimestamps.append(Date())
        guard let http = response as? HTTPURLResponse else {
            throw BetiFightAPIError.invalidResponse
        }
        if http.statusCode == 429 {
            throw BetiFightAPIError.rateLimitExceeded
        }
        guard (200...299).contains(http.statusCode) else {
            if endpoint.contains("matches") {
                let bodyPreview = String(data: data, encoding: .utf8)?.prefix(800) ?? ""
                BetiFightLogger.matches("API error \(http.statusCode) body: \(bodyPreview)")
            }
            throw BetiFightAPIError.httpError(statusCode: http.statusCode)
        }
        if endpoint.contains("matches") {
            let bodyPreview = String(data: data, encoding: .utf8) ?? ""
            BetiFightLogger.matches("API response body length: \(data.count) bytes")
            if bodyPreview.count > 400 {
                BetiFightLogger.matches("API response (first 400 chars): \(String(bodyPreview.prefix(400)))...")
            } else {
                BetiFightLogger.matches("API response: \(bodyPreview)")
            }
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(T.self, from: data)
    }

    private func waitForRateLimit() async throws {
        let now = Date()
        requestTimestamps.removeAll { now.timeIntervalSince($0) > rateWindow }
        if requestTimestamps.count >= rateLimit {
            let oldest = requestTimestamps.min() ?? now
            let wait = rateWindow - now.timeIntervalSince(oldest)
            if wait > 0 {
                try await Task.sleep(nanoseconds: UInt64(wait * 1_000_000_000))
            }
        }
    }
}
