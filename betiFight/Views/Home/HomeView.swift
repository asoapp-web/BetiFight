import SwiftUI

enum HomeRoute: Hashable {
    case match(BetiFightMatch)
    case team(teamId: String)
}

struct HomeView: View {
    @State private var viewModel = MatchesListViewModel.shared
    @State private var selectedSegment = 0
    @State private var path: [HomeRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                CustomBackground()

                VStack(spacing: 0) {
                    BetiFightSegmentedControl(
                        items: ["Matches", "Teams", "Favorites"],
                        selected: $selectedSegment
                    )
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 10)

                    switch selectedSegment {
                    case 0:
                        MatchesTabView(viewModel: viewModel, path: $path)
                    case 1:
                        TeamsListContent(path: $path)
                    default:
                        FavoritesListContent(path: $path)
                    }
                }
            }
            .navigationTitle("Home")
            .navigationDestination(for: HomeRoute.self) { route in
                switch route {
                case .match(let match):
                    BetiFightMatchDetailView(match: match, path: $path)
                case .team(let teamId):
                    TeamDetailView(teamId: teamId)
                }
            }
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Color.bfBackground.opacity(0.9), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .preferredColorScheme(.dark)
        }
        .task { await viewModel.loadMatches() }
    }
}

struct MatchesTabView: View {
    @State var viewModel: MatchesListViewModel
    @Binding var path: [HomeRoute]
    @State private var bfShowDatePicker = false

    var body: some View {
        VStack(spacing: 0) {
            matchFilterBar

            if viewModel.isLoading && viewModel.matches.isEmpty {
                Spacer()
                ProgressView().tint(Color.bfPrimaryGreen)
                Spacer()
            } else if viewModel.matches.isEmpty {
                ScrollView(.vertical, showsIndicators: false) {
                    EmptyStateView(
                        icon: "sportscourt",
                        title: viewModel.errorMessage != nil ? "Could Not Load Matches" : "No Matches",
                        message: viewModel.errorMessage ?? "No matches scheduled at this time. Pull to refresh.",
                        buttonTitle: "Refresh",
                        action: { Task { await viewModel.refresh() } }
                    )
                }
                .refreshable { await viewModel.refresh() }
            } else {
                ScrollView(.vertical, showsIndicators: true) {
                    LazyVStack(spacing: 12) {
                        if viewModel.bfFilteredMatches.isEmpty {
                            VStack(spacing: 8) {
                                Image(systemName: viewModel.bfMatchFilter == .live ? "livephoto.slash" : "calendar.badge.exclamationmark")
                                    .font(.system(size: 40))
                                    .foregroundStyle(Color.bfGrayText.opacity(0.7))
                                Text(viewModel.bfMatchFilter == .live
                                    ? "No live matches right now"
                                    : "No matches for \(viewModel.bfFilterTitle)")
                                    .font(.system(size: 15))
                                    .foregroundStyle(Color.bfGrayText)
                                if viewModel.bfMatchFilter == .live {
                                    Text("Matches in progress will appear here")
                                        .font(.system(size: 13))
                                        .foregroundStyle(Color.bfGrayText.opacity(0.8))
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 40)
                        } else {
                            ForEach(viewModel.bfFilteredMatches) { m in matchLink(m) }
                        }
                    }
                    .id(viewModel.stateVersion)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 100)
                }
                .refreshable { await viewModel.refresh() }
            }
        }
        .sheet(isPresented: $bfShowDatePicker) {
            bfDatePickerSheet
        }
        .onAppear {
            BetiFightLogger.matches("Filter: \(viewModel.bfFilterTitle), showing \(viewModel.bfFilteredMatches.count) matches")
        }
        .onChange(of: viewModel.bfMatchFilter) { _, _ in
            BetiFightLogger.matches("Filter changed to: \(viewModel.bfFilterTitle), filtered count: \(viewModel.bfFilteredMatches.count)")
        }
        .onChange(of: viewModel.bfCustomFilterDate) { _, _ in
            if viewModel.bfMatchFilter == .custom {
                BetiFightLogger.matches("Custom date: \(viewModel.bfFilterTitle), filtered count: \(viewModel.bfFilteredMatches.count)")
            }
        }
    }

