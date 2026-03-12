import SwiftUI

struct NewsCardView: View {
    let article: NewsArticle

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(article.title)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Color.bfTextPrimary)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.leading)

            if let description = article.description, !description.isEmpty {
                Text(description)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(Color.bfGrayText)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)
            }

            if let source = article.source {
                HStack(spacing: 4) {
                    Image(systemName: "newspaper.fill")
                        .font(.system(size: 11))
                    Text(source)
                        .font(.system(size: 11, weight: .medium))
                }
                .foregroundStyle(Color.bfPrimaryGreen)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.bfBackgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
