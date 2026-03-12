import SwiftUI

struct CustomButton: View {
    let title: String
    let action: () -> Void
    var style: BetiFightButtonStyle = .primary
    var icon: String? = nil

    enum BetiFightButtonStyle {
        case primary
        case secondary
        case destructive
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 15, weight: .medium))
                }
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(backgroundColor)
            .foregroundStyle(foregroundColor)
            .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
        }
    }

    private var backgroundColor: AnyShapeStyle {
        switch style {
        case .primary:
            return AnyShapeStyle(
                LinearGradient(
                    colors: [Color.bfPrimaryGreen, Color.bfDarkGreen],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
        case .secondary:
            return AnyShapeStyle(Color.bfBackgroundCard)
        case .destructive:
            return AnyShapeStyle(Color.bfError)
        }
    }

    private var foregroundColor: Color {
        .white
    }
}
