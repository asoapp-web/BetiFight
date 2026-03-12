import SwiftUI

extension Font {
    enum BetiFightFontWeight {
        case regular
        case medium
        case bold
    }

    static func bfFont(_ weight: BetiFightFontWeight, size: CGFloat, textStyle: TextStyle? = nil) -> Font {
        let fontName: String
        switch weight {
        case .regular:
            fontName = "Montserrat-Regular"
        case .medium:
            fontName = "Montserrat-Medium"
        case .bold:
            fontName = "Montserrat-Bold"
        }

        if let customFont = UIFont(name: fontName, size: size) {
            let font = Font(customFont)
            if let textStyle = textStyle {
                return Font.system(textStyle, design: .default)
                    .weight(weight.systemWeight)
            }
            return font
        }

        let systemFont: Font
        if let textStyle = textStyle {
            systemFont = Font.system(textStyle, design: .default)
                .weight(weight.systemWeight)
        } else {
            switch weight {
            case .regular:
                systemFont = .system(size: size, weight: .regular, design: .default)
            case .medium:
                systemFont = .system(size: size, weight: .medium, design: .default)
            case .bold:
                systemFont = .system(size: size, weight: .bold, design: .default)
            }
        }

        return systemFont
    }

    static var bfTitle: Font {
        .system(.title, design: .default).weight(.bold)
    }

    static var bfHeadline: Font {
        .system(.headline, design: .default).weight(.medium)
    }

    static var bfBody: Font {
        .system(.body, design: .default)
    }

    static var bfCaption: Font {
        .system(.caption, design: .default)
    }
}

extension Font.BetiFightFontWeight {
    var systemWeight: Font.Weight {
        switch self {
        case .regular:
            return .regular
        case .medium:
            return .medium
        case .bold:
            return .bold
        }
    }
}
