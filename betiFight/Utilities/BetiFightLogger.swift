import Foundation
import os.log

enum BetiFightLogger {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "com.betiFight"

    static func apiRequest(method: String = "GET", url: String, querySummary: String? = nil) {
        var msg = "→ Request: \(method) \(url)"
        if let q = querySummary, !q.isEmpty { msg += "\n  Query: \(q)" }
        log("[BetiFight API] \(msg)", category: "api")
    }

    static func apiResponse(status: Int, endpoint: String, bodyLength: Int, summary: String? = nil, bodyPreview: String? = nil) {
        var msg = "← Response: HTTP \(status) \(endpoint) (body \(bodyLength) bytes)"
        if let s = summary { msg += "\n  API says: \(s)" }
        if let raw = bodyPreview, !raw.isEmpty { msg += "\n  Raw body (preview): \(raw)" }
        log("[BetiFight API] \(msg)", category: "api")
    }

    static func apiDecodeFailure(endpoint: String, decodingError: Error, responseBodyPreview: String) {
        let errorDetail = (decodingError as? DecodingError).map { decodeErrorDescription($0) } ?? decodingError.localizedDescription
        let msg = """
            ✗ Decode failed \(endpoint)
            Decoding error: \(errorDetail)
            Response body (first 600 chars): \(responseBodyPreview)
            """
        log("[BetiFight API] \(msg)", category: "api")
    }

    static func cache(_ message: String, key: String? = nil) {
        let text = key.map { "\(message) key=\($0)" } ?? message
        log("[BetiFight Cache] \(text)", category: "cache")
    }

    static func news(_ message: String) {
        log("[BetiFight News] \(message)", category: "news")
    }

    static func error(_ message: String, error: Error? = nil) {
        let text = error.map { "\(message) error=\($0.localizedDescription)" } ?? message
        log("[BetiFight Error] \(text)", category: "error")
    }

    static func info(_ message: String) {
        log("[BetiFight Info] \(message)", category: "info")
    }

    static func matches(_ message: String) {
        log("[BetiFight Matches] \(message)", category: "matches")
    }

    private static func decodeErrorDescription(_ e: DecodingError) -> String {
        switch e {
        case .keyNotFound(let key, let context):
            return "Missing key '\(key.stringValue)' at \(context.codingPath.map(\.stringValue).joined(separator: "."))"
        case .typeMismatch(let type, let context):
            return "Type mismatch expected \(type) at \(context.codingPath.map(\.stringValue).joined(separator: ".")): \(context.debugDescription)"
        case .valueNotFound(let type, let context):
            return "Value null for \(type) at \(context.codingPath.map(\.stringValue).joined(separator: "."))"
        case .dataCorrupted(let context):
            return "Data corrupted: \(context.debugDescription)"
        @unknown default:
            return e.localizedDescription
        }
    }

    private static func log(_ message: String, category: String) {
        #if DEBUG
        print(message)
        #endif
        if #available(iOS 14.0, *) {
            let log = OSLog(subsystem: subsystem, category: category)
            os_log("%{public}@", log: log, type: .default, message)
        }
    }
}
