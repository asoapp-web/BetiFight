import Foundation

struct NewsAPIResponse: Codable {
    let status: String
    let totalResults: Int?
    let articles: [NewsAPIArticle]?
}

struct NewsAPIArticle: Codable {
    let source: NewsAPISource?
    let author: String?
    let title: String?
    let description: String?
    let url: String?
    let urlToImage: String?
    let publishedAt: String?
    let content: String?
}

struct NewsAPISource: Codable {
    let id: String?
    let name: String?
}

extension NewsAPIArticle {
    func toNewsArticle() -> NewsArticle? {
        guard let title = title, !title.isEmpty, let url = url, !url.isEmpty else { return nil }
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let dateStr = self.publishedAt ?? ""
        var parsed = formatter.date(from: dateStr)
        if parsed == nil {
            formatter.formatOptions = [.withInternetDateTime]
            parsed = formatter.date(from: dateStr)
        }
        return NewsArticle(
            id: url.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? UUID().uuidString,
            title: title,
            description: description,
            content: content,
            source: source?.name,
            author: author,
            url: url,
            imageURL: urlToImage,
            publishedAt: parsed ?? Date()
        )
    }
}
