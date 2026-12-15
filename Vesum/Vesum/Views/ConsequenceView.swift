import SwiftUI

struct ConsequenceView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .title) private var titleSize = 28.0
    @AccessibilityFocusState(for: .voiceOver) private var focusedStep: Int?
    @State private var isAdvancing = true
    @State private var progress: ConsequenceProgress

    let departingBottle: BottlePose?
    let onTryOtherPath: () -> Void
    let onContinue: () -> Void

    init(choice: DisposalChoice, departingBottle: BottlePose?, onTryOtherPath: @escaping () -> Void, onContinue: @escaping () -> Void) {
        _progress = State(initialValue: ConsequenceProgress(choice: choice))
        self.departingBottle = departingBottle
        self.onTryOtherPath = onTryOtherPath
        self.onContinue = onContinue
    }

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let layout = VesumSceneLayout(viewport: size)
            let roomy = layout.balancesVertically
            let wideArtwork = layout.hasWideColumn && !dynamicTypeSize.isAccessibilitySize
            let artWidth = min(
                dynamicTypeSize.isAccessibilitySize ? 240 : wideArtwork ? 680 : 362,
                max(200, size.height * (wideArtwork ? 0.75 : 0.51))
            )

            let columns = layout.hasLandscapeColumns(sizeClass: horizontalSizeClass, typeSize: dynamicTypeSize)
            let composition = columns
                ? AnyLayout(HStackLayout(alignment: .center, spacing: VesumSpacing.extraLarge))
                : AnyLayout(VStackLayout(alignment: .leading, spacing: roomy ? VesumSpacing.large : VesumSpacing.medium))

            ScrollViewReader { scroll in
                ScrollView {
                    composition {
                        if !columns {
                            introduction
                        }

                        ConsequencePath(
                            step: progress.step,
                            isAdvancing: isAdvancing,
                            reduceMotion: reduceMotion,
                            wide: wideArtwork,
                            departingBottle: departingBottle
                        )
                            .simultaneousGesture(stepSwipe)
                            .frame(maxWidth: artWidth)
                            .frame(maxWidth: .infinity)
                            .accessibilityElement(children: .ignore)
                            .accessibilityLabel(progress.step.explanation)

                        VStack(alignment: .leading, spacing: VesumSpacing.medium) {
                            if columns {
                                introduction
                            }
                            stepContent.id("current-consequence-step")
                            actions
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .vesumContentWidth(layout.columnWidth(compact: 560, wide: columns ? 980 : 680), inset: layout.horizontalInset)
                    .padding(.top, VesumSpacing.small)
                    .padding(.bottom, VesumSpacing.large)
                    .frame(maxWidth: .infinity, minHeight: layout.minimumHeight)
                }
                .vesumScrollBehavior()
                .focusable()
                .onKeyPress(keys: [.leftArrow, .rightArrow]) { press in
                    moveStep(forward: press.key == .rightArrow) ? .handled : .ignored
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
        .sensoryFeedback(trigger: progress.index) { previous, current in
            current > previous && progress.isLast ? .impact(weight: .light) : .selection
        }
        .tint(VesumColors.textPrimary)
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
                .vesumActionStyle(primary: false)
                .tint(VesumColors.textPrimary)
                .foregroundStyle(VesumColors.textPrimary)
            }
        }
    }

    private func stepRow(centerProgress: Bool) -> some View {
        HStack(spacing: VesumSpacing.small) {
            ZStack(alignment: .leading) {
                if centerProgress {
                    advanceLabel("Next step")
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
                moveStep(forward: true)
            }
        } label: {
            ZStack(alignment: .center) {
                advanceLabel("Next step")
                    .hidden()
                    .accessibilityHidden(true)

                advanceLabel(progress.isLast ? "Zoom out" : "Next step")
            }
            .foregroundStyle(VesumColors.ivory)
        }
        .vesumActionStyle(primary: true)
        .tint(VesumColors.forest)
        .keyboardShortcut(.defaultAction)
        .accessibilityHint(progress.isLast ? "Continue to the collective perspective." : "")
    }

    private func advanceLabel(_ title: LocalizedStringKey) -> some View {
        Text(title)
            .font(.body.weight(.semibold))
            .fixedSize(horizontal: !dynamicTypeSize.isAccessibilitySize, vertical: true)
            .padding(.horizontal, VesumSpacing.small)
            .frame(minHeight: 44)
    }

    private var previousButton: some View {
        Button {
            moveStep(forward: false)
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
        .buttonStyle(VesumPressStyle())
        .hoverEffect(.highlight)
        .background(VesumColors.surface, in: Capsule())
    }

    @discardableResult
    private func moveStep(forward: Bool) -> Bool {
        guard forward ? !progress.isLast : progress.index > 0 else { return false }
        isAdvancing = forward
        if forward {
            progress.advance()
        } else {
            progress.goBack()
        }
        return true
    }

    private var stepSwipe: some Gesture {
        DragGesture(minimumDistance: 24).onEnded { drag in
            guard drag.startLocation.x > 24,
                  abs(drag.translation.width) > 48,
                  abs(drag.translation.width) > 1.5 * abs(drag.translation.height) else { return }
            moveStep(forward: drag.translation.width < 0)
        }
    }

    private var progressIndicator: some View {
        HStack(spacing: 6) {
            ForEach(progress.steps.indices, id: \.self) { index in
                Capsule()
                    .fill(index <= progress.index ? VesumColors.textPrimary : VesumColors.outline)
                    .frame(width: index == progress.index ? 26 : 10, height: 10)
            }
        }
        .accessibilityHidden(true)
    }
}
