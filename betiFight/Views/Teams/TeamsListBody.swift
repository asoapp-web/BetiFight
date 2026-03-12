import SwiftUI

struct TeamsListBody: View {
    @Bindable var viewModel: TeamsListViewModel
    var path: Binding<[HomeRoute]>? = nil

    var body: some View {
        ZStack {
            CustomBackground()
            VStack(spacing: 0) {
                VStack(spacing: 12) {
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 15))
                            .foregroundStyle(Color.bfGrayText)
                        TextField("Search teams...", text: $viewModel.searchText)
                            .font(.system(size: 15))
                            .foregroundStyle(Color.bfTextPrimary)
                            .tint(Color.bfPrimaryGreen)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)
                    .background(Color.bfBackgroundCard)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .padding(.horizontal, 20)
                }
                .padding(.top, 8)
                .padding(.bottom, 10)
                if viewModel.isLoading && viewModel.teams.isEmpty {
                    VStack { Spacer(); ProgressView().tint(Color.bfPrimaryGreen); Spacer() }
                } else if viewModel.teamsByDivision.isEmpty {
                    EmptyStateView(
                        icon: viewModel.errorMessage != nil ? "exclamationmark.triangle" : "magnifyingglass",
                        title: viewModel.errorMessage != nil ? "Could Not Load Teams" : "No Results",
                        message: viewModel.errorMessage ?? "No teams match your search.",
                        buttonTitle: viewModel.errorMessage != nil ? "Retry" : nil,
                        action: viewModel.errorMessage != nil ? { Task { await viewModel.loadTeams() } } : nil
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView(.vertical, showsIndicators: false) {
                        LazyVStack(spacing: 20) {
                            ForEach(viewModel.teamsByDivision, id: \.division) { group in
                                VStack(alignment: .leading, spacing: 10) {
                                    HStack(spacing: 6) {
                                        Text(group.division.uppercased())
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundStyle(Color.bfPrimaryGreen)
                                            .tracking(1.2)
                                        Rectangle()
                                            .fill(Color.bfPrimaryGreen.opacity(0.3))
                                            .frame(height: 1)
                                    }
                                    .padding(.horizontal, 20)
                                    VStack(spacing: 8) {
                                        ForEach(group.teams) { team in
                                            if let path = path {
                                                NavigationLink(value: HomeRoute.team(teamId: team.id)) {
                                                    TeamCard(team: team, isFavorite: viewModel.isFavorite(teamId: team.id), onFavorite: { viewModel.toggleFavorite(team: team) })
                                                }
                                                .buttonStyle(.plain)
                                            } else {
                                                NavigationLink(value: team.id) {
                                                    TeamCard(team: team, isFavorite: viewModel.isFavorite(teamId: team.id), onFavorite: { viewModel.toggleFavorite(team: team) })
                                                }
                                                .buttonStyle(.plain)
                                            }
                                        }
                                    }
                                    .padding(.horizontal, 20)
                                }
                            }
                        }
                        .id(viewModel.favoritesVersion)
                        .padding(.top, 4)
                        .padding(.bottom, 110)
                    }
                }
            }
        }
    }
}

struct TeamCard: View {
    let team: Team
    let isFavorite: Bool
    let onFavorite: () -> Void

    private var teamColor: Color {
        switch team.abbreviation {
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

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [teamColor.opacity(0.3), teamColor.opacity(0.15)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 48, height: 48)
                if let urlString = team.logoURL, let url = URL(string: urlString) {
                    AsyncImage(url: url) { phase in
                        if let img = phase.image {
                            img.resizable().aspectRatio(contentMode: .fit)
                        } else {
                            Text(team.abbreviation ?? String(team.name.prefix(3)).uppercased())
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundStyle(teamColor)
                        }
                    }
                    .frame(width: 48, height: 48)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                } else {
                    Text(team.abbreviation ?? String(team.name.prefix(3)).uppercased())
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(teamColor)
                }
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(team.fullName)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color.bfTextPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                HStack(spacing: 4) {
                    if let city = team.city {
                        Text(city)
                            .font(.system(size: 12))
                            .foregroundStyle(Color.bfGrayText)
                    }
                    if let conf = team.conference {
                        Text("·")
                            .font(.system(size: 12))
                            .foregroundStyle(Color.bfGrayText.opacity(0.5))
                        Text(conf)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(conf == "East" ? Color(red: 0.3, green: 0.6, blue: 1.0) : Color.bfPrimaryGreen)
                    }
                }
            }
            Spacer()
            VStack(spacing: 2) {
                Button(action: onFavorite) {
                    Image(systemName: isFavorite ? "star.fill" : "star")
                        .font(.system(size: 18))
                        .foregroundStyle(isFavorite ? Color.bfWarning : Color.bfGrayText.opacity(0.6))
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(isFavorite ? Color.bfWarning.opacity(0.2) : Color.clear))
                }
                .buttonStyle(.plain)
                if isFavorite {
                    Text("In Favorites")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(Color.bfWarning)
                        .lineLimit(1)
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color.bfBackgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(isFavorite ? Color.bfWarning.opacity(0.3) : Color.white.opacity(0.05), lineWidth: 1)
        )
    }
}
