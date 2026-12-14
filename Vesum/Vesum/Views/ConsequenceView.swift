import SwiftUI

struct ConsequenceView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .title) private var titleSize = 28.0
    @AccessibilityFocusState(for: .voiceOver) private var focusedStep: Int?
    @State private var progress: ConsequenceProgress

    let onTryOtherPath: () -> Void
    let onContinue: () -> Void

    init(choice: DisposalChoice, onTryOtherPath: @escaping () -> Void, onContinue: @escaping () -> Void) {
        _progress = State(initialValue: ConsequenceProgress(choice: choice))
        self.onTryOtherPath = onTryOtherPath
        self.onContinue = onContinue
    }

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let wide = size.width >= 760 && size.width > size.height && !dynamicTypeSize.isAccessibilitySize
            let layout = wide
                ? AnyLayout(HStackLayout(alignment: .center, spacing: VesumSpacing.extraLarge))
                : AnyLayout(VStackLayout(alignment: .leading, spacing: VesumSpacing.medium))
            let artWidth = wide ? min(440, max(240, size.height * 0.85)) : min(
                dynamicTypeSize.isAccessibilitySize ? 240 : 362,
                max(200, size.height * 0.51)
            )

            ScrollViewReader { scroll in
                ScrollView {
                    VStack(alignment: .leading, spacing: VesumSpacing.medium) {
                        introduction

                        layout {
                            ConsequencePath(step: progress.step, reduceMotion: reduceMotion)
                                .frame(maxWidth: artWidth)
                                .frame(maxWidth: .infinity)

                            VStack(alignment: .leading, spacing: VesumSpacing.medium) {
                                stepContent.id("current-consequence-step")
                                actions
                            }
                            .frame(maxWidth: wide ? 400 : .infinity, alignment: .leading)
                        }
                    }
                    .frame(maxWidth: wide ? 920 : 560, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, VesumSpacing.small)
                    .padding(.bottom, VesumSpacing.large)
                    .frame(maxWidth: .infinity)
                }
                .clipped()
                .onChange(of: progress.index) { _, index in
                    if dynamicTypeSize.isAccessibilitySize {
                        scroll.scrollTo("current-consequence-step", anchor: .top)
                    }
                    focusedStep = index
                }
            }
        }
        .foregroundStyle(VesumColors.textPrimary)
        .background(VesumColors.background.ignoresSafeArea())
        .vesumNavigationBar()
    }

    private var introduction: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(progress.heading)
                .font(.system(size: titleSize, weight: .black, design: .rounded))
                .accessibilityAddTraits(.isHeader)

            Text(progress.choice == .generalWaste
                 ? "Mixed waste may go to final disposal without material recovery."
                 : "Sorting can help materials reach recycling where collection and processing exist.")
                .foregroundStyle(VesumColors.textSecondary)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var stepContent: some View {
        ZStack(alignment: .topLeading) {
            if !dynamicTypeSize.isAccessibilitySize {
                // Size the text area for the path so advancing does not move the controls.
                ForEach(progress.steps.indices, id: \.self) { index in
                    stepDescription(at: index)
                        .hidden()
                        .accessibilityHidden(true)
                }
            }

            stepDescription(at: progress.index)
                .accessibilityElement(children: .combine)
                .accessibilityFocused($focusedStep, equals: progress.index)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func stepDescription(at index: Int) -> some View {
        let step = progress.steps[index]

        return VStack(alignment: .leading, spacing: 4) {
            Text("Step \(index + 1) of \(progress.steps.count)")
                .font(.subheadline.weight(.heavy))
                .textCase(.uppercase)
                .foregroundStyle(VesumColors.choiceQuestion)

            Text(step.title)
                .font(.system(.title3, design: .rounded, weight: .heavy))
                .accessibilityAddTraits(.isHeader)

            Text(step.explanation)
                .foregroundStyle(VesumColors.textSecondary)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var actions: some View {
        VStack(spacing: VesumSpacing.small) {
            if dynamicTypeSize.isAccessibilitySize {
                progressIndicator
                if progress.index > 0 { previousButton }
                advanceButton
            } else {
                ViewThatFits(in: .horizontal) {
                    stepRow(centerProgress: true)
                    stepRow(centerProgress: false)
                }
            }

            if progress.isLast {
                Button(action: onTryOtherPath) {
                    Text("Try the other path")
                        .fontWeight(.semibold)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
            }
        }
    }

    private func stepRow(centerProgress: Bool) -> some View {
        HStack(spacing: VesumSpacing.small) {
            ZStack(alignment: .leading) {
                if centerProgress {
                    advanceLabel("Next step", symbol: "chevron.forward")
                        .hidden()
                        .accessibilityHidden(true)
                }

                if progress.index > 0 { previousButton }
            }

            progressIndicator
                .fixedSize(horizontal: true, vertical: false)
                .frame(maxWidth: .infinity)

            advanceButton
        }
    }

    private var advanceButton: some View {
        Button {
            if progress.isLast {
                onContinue()
            } else {
                progress.advance()
            }
        } label: {
            ZStack(alignment: .center) {
                advanceLabel("Next step", symbol: "chevron.forward")
                    .hidden()
                    .accessibilityHidden(true)

                advanceLabel(
                    progress.isLast ? "Zoom out" : "Next step",
                    symbol: progress.isLast ? "arrow.forward" : "chevron.forward"
                )
            }
            .foregroundStyle(progress.isLast ? VesumColors.ivory : VesumColors.textPrimary)
            .background(progress.isLast ? VesumColors.forest : VesumColors.surface, in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(.borderless)
        .accessibilityHint(progress.isLast ? "Continue to the collective perspective." : "")
    }

    private func advanceLabel(_ title: LocalizedStringKey, symbol: String) -> some View {
        HStack(spacing: VesumSpacing.small) {
            Text(title)
                .fixedSize(horizontal: false, vertical: true)
            Image(systemName: symbol)
                .frame(width: 20)
                .accessibilityHidden(true)
        }
        .font(.body.weight(.semibold))
        .padding(.horizontal, VesumSpacing.medium)
        .frame(minHeight: 44)
        .fixedSize(horizontal: !dynamicTypeSize.isAccessibilitySize, vertical: false)
    }

    private var previousButton: some View {
        Button {
            progress.goBack()
        } label: {
            Group {
                if dynamicTypeSize.isAccessibilitySize {
                    Label("Previous step", systemImage: "arrow.left")
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, VesumSpacing.medium)
                } else {
                    Label("Previous step", systemImage: "arrow.left")
                        .labelStyle(.iconOnly)
                }
            }
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Capsule())
        }
        .buttonStyle(.borderless)
        .background(VesumColors.surface, in: Capsule())
    }

    private var progressIndicator: some View {
        HStack(spacing: 6) {
            ForEach(progress.steps.indices, id: \.self) { index in
                Capsule()
                    .fill(index <= progress.index ? VesumColors.textPrimary : VesumColors.outline)
                    .frame(width: index == progress.index ? 24 : 8, height: 8)
            }
        }
        .accessibilityHidden(true)
    }
}
