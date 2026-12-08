import SwiftUI

struct ChoiceView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let onChoice: (DisposalChoice) -> Void

    var body: some View {
        GeometryReader { geometry in
            let sideBySide = geometry.size.width >= 760 && !dynamicTypeSize.isAccessibilitySize
            let layout = sideBySide
                ? AnyLayout(HStackLayout(alignment: .center, spacing: VesumSpacing.extraLarge))
                : AnyLayout(VStackLayout(alignment: .center, spacing: VesumSpacing.large))

            ScrollView {
                VStack(alignment: .leading, spacing: VesumSpacing.large) {
                    Text("vesum.")
                        .font(VesumTypography.wordmark)

                    layout {
                        BottleIllustration()
                            .frame(maxWidth: sideBySide ? 420 : 300)
                            .frame(maxWidth: .infinity)

                        VStack(alignment: .leading, spacing: VesumSpacing.medium) {
                            Text("You've finished your drink.")
                                .font(VesumTypography.title)
                                .fixedSize(horizontal: false, vertical: true)
                                .accessibilityAddTraits(.isHeader)

                            Text("What will you do with the bottle?")
                                .font(VesumTypography.question)
                                .fixedSize(horizontal: false, vertical: true)
                                .foregroundStyle(VesumColors.textSecondary)

                            ForEach(DisposalChoice.allCases, id: \.self) { choice in
                                ChoiceCard(choice: choice) { onChoice(choice) }
                            }
                        }
                        .frame(maxWidth: sideBySide ? 420 : 520, alignment: .leading)
                    }
                }
                .frame(maxWidth: sideBySide ? 920 : 520)
                .padding(VesumSpacing.large)
                .frame(maxWidth: .infinity)
                .frame(minHeight: geometry.size.height)
            }
        }
        .foregroundStyle(VesumColors.textPrimary)
        .background(VesumColors.background.ignoresSafeArea())
    }
}
