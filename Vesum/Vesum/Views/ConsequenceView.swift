import SwiftUI

struct ConsequenceView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .title) private var titleSize = 25.0
    @AccessibilityFocusState(for: .voiceOver) private var focusedStep: Int?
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
            let lateral = size.width > size.height && size.width >= 560
            let wide = size.width >= 600
            ConsequenceSceneLayout(
                lateral: lateral,
                artworkRatio: (wide ? 506.0 : 362.0) / 381.0
            ) {
                GeometryReader { artwork in
                    let frame = artwork.frame(in: .global)

                    ConsequencePath(
                        step: progress.step,
                        reduceMotion: reduceMotion,
                        wide: wide,
                        departingBottle: departingBottle
                    )
                    .frame(width: frame.width, height: frame.height)
                    .contentShape(Rectangle())
                    .simultaneousGesture(stepSwipe)

                }

                sceneCaption(progress.step)

                panel

                // Both routes share the same reservation, including when the user switches paths.
                ZStack {
                    ForEach(DisposalChoice.allCases, id: \.self) { choice in
                        panelContents(for: finalProgress(for: choice), measuring: true)
                    }
                }
                .hidden()
                .accessibilityHidden(true)

                ZStack {
                    sceneCaption(.finalDisposal)
                    sceneCaption(.possibleRecycling)
                    sceneCaption(.generalWaste)
                    sceneCaption(.separated)
                }
                .hidden()
                .accessibilityHidden(true)
            }
            .background {
                ConsequenceBackdrop(
                    choice: progress.choice,
                    landscape: size.width > size.height,
                    navigationInset: geometry.safeAreaInsets.top
                )
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.28), value: progress.choice)
                .ignoresSafeArea()
                .accessibilityHidden(true)
            }
        }
        .foregroundStyle(VesumColors.textPrimary)
        .focusable()
        .onKeyPress(keys: [.leftArrow, .rightArrow]) { press in
            moveStep(forward: press.key == .rightArrow) ? .handled : .ignored
        }
        .onChange(of: progress.index) { _, index in focusedStep = index }
        .toolbarBackground(.hidden, for: .navigationBar)
        .sensoryFeedback(trigger: progress.index) { previous, current in
            current > previous && progress.isLast ? .impact(weight: .light) : .selection
        }
        .tint(VesumColors.textPrimary)
        .vesumNavigationBar()
    }

    private func sceneCaption(_ step: ConsequenceStep) -> some View {
        Text(step.sceneCaption)
            .font(.system(.subheadline, design: .rounded, weight: .bold))
            .foregroundStyle(VesumColors.forest)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(VesumColors.ivory, in: RoundedRectangle(cornerRadius: 16))
    }

    private var panel: some View {
        VesumPanel(scrollTarget: panelScrollTarget,
                   glassTint: colorScheme == .dark ? Color.black.opacity(0.60) : nil) {
            panelContents(for: progress)
        }
    }

    private var panelScrollTarget: VesumPanelScrollTarget {
        let id = progress.isLast ? "other-path" : progress.index == 0 ? "consequence-intro" : "consequence-step"
        return .init(id: id, anchor: progress.isLast ? .bottom : .top, revision: progress.index)
    }

    private func panelContents(for route: ConsequenceProgress, measuring: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: VesumSpacing.small) {
            introduction(for: route).id("consequence-intro")
            stepContent(for: route, measuring: measuring).id("consequence-step")
            actions(for: route)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func finalProgress(for choice: DisposalChoice) -> ConsequenceProgress {
        var route = ConsequenceProgress(choice: choice)
        for _ in route.steps.dropFirst() { route.advance() }
        return route
    }

    private func introduction(for route: ConsequenceProgress) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(route.heading)
                .font(.system(size: titleSize, weight: .black, design: .rounded))
                .accessibilityAddTraits(.isHeader)

            Text(route.choice == .generalWaste
                 ? "Mixed waste may go to final disposal without material recovery."
                 : "Sorting can help materials reach recycling where collection and processing exist.")
                .foregroundStyle(VesumColors.textSecondary)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func stepContent(for route: ConsequenceProgress, measuring: Bool) -> some View {
        ZStack(alignment: .topLeading) {
            if measuring || !dynamicTypeSize.isAccessibilitySize {
                ForEach(route.steps.indices, id: \.self) { index in
                    stepDescription(for: route, at: index)
                        .hidden()
                        .accessibilityHidden(true)
                }
            }

            if !measuring {
                stepDescription(for: route, at: route.index)
                    .accessibilityElement(children: .combine)
                    .accessibilityFocused($focusedStep, equals: route.index)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func stepDescription(for route: ConsequenceProgress, at index: Int) -> some View {
        let step = route.steps[index]

        return VStack(alignment: .leading, spacing: 4) {
            Text("Step \(index + 1) of \(route.steps.count)")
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

    private func actions(for route: ConsequenceProgress) -> some View {
        VStack(spacing: VesumSpacing.small) {
            if dynamicTypeSize.isAccessibilitySize {
                progressIndicator(for: route)
                if route.index > 0 { previousButton }
                advanceButton(isLast: route.isLast)
            } else {
                ViewThatFits(in: .horizontal) {
                    stepRow(for: route, centerProgress: true)
                    stepRow(for: route, centerProgress: false)
                }
            }

            if route.isLast {
                Button {
                    progress = ConsequenceProgress(choice: progress.choice.other)
                    onTryOtherPath()
                } label: {
                    Text("Try the other path")
                        .fontWeight(.semibold)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .vesumActionStyle(primary: false)
                .foregroundStyle(VesumColors.textPrimary)
                .id("other-path")
            }
        }
    }

    private func stepRow(for route: ConsequenceProgress, centerProgress: Bool) -> some View {
        HStack(spacing: VesumSpacing.small) {
            ZStack(alignment: .leading) {
                if centerProgress {
                    advanceLabel("Next step")
                        .hidden()
                        .accessibilityHidden(true)
                }

                if route.index > 0 { previousButton }
            }

            progressIndicator(for: route)
                .fixedSize(horizontal: true, vertical: false)
                .frame(maxWidth: .infinity)

            advanceButton(isLast: route.isLast)
        }
    }

    private func advanceButton(isLast: Bool) -> some View {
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

                advanceLabel(isLast ? "Zoom out" : "Next step")
            }
            .foregroundStyle(VesumColors.ivory)
        }
        .vesumActionStyle(primary: true)
        .tint(VesumColors.forest)
        .keyboardShortcut(.defaultAction)
        .accessibilityHint(isLast ? "Continue to the collective perspective." : "")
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

    private func progressIndicator(for route: ConsequenceProgress) -> some View {
        HStack(spacing: 6) {
            ForEach(route.steps.indices, id: \.self) { index in
                Capsule()
                    .fill(index <= route.index ? VesumColors.textPrimary : VesumColors.outline)
                    .frame(width: index == route.index ? 26 : 10, height: 10)
            }
        }
        .accessibilityHidden(true)
    }
}

private struct ConsequenceSceneLayout: Layout {
    let lateral: Bool
    let artworkRatio: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let inset: CGFloat = 12
        let panelWidth = lateral ? min(440, bounds.width * 0.40) : min(680, max(0, bounds.width - 2 * inset))
        let panelLimit = bounds.height * 0.72
        let maxPanel = subviews[3].sizeThatFits(ProposedViewSize(width: panelWidth, height: nil))
        let panelSpace = min(maxPanel.height, panelLimit)
        let artRegionWidth = lateral ? bounds.width - panelWidth - 2 * inset : bounds.width
        let captionProposal = ProposedViewSize(width: max(1, artRegionWidth - 32), height: nil)
        let captionSpace = subviews[4].sizeThatFits(captionProposal).height + 16
        let freeHeight = lateral ? bounds.height : bounds.height - panelSpace - inset
        let artHeight = max(1, freeHeight - captionSpace)
        let artWidth = min(artRegionWidth, artHeight * artworkRatio)
        let artProposal = ProposedViewSize(width: artWidth, height: artWidth / artworkRatio)

        subviews[0].place(at: CGPoint(x: bounds.minX + artRegionWidth / 2,
                                      y: bounds.minY + captionSpace + artHeight / 2),
                          anchor: .center, proposal: artProposal)
        subviews[1].place(at: CGPoint(x: bounds.minX + 16, y: bounds.minY + 8),
                          anchor: .topLeading, proposal: captionProposal)
        subviews[2].place(at: CGPoint(x: lateral ? bounds.maxX - inset : bounds.midX,
                                      y: lateral ? bounds.midY : bounds.maxY - inset),
                          anchor: lateral ? .trailing : .bottom,
                          proposal: ProposedViewSize(width: panelWidth, height: panelLimit))
    }
}

private extension ConsequenceStep {
    var sceneCaption: String {
        switch self {
        case .generalWaste, .mixedCollection: "Toward possible final disposal"
        case .finalDisposal: "The material may stay here, not recovered."
        case .separated, .separateCollection, .sorting: "Toward possible recovery"
        case .possibleRecycling: "Recovery is possible, not guaranteed."
        }
    }
}

private struct ConsequenceBackdrop: View {
    @Environment(\.colorScheme) private var colorScheme
    let choice: DisposalChoice
    let landscape: Bool
    let navigationInset: CGFloat

    private var horizon: CGFloat { landscape ? 0.69 : 0.54 }
    private let hillRise: CGFloat = 0.08
    private let nearHillDepth: CGFloat = 0.10

    var body: some View {
        ZStack {
            landscapeLayer(for: choice)
                .id(choice)
                .transition(.opacity)
        }
        .overlay(alignment: .top) {
            if colorScheme == .dark {
                LinearGradient(
                    stops: [.init(color: .black.opacity(0.60), location: 0.42),
                            .init(color: .clear, location: 1)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: navigationInset)
            }
        }
        .allowsHitTesting(false)
    }

    private func landscapeLayer(for choice: DisposalChoice) -> some View {
        let general = choice == .generalWaste
        return ZStack {
            color(general ? 0xD6D5CB : 0xF7E2B0)
            Hill(leadingHorizon: horizon, trailingHorizon: horizon, rise: hillRise)
                .fill(color(general ? 0x99A296 : 0xB7C4B0))
            Hill(
                leadingHorizon: general ? 1 : horizon + nearHillDepth,
                trailingHorizon: general ? horizon - hillRise / 2 : horizon + nearHillDepth,
                rise: hillRise / 2
            )
            .fill(color(general ? 0x7E8A7C : 0xA9B8A2))
        }
    }

    private func color(_ hex: UInt32) -> Color {
        Color(red: Double((hex >> 16) & 255) / 255,
              green: Double((hex >> 8) & 255) / 255,
              blue: Double(hex & 255) / 255)
    }

    private struct Hill: Shape {
        let leadingHorizon: CGFloat
        let trailingHorizon: CGFloat
        let rise: CGFloat

        func path(in rect: CGRect) -> Path {
            let leading = rect.minY + leadingHorizon * rect.height
            let trailing = rect.minY + trailingHorizon * rect.height
            let crest = min(leading, trailing) - rise * rect.height
            return Path { path in
                path.move(to: CGPoint(x: rect.minX, y: leading))
                path.addCurve(
                    to: CGPoint(x: rect.maxX, y: trailing),
                    control1: CGPoint(x: rect.midX, y: leading - rise * rect.height),
                    control2: CGPoint(x: rect.midX, y: crest)
                )
                path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
                path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
                path.closeSubpath()
            }
        }
    }
}
