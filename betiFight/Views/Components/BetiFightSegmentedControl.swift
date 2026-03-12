import SwiftUI

struct BetiFightSegmentedControl: View {
    let items: [String]
    @Binding var selected: Int
    @Namespace private var ns

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<items.count, id: \.self) { i in
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) { selected = i }
                    BetiFightHapticManager.shared.selection()
                } label: {
                    ZStack {
                        if selected == i {
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.bfPrimaryGreen, Color.bfDarkGreen],
                                        startPoint: .leading, endPoint: .trailing
                                    )
                                )
                                .matchedGeometryEffect(id: "seg", in: ns)
                        }
                        Text(items[i])
                            .font(.system(size: 13, weight: selected == i ? .semibold : .medium))
                            .foregroundStyle(selected == i ? .white : Color.bfGrayText)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .padding(.vertical, 6)
                            .padding(.horizontal, 6)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3)
        .background(Color.bfBackgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
