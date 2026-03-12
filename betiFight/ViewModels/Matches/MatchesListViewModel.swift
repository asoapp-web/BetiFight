import Foundation
import SwiftUI

enum MatchDateFilter: String, CaseIterable {
    case live
    case today
    case yesterday
    case dayBeforeYesterday
    case custom

    var title: String {
        switch self {
        case .live: return "Live"
        case .today: return "Today"
        case .yesterday: return "Yesterday"
        case .dayBeforeYesterday: return "2 days ago"
        case .custom: return "Date"
        }
    }

    var shortTitle: String {
        switch self {
        case .live: return "Live"
        case .today: return "Today"
        case .yesterday: return "Yesterday"
        case .dayBeforeYesterday: return "2 days"
        case .custom: return "Date"
        }
    }
}

@Observable
@MainActor
final class MatchesListViewModel {
    static let shared = MatchesListViewModel()

    var matches: [BetiFightMatch] = []
    var isLoading = false
    var errorMessage: String?
    var selectedDate = Date()
    var stateVersion = 0

    /// Filter for matches tab: Live / Today / Yesterday / 2 days ago / custom date
    var bfMatchFilter: MatchDateFilter = .today
    var bfCustomFilterDate: Date = Date()

    private let fixturesService = BetiFightFixturesService.shared
    private let watchedStore = BetiFightWatchedStore.shared
    private let favoritesStore = BetiFightFavoritesStore.shared

    var liveMatches: [BetiFightMatch] {
        matches.filter { $0.isLive }
    }

    var todayScheduledMatches: [BetiFightMatch] {
        matches.filter { $0.date.bfIsToday && $0.isUpcoming && !$0.isLive }
    }

    var todayFinishedMatches: [BetiFightMatch] {
        matches.filter { $0.date.bfIsToday && $0.isFinished }
    }

    var upcomingMatches: [BetiFightMatch] {
        matches.filter { $0.isUpcoming && !$0.date.bfIsToday }
    }

    var recentMatchesByDate: [(date: Date, matches: [BetiFightMatch])] {
        let cal = Calendar.current
        let todayStart = cal.startOfDay(for: Date())
        let past = matches.filter { $0.isFinished && cal.startOfDay(for: $0.date) < todayStart }
        let grouped = Dictionary(grouping: past) { cal.startOfDay(for: $0.date) }
        return grouped.sorted { $0.key > $1.key }.map { (date: $0.key, matches: $0.value.sorted { $0.date < $1.date }) }
    }

    /// Matches for the current filter (Live / Today / Yesterday / 2 days ago / custom date).
    var bfFilteredMatches: [BetiFightMatch] {
        let cal = Calendar.current
        switch bfMatchFilter {
        case .live:
            return liveMatches.sorted { $0.date < $1.date }
        case .today:
            return matches.filter { cal.isDate($0.date, inSameDayAs: Date()) }.sorted { $0.date < $1.date }
        case .yesterday:
            guard let yesterday = cal.date(byAdding: .day, value: -1, to: Date()) else { return [] }
            return matches.filter { cal.isDate($0.date, inSameDayAs: yesterday) }.sorted { $0.date < $1.date }
        case .dayBeforeYesterday:
            guard let dayBefore = cal.date(byAdding: .day, value: -2, to: Date()) else { return [] }
            return matches.filter { cal.isDate($0.date, inSameDayAs: dayBefore) }.sorted { $0.date < $1.date }
        case .custom:
            return matches.filter { cal.isDate($0.date, inSameDayAs: bfCustomFilterDate) }.sorted { $0.date < $1.date }
        }
    }

    /// Title for the current filter (e.g. for custom: "Feb 21, 2026").
    var bfFilterTitle: String {
        switch bfMatchFilter {
        case .custom:
            return bfCustomFilterDate.bfFormatted(style: .shortDate)
        default:
            return bfMatchFilter.title
        }
    }

    private var hasLoadedOnce = false

    /// Cache valid for 15 min; background refresh only if older than 5 min
    private let bfCacheTTL: TimeInterval = 15 * 60
    private let bfStaleThreshold: TimeInterval = 5 * 60

