import SwiftUI

struct ConsequenceView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @AccessibilityFocusState(for: .voiceOver) private var stepFocused: Bool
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
            let sideBySide = geometry.size.width >= 760 && !dynamicTypeSize.isAccessibilitySize
            let layout = sideBySide
                ? AnyLayout(HStackLayout(alignment: .center, spacing: VesumSpacing.extraLarge))
                : AnyLayout(VStackLayout(alignment: .leading, spacing: VesumSpacing.large))

            ScrollViewReader { scroll in
                ScrollView {
                    VStack(alignment: .leading, spacing: VesumSpacing.large) {
                        Text(progress.heading)
                            .font(VesumTypography.title)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                            .id("consequence-heading")

                        layout {
                            ConsequencePath(progress: progress, reduceMotion: reduceMotion)
                                .frame(maxWidth: 460)
                                .frame(maxWidth: .infinity)

                            stepContent
                                .frame(maxWidth: 440, alignment: .leading)
                        }

                        if dynamicTypeSize.isAccessibilitySize {
                            actions
                        }
                    }
                    .frame(maxWidth: sideBySide ? 920 : 560, alignment: .leading)
                    .padding(VesumSpacing.large)
                    .frame(maxWidth: .infinity)
                }
                .onChange(of: progress.index) {
                    scroll.scrollTo("consequence-heading", anchor: .top)
                    stepFocused = true
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !dynamicTypeSize.isAccessibilitySize {
                actions
                    .padding(.horizontal, VesumSpacing.large)
                    .padding(.vertical, VesumSpacing.small)
                    .background(VesumColors.background)
            }
        }
        .foregroundStyle(VesumColors.textPrimary)
        .background(VesumColors.background.ignoresSafeArea())
        .toolbar(.visible, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var stepContent: some View {
        VStack(alignment: .leading, spacing: VesumSpacing.medium) {
            VStack(alignment: .leading, spacing: VesumSpacing.small) {
                HStack(spacing: VesumSpacing.small) {
                    ForEach(progress.steps.indices, id: \.self) { index in
                        Capsule()
                            .fill(index == progress.index ? VesumColors.textPrimary : VesumColors.outline)
                            .frame(width: index == progress.index ? 22 : 8, height: 8)
                    }
                }
                .accessibilityHidden(true)

                Text("Step \(progress.index + 1) of \(progress.steps.count)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(VesumColors.textSecondary)

                Text(progress.step.title)
                    .font(VesumTypography.question)
                    .fixedSize(horizontal: false, vertical: true)

                Text(progress.step.explanation)
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(VesumColors.textSecondary)
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            .accessibilityFocused($stepFocused)

            if progress.isLast {
                Text(progress.takeaway)
                    .fixedSize(horizontal: false, vertical: true)
                    .font(.body.weight(.semibold))
            }
        }
    }

    private var actions: some View {
        VStack(spacing: VesumSpacing.small) {
            Button(action: progress.isLast ? onContinue : { progress.advance() }) {
                actionLabel(progress.isLast ? "Continue" : "Next")
            }
            .buttonStyle(.borderedProminent)
            .tint(VesumColors.textPrimary)
            .foregroundStyle(VesumColors.background)

            ViewThatFits(in: .horizontal) {
                HStack(spacing: VesumSpacing.medium) {
                    secondaryActions
                }
                VStack(spacing: 0) {
                    secondaryActions
                }
            }
        }
        .frame(maxWidth: 560)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var secondaryActions: some View {
        if progress.index > 0 {
            Button {
                progress.goBack()
            } label: {
                Text("Previous step")
                    .padding(.horizontal, VesumSpacing.small)
                    .frame(minWidth: 44, minHeight: 44)
            }
        }

        if progress.isLast {
            Button(action: onTryOtherPath) {
                Text("Try the other path")
                    .padding(.horizontal, VesumSpacing.small)
                    .frame(minWidth: 44, minHeight: 44)
            }
        }
    }

    private func actionLabel(_ title: LocalizedStringKey) -> some View {
        Text(title)
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: 44)
    }
}
