import SwiftUI

struct BetiFightMatchDetailView: View {
    let match: BetiFightMatch
    @Binding var path: [HomeRoute]
    @State private var viewModel: BetiFightMatchDetailViewModel
    @Environment(\.dismiss) private var dismiss

    init(match: BetiFightMatch, path: Binding<[HomeRoute]>) {
        self.match = match
        _path = path
        _viewModel = State(initialValue: BetiFightMatchDetailViewModel(match: match))
    }

    var body: some View {
        ZStack {
            CustomBackground()

            if let match = viewModel.match {
                ScrollView(.vertical, showsIndicators: true) {
                    VStack(spacing: 24) {
                        VStack(spacing: 16) {
                            Text(match.leagueName)
                                .bfAdaptiveFont(size: 13, weight: .regular, textStyle: .caption)
                                .foregroundStyle(Color.bfGrayText)
                            HStack(spacing: 20) {
                                VStack(spacing: 12) {
                                    Text(match.homeTeamName)
                                        .bfAdaptiveFont(size: 18, weight: .medium, textStyle: .headline)
                                        .foregroundStyle(Color.bfTextPrimary)
                                        .multilineTextAlignment(.center)
                                        .lineLimit(2)
                                    Text("\(match.homeScore ?? 0)")
                                        .bfAdaptiveFont(size: 32, weight: .bold, textStyle: .title)
                                        .foregroundStyle(Color.bfTextPrimary)
                                        .monospacedDigit()
                                }
                                .frame(maxWidth: .infinity)
                                Text("VS")
                                    .bfAdaptiveFont(size: 14, weight: .regular, textStyle: .body)
                                    .foregroundStyle(Color.bfGrayText)
                                VStack(spacing: 12) {
                                    Text(match.awayTeamName)
                                        .bfAdaptiveFont(size: 18, weight: .medium, textStyle: .headline)
                                        .foregroundStyle(Color.bfTextPrimary)
                                        .multilineTextAlignment(.center)
                                        .lineLimit(2)
                                    Text("\(match.awayScore ?? 0)")
                                        .bfAdaptiveFont(size: 32, weight: .bold, textStyle: .title)
                                        .foregroundStyle(Color.bfTextPrimary)
                                        .monospacedDigit()
                                }
                                .frame(maxWidth: .infinity)
                            }
                            if match.isLive, let time = match.time {
                                Text(time)
                                    .bfAdaptiveFont(size: 16, weight: .regular, textStyle: .body)
                                    .foregroundStyle(Color.bfError)
                            }
                            Text(match.date.bfFormatted(style: .dateTime))
                                .bfAdaptiveFont(size: 13, weight: .regular, textStyle: .caption)
                                .foregroundStyle(Color.bfGrayText)
                        }
                        .frame(maxWidth: .infinity)
                        .bfCardStyle()

                        if let homeQ1 = match.homeQ1, let homeQ2 = match.homeQ2, let homeQ3 = match.homeQ3, let homeQ4 = match.homeQ4,
                           let awayQ1 = match.awayQ1, let awayQ2 = match.awayQ2, let awayQ3 = match.awayQ3, let awayQ4 = match.awayQ4 {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Quarter Scores")
                                    .bfAdaptiveFont(size: 20, weight: .medium, textStyle: .headline)
                                    .foregroundStyle(Color.bfTextPrimary)
                                BetiFightQuarterScoreRow(quarter: "Q1", home: homeQ1, away: awayQ1)
                                BetiFightQuarterScoreRow(quarter: "Q2", home: homeQ2, away: awayQ2)
                                BetiFightQuarterScoreRow(quarter: "Q3", home: homeQ3, away: awayQ3)
                                BetiFightQuarterScoreRow(quarter: "Q4", home: homeQ4, away: awayQ4)
                            }
                            .bfCardStyle()
                        }

                        VStack(spacing: 12) {
                            CustomButton(
                                title: viewModel.isWatched() ? "Watched" : "Mark as Watched",
                                action: { viewModel.toggleWatched() },
                                icon: viewModel.isWatched() ? "checkmark.circle.fill" : "circle"
                            )
                            .id("watched-\(viewModel.stateVersion)")
                            Button {
                                viewModel.toggleMatchFavorite()
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: viewModel.isMatchFavorite() ? "star.fill" : "star")
                                        .foregroundStyle(viewModel.isMatchFavorite() ? Color.bfWarning : Color.bfGrayText)
                                    Text(viewModel.isMatchFavorite() ? "In Favorites" : "Add to Favorites")
                                        .font(.system(size: 15, weight: .medium))
                                        .foregroundStyle(Color.bfTextPrimary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.bfBackgroundCard)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                            .buttonStyle(.plain)
                            .id("match-fav-\(viewModel.stateVersion)")
                            HStack(spacing: 12) {
                                NavigationLink(value: HomeRoute.team(teamId: match.homeTeamId)) {
                                    Text(match.homeTeamName)
                                        .font(.system(size: 14, weight: .medium))
                                        .frame(maxWidth: .infinity)
                                        .foregroundStyle(Color.bfTextPrimary)
                                        .padding(.vertical, 12)
                                        .background(Color.bfBackgroundCard)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }
                                .buttonStyle(.plain)
                                NavigationLink(value: HomeRoute.team(teamId: match.awayTeamId)) {
                                    Text(match.awayTeamName)
                                        .font(.system(size: 14, weight: .medium))
                                        .frame(maxWidth: .infinity)
                                        .foregroundStyle(Color.bfTextPrimary)
                                        .padding(.vertical, 12)
                                        .background(Color.bfBackgroundCard)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 16)
                }
                .scrollIndicators(.visible)
            }
        }
        .navigationTitle("Match Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.bfBackground.opacity(0.9), for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }
}

struct BetiFightQuarterScoreRow: View {
    let quarter: String
    let home: Int
    let away: Int

    var body: some View {
        HStack {
            Text(quarter)
                .bfAdaptiveFont(size: 16, weight: .regular, textStyle: .body)
                .foregroundStyle(Color.bfGrayText)
                .frame(width: 40, alignment: .leading)
            Spacer()
            Text("\(home)")
                .bfAdaptiveFont(size: 16, weight: .regular, textStyle: .body)
                .foregroundStyle(Color.bfTextPrimary)
                .monospacedDigit()
            Text("\(away)")
                .bfAdaptiveFont(size: 16, weight: .regular, textStyle: .body)
                .foregroundStyle(Color.bfTextPrimary)
                .monospacedDigit()
                .frame(width: 50, alignment: .trailing)
        }
    }
}
