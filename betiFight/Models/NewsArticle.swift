import Foundation

struct NewsArticle: Codable, Identifiable, Equatable {
    let id: String
    let title: String
    let description: String?
    let content: String?
    let source: String?
    let author: String?
    let url: String
    let imageURL: String?
    let publishedAt: Date
}
