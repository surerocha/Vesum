import SwiftUI

struct ChoiceView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @ScaledMetric(relativeTo: .title3) private var wordmarkSize = 22.0
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize = 32.0
    @ScaledMetric(relativeTo: .title2) private var questionSize = 20.0
    let onChoice: (DisposalChoice) -> Void

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let wide = size.width >= 660 && size.width > size.height && !dynamicTypeSize.isAccessibilitySize
            let fillPortrait = size.width < 600 && size.height >= 560 && !dynamicTypeSize.isAccessibilitySize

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

                            illustration(limit: min(362, max(190, size.height - 64)))
                        }
                    } else {
                        introduction

                        if fillPortrait {
                            Spacer(minLength: 0)
                        }

                        illustration(limit: illustrationLimit(for: size.height))

                        if fillPortrait {
                            Spacer(minLength: 0)
                        }

                        options
                    }
                }
                .frame(maxWidth: wide ? 920 : 520, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.top, VesumSpacing.small)
                .padding(.bottom, VesumSpacing.large)
                .frame(maxWidth: .infinity)
                .frame(minHeight: fillPortrait ? size.height : nil, alignment: .top)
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
        Image(.choiceBackdrop)
            .resizable()
            .scaledToFit()
            .overlay { floatingArtwork }
            .allowsHitTesting(false)
            .frame(maxWidth: limit)
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
    }

    private var floatingArtwork: some View {
        GeometryReader { geometry in
            let unit = geometry.size.width / 362
            TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reduceMotion || scenePhase != .active)) { timeline in
                let time = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate
                let lift = sin(time * 1.55)
                let drift = sin(time * 0.85)

                ZStack {
                    Image(.choiceTraces)
                        .resizable()
                        .rotationEffect(.degrees(3 * drift))
                        .offset(x: 3 * unit * drift, y: 5 * unit * sin(time * 1.1))

                    Image(.choiceBottle)
                        .resizable()
                        .rotationEffect(.degrees(1.8 * sin(time * 1.05)))
                        .offset(x: 2 * unit * drift, y: -7 * unit * lift)
                }
            }
        }
    }

    private func illustrationLimit(for height: CGFloat) -> CGFloat {
        min(dynamicTypeSize.isAccessibilitySize ? 180 : 362, max(160, height * 0.47))
    }
}
