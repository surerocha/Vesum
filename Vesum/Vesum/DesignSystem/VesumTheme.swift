import SwiftUI

enum VesumColors {
    static let background = Color("Background")
    static let choiceQuestion = Color("ChoiceQuestion")
    static let choiceCardSurface = Color("ChoiceCardSurface")
    static let surface = Color("Surface")
    static let textPrimary = Color("TextPrimary")
    static let textSecondary = Color("TextSecondary")
    static let outline = Color("Outline")
    static let ivory = Color("Ivory")
    static let forest = Color("Forest")
    static let sage = Color("Sage")
    static let terracotta = Color("Terracotta")
    static let warmYellow = Color("WarmYellow")
}

enum VesumTypography {
    static let title = Font.system(.largeTitle, design: .rounded, weight: .bold)
    static let question = Font.system(.title2, design: .rounded, weight: .semibold)
    static let wordmark = Font.system(.title3, design: .rounded, weight: .black)
}

enum VesumSpacing {
    static let small: CGFloat = 8
    static let medium: CGFloat = 16
    static let large: CGFloat = 24
    static let extraLarge: CGFloat = 40
}

struct VesumSceneLayout {
    let viewport: CGSize

    var hasWideColumn: Bool { viewport.width >= 600 }
    var balancesVertically: Bool { hasWideColumn && viewport.height >= 600 }
    var horizontalInset: CGFloat { hasWideColumn ? VesumSpacing.large : 20 }
    var minimumHeight: CGFloat? { balancesVertically ? viewport.height : nil }

    func columnWidth(compact: CGFloat, wide: CGFloat = 680) -> CGFloat {
        let limit = hasWideColumn ? wide : compact
        return min(limit, max(0, viewport.width - 2 * horizontalInset))
    }

    func hasLandscapeColumns(sizeClass: UserInterfaceSizeClass?, typeSize: DynamicTypeSize) -> Bool {
        sizeClass == .regular && viewport.width >= 900 && viewport.width > viewport.height
            && !typeSize.isAccessibilitySize
    }
}

extension View {
    func vesumContentWidth(_ width: CGFloat, inset: CGFloat) -> some View {
        frame(maxWidth: width, alignment: .leading)
            .padding(.horizontal, inset)
    }


    func vesumNavigationBar() -> some View {
        toolbar(.visible, for: .navigationBar)
            .navigationBarTitleDisplayMode(.inline)
    }
}
