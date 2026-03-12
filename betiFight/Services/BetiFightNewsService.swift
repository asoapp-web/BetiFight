import Foundation

final class BetiFightNewsService {
    static let shared = BetiFightNewsService()

    private let cache = APICache()
    private let cacheKey = "news_combined"

    private init() {}

    func fetchNews(forceRefresh: Bool = false) async throws -> [NewsArticle] {
        if !forceRefresh, let cached: [NewsArticle] = cache.get(key: cacheKey) {
            return cached
        }

        if let key = BetiFightAPIConfig.newsAPIKey, !key.isEmpty {
            do {
                let articles = try await fetchFromNewsAPI(key: key)
                if !articles.isEmpty {
                    cache.set(key: cacheKey, value: articles, ttl: 1800)
                    BetiFightLogger.news("NewsAPI: loaded \(articles.count) articles (with images)")
                    return articles
                }
            } catch {
                BetiFightLogger.news("NewsAPI failed, falling back to RSS: \(error.localizedDescription)")
            }
        }

        let articles = try await fetchFromRSS()
        cache.set(key: cacheKey, value: articles, ttl: 1800)
        return articles
    }

    private func fetchFromNewsAPI(key: String) async throws -> [NewsArticle] {
        var comp = URLComponents(string: BetiFightAPIConfig.newsAPIBaseURL + "/top-headlines")
        comp?.queryItems = [
            URLQueryItem(name: "category", value: "sports"),
            URLQueryItem(name: "q", value: "football soccer"),
            URLQueryItem(name: "pageSize", value: "30"),
            URLQueryItem(name: "apiKey", value: key)
        ]
        guard let url = comp?.url else { throw BetiFightAPIError.invalidURL }
        BetiFightLogger.apiRequest(method: "GET", url: url.absoluteString, querySummary: "category=sports, q=football soccer, pageSize=30")
        var request = URLRequest(url: url)
        request.timeoutInterval = 25
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            BetiFightLogger.apiResponse(status: 0, endpoint: "NewsAPI /top-headlines", bodyLength: data.count, summary: "Invalid response (not HTTP)")
            throw BetiFightAPIError.invalidResponse
        }
        let bodyPreview = String(data: data, encoding: .utf8).map { String($0.prefix(400)) } ?? "<non-UTF8>"
        guard (200...299).contains(http.statusCode) else {
            BetiFightLogger.apiResponse(status: http.statusCode, endpoint: "NewsAPI /top-headlines", bodyLength: data.count, summary: "Error: \(bodyPreview.prefix(200))")
            throw BetiFightAPIError.httpError(statusCode: http.statusCode)
        }
        do {
            let decoded = try JSONDecoder().decode(NewsAPIResponse.self, from: data)
            let articles = (decoded.articles ?? []).compactMap { $0.toNewsArticle() }
            BetiFightLogger.apiResponse(status: http.statusCode, endpoint: "NewsAPI /top-headlines", bodyLength: data.count, summary: "articles: \(articles.count)", bodyPreview: bodyPreview)
            return articles
        } catch {
            BetiFightLogger.apiDecodeFailure(endpoint: "NewsAPI /top-headlines", decodingError: error, responseBodyPreview: bodyPreview)
            throw BetiFightAPIError.decodingError(error)
        }
    }

    private func fetchFromRSS() async throws -> [NewsArticle] {
        guard let url = URL(string: BetiFightAPIConfig.espnRSSURL) else {
            throw BetiFightAPIError.invalidURL
        }
        BetiFightLogger.apiRequest(method: "GET", url: url.absoluteString, querySummary: "ESPN RSS")
        var request = URLRequest(url: url)
        request.timeoutInterval = 30
        request.setValue("Mozilla/5.0", forHTTPHeaderField: "User-Agent")
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            BetiFightLogger.apiResponse(status: 0, endpoint: "RSS ESPN", bodyLength: data.count, summary: "Invalid response")
            throw BetiFightAPIError.invalidResponse
        }
        let bodyPreview = String(data: data, encoding: .utf8).map { String($0.prefix(400)) } ?? "<non-UTF8>"
        guard (200...299).contains(httpResponse.statusCode) else {
            BetiFightLogger.apiResponse(status: httpResponse.statusCode, endpoint: "RSS ESPN", bodyLength: data.count, summary: "HTTP error")
            throw BetiFightAPIError.invalidResponse
        }
        do {
            let parser = RSSParser()
            let articles = try parser.parse(data: data)
            BetiFightLogger.apiResponse(status: httpResponse.statusCode, endpoint: "RSS ESPN", bodyLength: data.count, summary: "items: \(articles.count)", bodyPreview: bodyPreview)
            return articles
        } catch {
            BetiFightLogger.apiDecodeFailure(endpoint: "RSS ESPN", decodingError: error, responseBodyPreview: bodyPreview)
            throw error
        }
    }
}

