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

extension View {
    func vesumNavigationBar() -> some View {
        toolbar(.visible, for: .navigationBar)
            .navigationBarTitleDisplayMode(.inline)
    }
}
