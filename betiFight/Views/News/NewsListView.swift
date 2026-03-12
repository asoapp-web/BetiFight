import SwiftUI

struct NewsListView: View {
    @State private var viewModel = NewsListViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                CustomBackground()

                Group {
                    if viewModel.isLoading && viewModel.articles.isEmpty {
                        ProgressView()
                            .tint(Color.bfPrimaryGreen)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else if viewModel.articles.isEmpty {
                        EmptyStateView(
                            icon: "newspaper",
                            title: "No News",
                            message: "Unable to load news articles.",
                            buttonTitle: "Refresh",
                            action: { Task { await viewModel.refresh() } }
                        )
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        ScrollView(.vertical, showsIndicators: false) {
                            LazyVStack(spacing: 14) {
                                ForEach(viewModel.articles) { article in
                                    NavigationLink(destination: NewsDetailView(article: article)) {
                                        NewsCardView(article: article)
                                    }
                                    .buttonStyle(.plain)
                                }
                                if viewModel.isLoadingMore {
                                    ProgressView()
                                        .tint(Color.bfPrimaryGreen)
                                        .padding(.vertical, 20)
                                } else if viewModel.hasMoreContent {
                                    ProgressView()
                                        .tint(Color.bfPrimaryGreen)
                                        .padding(.vertical, 20)
                                        .onAppear { Task { await viewModel.loadMore() } }
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 12)
                            .padding(.bottom, 110)
                        }
                        .refreshable { await viewModel.refresh() }
                    }
                }
            }
            .navigationTitle("News")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Color.bfBackground.opacity(0.95), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .preferredColorScheme(.dark)
        }
        .task { await viewModel.loadNews() }
    }
}
