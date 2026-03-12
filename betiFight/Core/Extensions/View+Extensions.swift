import SwiftUI

extension View {
    @ViewBuilder
    func bfCardStyle() -> some View {
        self
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.bfBackgroundCard)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    @ViewBuilder
    func bfHideKeyboardOnTap() -> some View {
        self.onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }

    @ViewBuilder
    func bfAdaptivePadding() -> some View {
        self.padding(.horizontal, UIDevice.current.userInterfaceIdiom == .pad ? 40 : 16)
    }

    @ViewBuilder
    func bfAdaptiveFont(size: CGFloat, weight: Font.BetiFightFontWeight = .regular, textStyle: Font.TextStyle? = nil) -> some View {
        self.font(.bfFont(weight, size: size, textStyle: textStyle))
    }

    @ViewBuilder
    func bfContentWidth() -> some View {
        self.frame(maxWidth: .infinity)
            .padding(.horizontal, 16)
    }
}
