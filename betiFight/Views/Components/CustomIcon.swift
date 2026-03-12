import SwiftUI

struct CustomIcon: View {
    let name: String
    var size: CGFloat = 24
    var color: Color = .bfTextPrimary

    var body: some View {
        Image(systemName: name)
            .font(.system(size: size, weight: .medium))
            .foregroundStyle(color)
            .frame(width: size, height: size)
    }
}
