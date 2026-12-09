import SwiftUI

struct ChoiceView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .title3) private var wordmarkSize = 22.0
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize = 32.0
    @ScaledMetric(relativeTo: .title2) private var questionSize = 20.0
    let onChoice: (DisposalChoice) -> Void

    var body: some View {
        GeometryReader { geometry in
            let wide = geometry.size.width >= 760 && !dynamicTypeSize.isAccessibilitySize

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    wordmark
                        .padding(.bottom, 4)

                    if wide {
                        HStack(spacing: VesumSpacing.extraLarge) {
                            VStack(alignment: .leading, spacing: VesumSpacing.large) {
                                introduction
                                options
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)

                            illustration(limit: 362)
                        }
                        .frame(maxHeight: .infinity)
                    } else {
                        introduction

                        Spacer(minLength: 0)

                        illustration(limit: illustrationLimit(for: geometry.size.height))

                        Spacer(minLength: 0)

                        options
                    }
                }
                .frame(maxWidth: wide ? 920 : 520, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.top, VesumSpacing.small)
                .padding(.bottom, VesumSpacing.large)
                .frame(maxWidth: .infinity)
                .frame(minHeight: geometry.size.height, alignment: .top)
            }
        }
        .foregroundStyle(VesumColors.textPrimary)
        .background(VesumColors.background.ignoresSafeArea())
    }

    private var wordmark: some View {
        Text("vesum\(Text(".").foregroundStyle(VesumColors.terracotta))")
            .font(.system(size: wordmarkSize, weight: .black, design: .rounded))
            .tracking(-1.1)
            .accessibilityLabel("Vesum")
    }

    private var introduction: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("You've finished your drink.")
                .font(.system(size: titleSize, weight: .black, design: .rounded))
                .tracking(-1.12)
                .accessibilityAddTraits(.isHeader)

            Text("What will you do with the bottle?")
                .font(.system(size: questionSize, weight: .bold, design: .rounded))
                .tracking(-0.2)
                .foregroundStyle(VesumColors.choiceQuestion)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var options: some View {
        VStack(spacing: 10) {
            ForEach(DisposalChoice.allCases, id: \.self) { choice in
                ChoiceCard(choice: choice) { onChoice(choice) }
            }
        }
    }

    private func illustration(limit: CGFloat) -> some View {
        Image(.choiceBottle)
            .resizable()
            .scaledToFit()
            .frame(maxWidth: limit)
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
    }

    private func illustrationLimit(for height: CGFloat) -> CGFloat {
        min(dynamicTypeSize.isAccessibilitySize ? 180 : 362, height * 0.47)
    }
}