    func loadMatches() async {
        if hasLoadedOnce && !matches.isEmpty { return }

        let ud = UserDefaults.standard
        let cacheKey = BetiFightUserDefaultsKeys.bfMatchesCache

        if !hasLoadedOnce || matches.isEmpty, let data = ud.data(forKey: cacheKey) {
            let decoded = await Task.detached {
                try? JSONDecoder().decode(BfMatchesCachePayload.self, from: data)
            }.value
            if let decoded = decoded, decoded.cachedAt.addingTimeInterval(bfCacheTTL) > Date() {
                matches = decoded.matches
                hasLoadedOnce = true
                BetiFightLogger.matches("Loaded \(matches.count) matches from cache")
                isLoading = false
                if decoded.cachedAt.addingTimeInterval(bfStaleThreshold) < Date() {
                    Task { await bfRefreshMatchesInBackground(cacheKey: cacheKey) }
                }
                return
            }
        }

        isLoading = true
        errorMessage = nil
        do {
            let today = Date()
            let cal = Calendar.current
            let dates = (-3...6).compactMap { cal.date(byAdding: .day, value: $0, to: today) }.map { cal.startOfDay(for: $0) }
            BetiFightLogger.matches("Requesting dates: \(dates.first!.bfFormatted(style: .shortDate)) ... \(dates.last!.bfFormatted(style: .shortDate))")

            let fetchedMatches = try await fixturesService.fetchGames(dates: dates)
            matches = fetchedMatches.sorted { $0.date < $1.date }
            hasLoadedOnce = true

            let payload = BfMatchesCachePayload(matches: matches, cachedAt: Date())
            if let data = try? JSONEncoder().encode(payload) {
                Task.detached { UserDefaults.standard.set(data, forKey: cacheKey) }
            }

            BetiFightLogger.matches("Loaded total: \(matches.count) matches")
            let byDay = Dictionary(grouping: matches) { cal.startOfDay(for: $0.date) }
            let sortedDays = byDay.keys.sorted()
            for day in sortedDays {
                let dayOffset = cal.dateComponents([.day], from: cal.startOfDay(for: today), to: day).day ?? 0
                let label = dayOffset == 0 ? "today" : (dayOffset == -1 ? "yesterday" : (dayOffset == -2 ? "2d ago" : "\(dayOffset)"))
                BetiFightLogger.matches("  Day \(label) (\(day.bfFormatted(style: .shortDate))): \(byDay[day]!.count) matches")
            }
        } catch {
            errorMessage = error.localizedDescription
            BetiFightLogger.matches("Load failed: \(error.localizedDescription)")
        }
        isLoading = false
    }

    private func bfRefreshMatchesInBackground(cacheKey: String) async {
        let today = Date()
        let cal = Calendar.current
        let dates = (-3...6).compactMap { cal.date(byAdding: .day, value: $0, to: today) }.map { cal.startOfDay(for: $0) }
        do {
            let fetched = try await fixturesService.fetchGames(dates: dates)
            let sorted = fetched.sorted { $0.date < $1.date }
            matches = sorted
            let payload = BfMatchesCachePayload(matches: sorted, cachedAt: Date())
            if let data = try? JSONEncoder().encode(payload) {
                UserDefaults.standard.set(data, forKey: cacheKey)
            }
        } catch { /* keep existing cache */ }
    }

    func refresh() async {
        hasLoadedOnce = false
        await loadMatches()
    }

    func isWatched(matchId: String) -> Bool {
        watchedStore.isWatched(matchId: matchId)
    }

    func toggleWatched(_ match: BetiFightMatch) {
        let record = BetiFightWatchedMatchRecord(
            matchId: match.id,
            watchedAt: Date(),
            homeTeamId: match.homeTeamId,
            awayTeamId: match.awayTeamId,
            homeTeamName: match.homeTeamName,
            awayTeamName: match.awayTeamName,
            homeScore: match.homeScore,
            awayScore: match.awayScore,
            leagueName: match.leagueName
        )
        watchedStore.toggleWatched(record)
        stateVersion += 1
        BetiFightHapticManager.shared.impact(style: .light)
    }

    func isFavorite(teamId: String) -> Bool {
        favoritesStore.isFavorite(kind: .team, itemId: teamId)
    }

    func toggleFavorite(teamId: String) {
        favoritesStore.toggleFavorite(kind: .team, itemId: teamId, displayName: "")
        stateVersion += 1
        BetiFightHapticManager.shared.impact(style: .light)
    }
}

private struct BfMatchesCachePayload: Codable {
    let matches: [BetiFightMatch]
    let cachedAt: Date
}
