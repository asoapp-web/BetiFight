import SwiftUI

struct TeamDetailView: View {
    let teamId: String
    @State private var viewModel = TeamDetailViewModel()
    @State private var hasStartedLoad = false

    private var team: Team? { viewModel.team?.toTeam() }

    var body: some View {
        ZStack {
            CustomBackground()

            if (!hasStartedLoad || viewModel.isLoading) && team == nil {
                ProgressView().tint(Color.bfPrimaryGreen)
            } else if let t = team {
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 16) {
                        teamHeader(t)
                        infoSection(t)
                        rosterSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 110)
                }
            } else {
                EmptyStateView(
                    icon: "person.3",
                    title: "Team not found",
                    message: "Unable to load team information.",
                    buttonTitle: nil,
                    action: nil
                )
            }
        }
        .navigationTitle(team?.name ?? "Team")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.bfBackground.opacity(0.95), for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .preferredColorScheme(.dark)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { viewModel.toggleFavorite() } label: {
                    Image(systemName: viewModel.isFavorite() ? "star.fill" : "star")
                        .foregroundStyle(viewModel.isFavorite() ? Color.bfWarning : Color.bfGrayText)
                }
                .id("fav-\(viewModel.stateVersion)")
            }
        }
        .task {
            try? await Task.sleep(for: .milliseconds(100))
            hasStartedLoad = true
            await viewModel.loadTeam(id: teamId)
        }
    }

    @ViewBuilder
    private func teamHeader(_ t: Team) -> some View {
        VStack(spacing: 16) {
            if let logoURL = t.logoURL, let url = URL(string: logoURL) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 100, height: 100)
                    case .failure, .empty:
                        teamAbbrevCircle(t)
                    @unknown default:
                        teamAbbrevCircle(t)
                    }
                }
                .frame(width: 100, height: 100)
            } else {
                teamAbbrevCircle(t)
            }
            VStack(spacing: 6) {
                Text(t.fullName)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Color.bfTextPrimary)
                    .multilineTextAlignment(.center)
                if let city = t.city {
                    HStack(spacing: 4) {
                        Image(systemName: "mappin.circle.fill")
                            .font(.system(size: 12))
                            .foregroundStyle(Color.bfGrayText)
                        Text(city)
                            .font(.system(size: 13))
                            .foregroundStyle(Color.bfGrayText)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(Color.bfBackgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(abbrevColor(t).opacity(0.25), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func teamAbbrevCircle(_ t: Team) -> some View {
        ZStack {
            Circle()
                .fill(abbrevColor(t).opacity(0.15))
                .frame(width: 100, height: 100)
            Text(t.abbreviation ?? String(t.name.prefix(3)).uppercased())
                .font(.system(size: 32, weight: .black, design: .rounded))
                .foregroundStyle(abbrevColor(t))
        }
    }

    @ViewBuilder
    private func infoSection(_ t: Team) -> some View {
        VStack(spacing: 0) {
            if let conf = t.conference {
                DetailInfoRow(label: "Conference", value: conf, icon: "globe.americas.fill")
                SettingsDivider()
            }
            if let div = t.division {
                DetailInfoRow(label: "Division", value: div, icon: "rectangle.3.group.fill")
                SettingsDivider()
            }
            if let abbr = t.abbreviation {
                DetailInfoRow(label: "Abbreviation", value: abbr, icon: "textformat.abc")
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.bfBackgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    @ViewBuilder
    private var rosterSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "person.2.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.bfPrimaryGreen)
                Text("Roster")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color.bfTextPrimary)
            }
            if viewModel.players.isEmpty {
                HStack {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "person.crop.circle.badge.questionmark")
                            .font(.system(size: 28))
                            .foregroundStyle(Color.bfGrayText.opacity(0.6))
                        Text("Roster data unavailable")
                            .font(.system(size: 13))
                            .foregroundStyle(Color.bfGrayText)
                    }
                    Spacer()
                }
                .padding(.vertical, 24)
                .background(Color.bfBackgroundCard)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(viewModel.players.enumerated()), id: \.element.id) { i, player in
                        PlayerRow(player: player)
                        if i < viewModel.players.count - 1 {
                            SettingsDivider().padding(.leading, 16)
                        }
                    }
                }
                .background(Color.bfBackgroundCard)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
    }

    private func abbrevColor(_ t: Team) -> Color {
        switch t.abbreviation {
        case "BOS": return Color(red: 0.0,  green: 0.52, blue: 0.35)
        case "BKN": return Color(red: 0.6,  green: 0.6,  blue: 0.6)
        case "NYK": return Color(red: 0.0,  green: 0.42, blue: 0.72)
        case "PHI": return Color(red: 0.0,  green: 0.36, blue: 0.72)
        case "TOR": return Color(red: 0.78, green: 0.04, blue: 0.18)
        case "CHI": return Color(red: 0.80, green: 0.09, blue: 0.18)
        case "CLE": return Color(red: 0.52, green: 0.11, blue: 0.18)
        case "DET": return Color(red: 0.80, green: 0.09, blue: 0.22)
        case "IND": return Color(red: 0.0,  green: 0.28, blue: 0.57)
        case "MIL": return Color(red: 0.0,  green: 0.40, blue: 0.20)
        case "ATL": return Color(red: 0.88, green: 0.12, blue: 0.27)
        case "CHA": return Color(red: 0.5,  green: 0.26, blue: 0.6)
        case "MIA": return Color(red: 0.86, green: 0.14, blue: 0.22)
        case "ORL": return Color(red: 0.0,  green: 0.46, blue: 0.74)
        case "WAS": return Color(red: 0.74, green: 0.05, blue: 0.17)
        case "DEN": return Color(red: 0.93, green: 0.49, blue: 0.08)
        case "MIN": return Color(red: 0.12, green: 0.27, blue: 0.5)
        case "OKC": return Color(red: 0.0,  green: 0.51, blue: 0.73)
        case "POR": return Color(red: 0.78, green: 0.05, blue: 0.12)
        case "UTA": return Color(red: 0.0,  green: 0.26, blue: 0.47)
        case "GSW": return Color(red: 0.97, green: 0.69, blue: 0.0)
        case "LAC": return Color(red: 0.80, green: 0.08, blue: 0.22)
        case "LAL": return Color(red: 0.54, green: 0.36, blue: 0.80)
        case "PHX": return Color(red: 0.85, green: 0.28, blue: 0.10)
        case "SAC": return Color(red: 0.35, green: 0.14, blue: 0.57)
        case "DAL": return Color(red: 0.0,  green: 0.52, blue: 0.82)
        case "HOU": return Color(red: 0.80, green: 0.09, blue: 0.20)
        case "MEM": return Color(red: 0.37, green: 0.58, blue: 0.72)
        case "NOP": return Color(red: 0.0,  green: 0.28, blue: 0.49)
        case "SAS": return Color(red: 0.55, green: 0.55, blue: 0.55)
        default:    return Color.bfPrimaryGreen
        }
    }
}

struct DetailInfoRow: View {
    let label: String
    let value: String
    let icon: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundStyle(Color.bfPrimaryGreen)
                .frame(width: 22)
            Text(label)
                .font(.system(size: 14))
                .foregroundStyle(Color.bfGrayText)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color.bfTextPrimary)
        }
        .padding(.vertical, 12)
    }
}

struct PlayerRow: View {
    let player: BetiFightPlayer

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.bfPrimaryGreen.opacity(0.12))
                    .frame(width: 38, height: 38)
                Image(systemName: "person.fill")
                    .font(.system(size: 16))
                    .foregroundStyle(Color.bfPrimaryGreen.opacity(0.7))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(player.fullName)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.bfTextPrimary)
                    .lineLimit(1)
                Text(player.position)
                    .font(.system(size: 12))
                    .foregroundStyle(Color.bfGrayText)
            }
            Spacer()
            if let height = player.height {
                Text(height)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color.bfGrayText)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }
}
