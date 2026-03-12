import Foundation
import SwiftUI

@Observable
@MainActor
final class NewsListViewModel {
    var articles: [NewsArticle] = []
    var isLoading = false
    var isLoadingMore = false
    var hasMoreContent = false
    var errorMessage: String?

    private let newsService = BetiFightNewsService.shared

    func loadNews() async {
        isLoading = true
        errorMessage = nil
        do {
            articles = try await newsService.fetchNews()
            hasMoreContent = false
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func refresh() async {
        isLoading = true
        errorMessage = nil
        do {
            articles = try await newsService.fetchNews(forceRefresh: true)
            hasMoreContent = false
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func loadMore() async {
        guard !isLoadingMore, hasMoreContent else { return }
        isLoadingMore = true
        try? await Task.sleep(for: .milliseconds(500))
        isLoadingMore = false
        hasMoreContent = false
    }
}