final class RSSParser {
    func parse(data: Data) throws -> [NewsArticle] {
        let parser = XMLParser(data: data)
        let delegate = RSSParserDelegate()
        parser.delegate = delegate
        parser.parse()

        if delegate.articles.isEmpty && parser.parserError == nil {
            throw BetiFightAPIError.noData
        }

        return delegate.articles
    }
}

final class RSSParserDelegate: NSObject, XMLParserDelegate {
    var articles: [NewsArticle] = []
    var currentElement = ""
    var currentTitle = ""
    var currentDescription = ""
    var currentLink = ""
    var currentPubDate = ""
    var currentImageURL: String?
    var inItem = false

    static func extractFirstImageURL(from html: String) -> String? {
        let lower = html.lowercased()
        guard let srcRange = lower.range(of: "src=\"") ?? lower.range(of: "src='") else { return nil }
        let quoteChar = html[srcRange.upperBound]
        let afterQuote = html[html.index(after: srcRange.upperBound)...]
        guard let endIdx = afterQuote.firstIndex(of: quoteChar) else { return nil }
        var url = String(afterQuote[..<endIdx]).trimmingCharacters(in: .whitespaces)
        if url.hasPrefix("http://") {
            url = "https" + url.dropFirst(4)
        }
        return url.hasPrefix("http") ? url : nil
    }

    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String: String] = [:]) {
        currentElement = elementName

        if elementName == "item" {
            inItem = true
            currentTitle = ""
            currentDescription = ""
            currentLink = ""
            currentPubDate = ""
            currentImageURL = nil
        }

        if elementName == "enclosure", let url = attributeDict["url"] {
            currentImageURL = url
        }

        if elementName == "media:content", let url = attributeDict["url"] {
            currentImageURL = url
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        guard inItem else { return }
        let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        switch currentElement {
        case "title": currentTitle += trimmed
        case "description": currentDescription += trimmed
        case "link": currentLink += trimmed
        case "pubDate": currentPubDate += trimmed
        default: break
        }
    }

    func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {
        if elementName == "item" {
            inItem = false
            guard !currentTitle.isEmpty, !currentLink.isEmpty else { return }
            let dateFormatter = DateFormatter()
            dateFormatter.locale = Locale(identifier: "en_US_POSIX")
            dateFormatter.dateFormat = "EEE, dd MMM yyyy HH:mm:ss Z"
            var publishedAt = dateFormatter.date(from: currentPubDate)
            if publishedAt == nil {
                dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
                publishedAt = dateFormatter.date(from: currentPubDate)
            }
            if publishedAt == nil { publishedAt = Date() }
            let cleanDescription = currentDescription
                .replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            var imageURL: String? = currentImageURL.map { url in
                var s = url.trimmingCharacters(in: .whitespacesAndNewlines)
                if s.lowercased().hasPrefix("http://") { s = "https" + s.dropFirst(4) }
                return s
            }
            if imageURL == nil, let imgURL = Self.extractFirstImageURL(from: currentDescription) {
                imageURL = imgURL
            }
            let article = NewsArticle(
                id: UUID().uuidString,
                title: currentTitle.trimmingCharacters(in: .whitespacesAndNewlines),
                description: cleanDescription.isEmpty ? nil : cleanDescription,
                content: nil,
                source: "ESPN",
                author: nil,
                url: currentLink.trimmingCharacters(in: .whitespacesAndNewlines),
                imageURL: imageURL,
                publishedAt: publishedAt ?? Date()
            )
            articles.append(article)
        }
    }
}
