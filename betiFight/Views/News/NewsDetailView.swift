import SwiftUI
import SafariServices

struct NewsDetailView: View {
    let article: NewsArticle
    @State private var showSafari = false

    var body: some View {
        ZStack {
            CustomBackground()

            ScrollView(.vertical, showsIndicators: true) {
                VStack(alignment: .leading, spacing: 24) {
                    if let imageURL = article.imageURL, let url = URL(string: imageURL) {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .empty:
                                Rectangle()
                                    .fill(Color.bfBackgroundCard)
                                    .frame(height: 300)
                                    .overlay { ProgressView().tint(Color.bfPrimaryGreen) }
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(height: 300)
                                    .clipped()
                            case .failure:
                                Rectangle()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color.bfPrimaryGreen.opacity(0.3), Color.bfDarkGreen.opacity(0.2)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(height: 300)
                                    .overlay {
                                        Image(systemName: "photo")
                                            .font(.system(size: 40))
                                            .foregroundStyle(Color.bfGrayText)
                                    }
                            @unknown default:
                                EmptyView()
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text(article.title)
                            .bfAdaptiveFont(size: 28, weight: .bold, textStyle: .title)
                            .foregroundStyle(Color.bfTextPrimary)
                            .fixedSize(horizontal: false, vertical: true)

                        if let source = article.source {
                            HStack(spacing: 6) {
                                Image(systemName: "newspaper.fill")
                                    .font(.system(size: 13))
                                Text(source)
                                    .bfAdaptiveFont(size: 14, weight: .medium, textStyle: .body)
                            }
                            .foregroundStyle(Color.bfPrimaryGreen)
                        }

                        if let description = article.description {
                            Text(description)
                                .bfAdaptiveFont(size: 16, weight: .regular, textStyle: .body)
                                .foregroundStyle(Color.bfTextPrimary)
                                .lineSpacing(4)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        if let content = article.content {
                            Text(content)
                                .bfAdaptiveFont(size: 16, weight: .regular, textStyle: .body)
                                .foregroundStyle(Color.bfTextPrimary)
                                .lineSpacing(4)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .bfCardStyle()

                    CustomButton(
                        title: "Read Full Article",
                        action: { showSafari = true }
                    )
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
            }
            .scrollIndicators(.visible)
        }
        .navigationTitle("Article")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.bfBackground.opacity(0.9), for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showSafari) {
            if let url = URL(string: article.url) {
                SafariView(url: url)
            }
        }
    }
}

struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}
