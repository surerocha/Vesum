import SwiftUI

struct ChoiceView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @ScaledMetric(relativeTo: .title3) private var wordmarkSize = 22.0
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize = 32.0
    @ScaledMetric(relativeTo: .title2) private var questionSize = 20.0
    @State private var artworkFrame: CGRect = .zero
    let onChoice: (DisposalChoice, BottlePose?) -> Void

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let layout = VesumSceneLayout(viewport: size)
            let roomy = layout.balancesVertically
            let fillPortrait = size.width < 600 && size.height >= 560 && !dynamicTypeSize.isAccessibilitySize

            ScrollView {
                VStack(alignment: .leading, spacing: roomy ? VesumSpacing.large : 12) {
                    wordmark
                        .padding(.bottom, 4)

                    introduction

                    if fillPortrait {
                        Spacer(minLength: 0)
                    }

                    illustration(limit: illustrationLimit(for: size.height, roomy: roomy))

                    if fillPortrait {
                        Spacer(minLength: 0)
                    }

                    options
                        .frame(maxWidth: layout.columnWidth(compact: 520, wide: 680))
                        .frame(maxWidth: .infinity)
                }
                .vesumContentWidth(layout.columnWidth(compact: 520), inset: layout.horizontalInset)
                .padding(.top, VesumSpacing.small)
                .padding(.bottom, VesumSpacing.large)
                .frame(maxWidth: .infinity, minHeight: fillPortrait ? size.height : layout.minimumHeight,
                       alignment: roomy ? .center : .top)
            }
            .vesumScrollBehavior()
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
                ChoiceCard(choice: choice) {
                    let pose = reduceMotion || dynamicTypeSize.isAccessibilitySize || artworkFrame.isEmpty
                        ? nil : BottlePose.floating(in: artworkFrame, at: Date())
                    onChoice(choice, pose)
                }
            }
        }
    }

    private func illustration(limit: CGFloat) -> some View {
        Image(.choiceBackdrop)
            .resizable()
            .scaledToFit()
            .overlay { floatingArtwork }
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: {
                artworkFrame = $0
            }
            .allowsHitTesting(false)
            .frame(maxWidth: limit)
            .frame(maxWidth: .infinity)
            .accessibilityLabel("An empty plastic drink bottle")
    }

    private var floatingArtwork: some View {
        GeometryReader { geometry in
            let unit = geometry.size.width / 362
            TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reduceMotion || scenePhase != .active)) { timeline in
                let time = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate
                let drift = sin(time * 0.85)

                ZStack {
                    Image(.choiceTraces)
                        .resizable()
                        .rotationEffect(.degrees(3 * drift))
                        .offset(x: 3 * unit * drift, y: 5 * unit * sin(time * 1.1))

                    let pose = BottlePose.floating(in: CGRect(origin: .zero, size: geometry.size), at: timeline.date, still: reduceMotion)
                    Image(.choiceBottle)
                        .resizable()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .rotationEffect(pose.rotation)
                        .position(pose.center)
                }
            }
        }
    }

    private func illustrationLimit(for height: CGFloat, roomy: Bool) -> CGFloat {
        let ceiling: CGFloat = dynamicTypeSize.isAccessibilitySize ? 180 : roomy ? 590 : 362
        return min(ceiling, max(160, height * (roomy ? 0.55 : 0.47)))
    }
}
