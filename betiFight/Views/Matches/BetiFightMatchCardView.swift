import SwiftUI

struct BetiFightMatchCardView: View {
    let match: BetiFightMatch
    let isWatched: Bool
    let isHomeFavorite: Bool
    let isAwayFavorite: Bool
    let onWatched: () -> Void
    let onHomeFavorite: () -> Void
    let onAwayFavorite: () -> Void

    var body: some View {
        ZStack {
            VStack(spacing: 16) {
                HStack {
                    Text(match.leagueName)
                        .bfAdaptiveFont(size: 13, weight: .regular, textStyle: .caption)
                        .foregroundStyle(Color.bfGrayText)
                    Spacer()
                    if match.isLive {
                        HStack(spacing: 4) {
                            Circle()
                                .fill(Color.bfError)
                                .frame(width: 8, height: 8)
                            Text("LIVE")
                                .bfAdaptiveFont(size: 13, weight: .regular, textStyle: .caption)
                                .foregroundStyle(Color.bfError)
                        }
                    }
                }
                HStack(spacing: 20) {
                    teamColumn(name: match.homeTeamName, logoURL: match.homeTeamLogoURL, score: match.homeScore, date: match.date, isFavorite: isHomeFavorite, onFavorite: onHomeFavorite)
                    Text("VS")
                        .bfAdaptiveFont(size: 13, weight: .regular, textStyle: .caption)
                        .foregroundStyle(Color.bfGrayText)
                    teamColumn(name: match.awayTeamName, logoURL: match.awayTeamLogoURL, score: match.awayScore, date: match.date, isFavorite: isAwayFavorite, onFavorite: onAwayFavorite)
                }
                if match.isLive, let time = match.time {
                    Text(time)
                        .bfAdaptiveFont(size: 13, weight: .regular, textStyle: .caption)
                        .foregroundStyle(Color.bfError)
                }
                HStack {
                    Text(match.date.bfFormatted(style: .matchDate))
                        .bfAdaptiveFont(size: 13, weight: .regular, textStyle: .caption)
                        .foregroundStyle(Color.bfGrayText)
                    Spacer()
                    Button(action: onWatched) {
                        Image(systemName: isWatched ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(isWatched ? Color.bfSuccess : Color.bfGrayText)
                    }
                }
            }
            .padding()
        }
        .background(Color.bfBackgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(match.isLive ? Color.bfError.opacity(0.5) : Color.clear, lineWidth: 2)
        )
    }

    @ViewBuilder
    private func teamColumn(name: String, logoURL: String?, score: Int?, date: Date, isFavorite: Bool, onFavorite: @escaping () -> Void) -> some View {
        VStack(spacing: 8) {
            HStack(spacing: 4) {
                Text(name)
                    .bfAdaptiveFont(size: 16, weight: .regular, textStyle: .body)
                    .foregroundStyle(Color.bfTextPrimary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                Button(action: onFavorite) {
                    Image(systemName: isFavorite ? "star.fill" : "star")
                        .font(.system(size: 12))
                        .foregroundStyle(isFavorite ? Color.bfWarning : Color.bfGrayText.opacity(0.5))
                }
                .buttonStyle(.plain)
            }
            if let logoURL = logoURL, let url = URL(string: logoURL) {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image.resizable().aspectRatio(contentMode: .fit)
                    } else {
                        Circle()
                            .fill(Color.bfPrimaryGreen.opacity(0.2))
                            .frame(width: 50, height: 50)
                    }
                }
                .frame(width: 50, height: 50)
            } else {
                Circle()
                    .fill(Color.bfPrimaryGreen.opacity(0.2))
                    .frame(width: 50, height: 50)
            }
            if let score = score {
                Text("\(score)")
                    .bfAdaptiveFont(size: 32, weight: .bold, textStyle: .title)
                    .foregroundStyle(Color.bfTextPrimary)
                    .monospacedDigit()
            } else {
                Text(date.bfFormatted(style: .time))
                    .bfAdaptiveFont(size: 13, weight: .regular, textStyle: .caption)
                    .foregroundStyle(Color.bfGrayText)
                    .monospacedDigit()
            }
        }
    }
}
