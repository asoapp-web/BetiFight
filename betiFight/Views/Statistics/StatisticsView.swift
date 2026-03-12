import SwiftUI

struct StatisticsView: View {
    @State private var viewModel = StatisticsViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                CustomBackground()

                if viewModel.stats.totalWatchedMatches == 0 && viewModel.favoriteTeams.isEmpty {
                    EmptyStateView(
                        icon: "chart.bar",
                        title: "No Statistics Yet",
                        message: "Mark matches as watched (tap the check on a match) and add favorite teams (tap the star) to see your statistics here.",
                        buttonTitle: nil,
                        action: nil
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: 14) {
                            HStack(spacing: 12) {
                                StatCard(
                                    title: "Watched",
                                    value: "\(viewModel.stats.totalWatchedMatches)",
                                    icon: "eye.fill"
                                )
                                StatCard(
                                    title: "Fav Teams",
                                    value: "\(viewModel.stats.favoriteTeamsCount)",
                                    icon: "star.fill"
                                )
                            }

                            if !viewModel.stats.watchedMatchesByLeague.isEmpty {
                                StatSectionCard(title: "By League", icon: "trophy.fill") {
                                    ForEach(Array(viewModel.stats.watchedMatchesByLeague.keys.sorted()), id: \.self) { league in
                                        StatRowItem(
                                            label: league,
                                            value: "\(viewModel.stats.watchedMatchesByLeague[league] ?? 0)"
                                        )
                                    }
                                }
                            }

                            if !viewModel.favoriteTeams.isEmpty {
                                StatSectionCard(title: "Favorite Teams", icon: "person.3.fill") {
                                    ForEach(viewModel.favoriteTeams) { fav in
                                        StatRowItem(
                                            label: fav.displayName,
                                            value: "\(viewModel.stats.watchedMatchesByTeam[fav.displayName] ?? 0)"
                                        )
                                    }
                                }
                            }

                            if !viewModel.watchedMatches.isEmpty {
                                StatSectionCard(title: "Recent Watched", icon: "clock.fill") {
                                    ForEach(viewModel.watchedMatches.prefix(10)) { match in
                                        HStack(spacing: 10) {
                                            VStack(alignment: .leading, spacing: 3) {
                                                Text("\(match.homeTeamName) vs \(match.awayTeamName)")
                                                    .font(.system(size: 14, weight: .medium))
                                                    .foregroundStyle(Color.bfTextPrimary)
                                                    .lineLimit(2)
                                                Text(match.watchedAt.bfFormatted(style: .relative))
                                                    .font(.system(size: 11))
                                                    .foregroundStyle(Color.bfGrayText)
                                            }
                                            Spacer()
                                            if let h = match.homeScore, let a = match.awayScore {
                                                Text("\(h)–\(a)")
                                                    .font(.system(size: 14, weight: .bold))
                                                    .foregroundStyle(Color.bfPrimaryGreen)
                                                    .monospacedDigit()
                                            }
                                        }
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 10)
                                        .background(Color.bfBackground.opacity(0.6))
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                        .padding(.bottom, 110)
                    }
                }
            }
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Color.bfBackground.opacity(0.95), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .preferredColorScheme(.dark)
        }
        .onAppear { viewModel.loadStats() }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.bfPrimaryGreen, Color.bfDarkGreen],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 46, height: 46)
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(.white)
            }
            Text(value)
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(Color.bfTextPrimary)
                .monospacedDigit()
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Color.bfGrayText)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .background(Color.bfBackgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.bfPrimaryGreen.opacity(0.25), lineWidth: 1)
        )
    }
}

struct StatSectionCard<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.bfPrimaryGreen)
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color.bfTextPrimary)
            }
            VStack(spacing: 6) { content() }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.bfBackgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
    }
}

struct StatRowItem: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color.bfTextPrimary)
                .lineLimit(1)
            Spacer()
            Text(value)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Color.bfPrimaryGreen)
                .monospacedDigit()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(Color.bfBackground.opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
    }
}