    private var matchFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach([MatchDateFilter.live, .today, .yesterday], id: \.rawValue) { filter in
                    Button {
                        viewModel.bfMatchFilter = filter
                        BetiFightHapticManager.shared.selection()
                    } label: {
                        Text(filter.shortTitle)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(viewModel.bfMatchFilter == filter ? .white : Color.bfGrayText)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(
                                viewModel.bfMatchFilter == filter
                                    ? Color.bfPrimaryGreen
                                    : Color.bfBackgroundCard
                            )
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
                Button {
                    bfShowDatePicker = true
                } label: {
                    HStack(spacing: 4) {
                        Text(viewModel.bfMatchFilter == .custom ? viewModel.bfFilterTitle : "Date")
                            .font(.system(size: 13, weight: .medium))
                            .lineLimit(1)
                        Image(systemName: "calendar")
                            .font(.system(size: 12))
                    }
                    .foregroundStyle(viewModel.bfMatchFilter == .custom ? .white : Color.bfGrayText)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(
                        viewModel.bfMatchFilter == .custom
                            ? Color.bfPrimaryGreen
                            : Color.bfBackgroundCard
                    )
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
        .background(Color.bfBackground.opacity(0.5))
    }

    private var bfDatePickerSheet: some View {
        NavigationStack {
            VStack(spacing: 20) {
                DatePicker(
                    "Choose date",
                    selection: Binding(
                        get: { viewModel.bfCustomFilterDate },
                        set: { viewModel.bfCustomFilterDate = $0 }
                    ),
                    in: Date().addingTimeInterval(-60*60*24*365) ... Date().addingTimeInterval(60*60*24*365),
                    displayedComponents: .date
                )
                .datePickerStyle(.graphical)
                .tint(Color.bfPrimaryGreen)
                Spacer()
            }
            .padding(20)
            .background(Color.bfBackground)
            .navigationTitle("Select date")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        viewModel.bfMatchFilter = .custom
                        bfShowDatePicker = false
                    }
                    .foregroundStyle(Color.bfPrimaryGreen)
                }
            }
            .preferredColorScheme(.dark)
        }
    }

    @ViewBuilder
    private func matchLink(_ match: BetiFightMatch) -> some View {
        NavigationLink(value: HomeRoute.match(match)) {
            BetiFightMatchCardView(
                match: match,
                isWatched: viewModel.isWatched(matchId: match.id),
                isHomeFavorite: viewModel.isFavorite(teamId: match.homeTeamId),
                isAwayFavorite: viewModel.isFavorite(teamId: match.awayTeamId),
                onWatched: { viewModel.toggleWatched(match) },
                onHomeFavorite: { viewModel.toggleFavorite(teamId: match.homeTeamId) },
                onAwayFavorite: { viewModel.toggleFavorite(teamId: match.awayTeamId) }
            )
        }
        .buttonStyle(.plain)
    }
}

struct TeamsListContent: View {
    @State private var viewModel = TeamsListViewModel.shared
    @Binding var path: [HomeRoute]
    var body: some View {
        TeamsListBody(viewModel: viewModel, path: $path)
            .task { await viewModel.loadTeams() }
    }
}

struct FavoritesListContent: View {
    @State private var refreshId = 0
    @Binding var path: [HomeRoute]
    private var favoriteTeams: [(id: String, name: String)] {
        BetiFightFavoritesStore.shared.favorites
            .filter { $0.kind == .team }
            .map { (id: $0.itemId, name: $0.displayName) }
    }
    private var favoriteMatches: [BetiFightMatch] {
        BetiFightFavoritesStore.shared.favorites
            .compactMap { $0.decodedMatch() }
    }
    var body: some View {
        ZStack {
            CustomBackground()
            if favoriteTeams.isEmpty && favoriteMatches.isEmpty {
                EmptyStateView(
                    icon: "star",
                    title: "No Favorites",
                    message: "Add teams from the Teams tab or add matches from match details.",
                    buttonTitle: nil,
                    action: nil
                )
            } else {
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 10) {
                        if !favoriteMatches.isEmpty {
                            BetiFightSectionLabel(title: "Matches", icon: "sportscourt", color: Color.bfPrimaryGreen)
                            ForEach(favoriteMatches) { match in
                                Button {
                                    path.append(HomeRoute.match(match))
                                } label: {
                                    HStack(spacing: 12) {
                                        Image(systemName: "star.fill")
                                            .font(.system(size: 16))
                                            .foregroundStyle(Color.bfWarning)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text("\(match.homeTeamName) vs \(match.awayTeamName)")
                                                .font(.system(size: 16, weight: .medium))
                                                .foregroundStyle(Color.bfTextPrimary)
                                            Text(match.date.bfFormatted(style: .dateTime))
                                                .font(.system(size: 12))
                                                .foregroundStyle(Color.bfGrayText)
                                        }
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 13, weight: .semibold))
                                            .foregroundStyle(Color.bfGrayText)
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 14)
                                    .background(Color.bfBackgroundCard)
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        if !favoriteTeams.isEmpty {
                            BetiFightSectionLabel(title: "Teams", icon: "person.3.fill", color: Color.bfPrimaryGreen)
                            ForEach(favoriteTeams, id: \.id) { item in
                                NavigationLink(value: HomeRoute.team(teamId: item.id)) {
                                    HStack(spacing: 12) {
                                        Image(systemName: "star.fill")
                                            .font(.system(size: 16))
                                            .foregroundStyle(Color.bfWarning)
                                        Text(item.name)
                                            .font(.system(size: 16, weight: .medium))
                                            .foregroundStyle(Color.bfTextPrimary)
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 13, weight: .semibold))
                                            .foregroundStyle(Color.bfGrayText)
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 14)
                                    .background(Color.bfBackgroundCard)
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 100)
                }
                .id(refreshId)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .betiFightFavoritesDidChange)) { _ in
            refreshId += 1
        }
    }
}
