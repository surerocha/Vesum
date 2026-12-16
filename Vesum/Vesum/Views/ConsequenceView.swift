import SwiftUI

struct ConsequenceView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .title) private var titleSize = 28.0
    @AccessibilityFocusState(for: .voiceOver) private var focusedStep: Int?
    @State private var progress: ConsequenceProgress
    @Namespace private var stepNamespace

    let departingBottle: BottlePose?
    let onTryOtherPath: () -> Void
    let onContinue: () -> Void

    // Fixed colors for text placed over the always-light scene artwork.
    private let scenePrimary = Color(red: 0.156863, green: 0.231373, blue: 0.196078)
    private let sceneSecondary = Color(red: 0.262745, green: 0.356863, blue: 0.294118)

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
                sceneHeader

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

                // Measurement blocks keep layout stable across routes/steps.
                ZStack {
                    sceneHeaderBlock(for: finalProgress(for: .generalWaste))
                    sceneHeaderBlock(for: finalProgress(for: .sortedForRecycling))
                }
                .hidden()
                .accessibilityHidden(true)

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

    private var sceneHeader: some View {
        sceneHeaderBlock(for: progress)
    }

    private func sceneHeaderBlock(for route: ConsequenceProgress) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(route.heading)
                .font(.system(size: titleSize, weight: .black, design: .rounded))
                .foregroundStyle(scenePrimary)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)

            Text(route.choice == .generalWaste
                 ? "Mixed waste may go to final disposal without material recovery."
                 : "Sorting can help materials reach recycling where collection and processing exist.")
                .font(.callout)
                .foregroundStyle(sceneSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func sceneCaption(_ step: ConsequenceStep) -> some View {
        Text(step.sceneCaption)
            .font(.system(.callout, design: .rounded, weight: .semibold))
            .foregroundStyle(scenePrimary)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .glassEffect(.regular, in: Capsule())
    }

    private var panel: some View {
        VesumPanel(scrollTarget: panelScrollTarget,
                   glassTint: panelTint) {
            panelContents(for: progress)
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }

    private var panelTint: Color? {
        if colorScheme == .dark {
            return Color.black.opacity(0.60)
        }
        // Slight tint to keep secondary text legible over varied backdrop areas.
        return VesumColors.ivory.opacity(0.45)
    }

    private var panelScrollTarget: VesumPanelScrollTarget {
        let id = progress.isLast ? "other-path" : "consequence-step"
        return .init(id: id, anchor: progress.isLast ? .bottom : .top, revision: progress.index)
    }

    private func panelContents(for route: ConsequenceProgress, measuring: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: VesumSpacing.small) {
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
                .foregroundStyle(VesumColors.textPrimary)
                .accessibilityAddTraits(.isHeader)

            Text(step.explanation)
                .foregroundStyle(VesumColors.textPrimary.opacity(0.82))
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
                    stepStackedRow(for: route)
                }
            }

            if route.isLast {
                Button {
                    progress = ConsequenceProgress(choice: progress.choice.other)
                    onTryOtherPath()
                } label: {
                    Text("Try the other path")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(VesumColors.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(Capsule())
                }
                .buttonStyle(.glass)
                .buttonBorderShape(.capsule)
                .hoverEffect(.highlight)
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
                .frame(maxWidth: .infinity)

            advanceButton(isLast: route.isLast)
        }
    }

    private func stepStackedRow(for route: ConsequenceProgress) -> some View {
        VStack(spacing: VesumSpacing.small) {
            progressIndicator(for: route)
                .frame(maxWidth: .infinity)

            HStack(spacing: VesumSpacing.small) {
                if route.index > 0 {
                    previousButton
                }
                advanceButton(isLast: route.isLast)
                    .frame(maxWidth: .infinity)
            }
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
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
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
            .contentShape(Circle())
        }
        .buttonStyle(.glass)
        .buttonBorderShape(.circle)
        .hoverEffect(.highlight)
        .modifier(VesumPressEffect(isPressed: false))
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

    private func goToStep(_ index: Int) {
        guard index != progress.index, progress.steps.indices.contains(index) else { return }
        let forward = index > progress.index
        while progress.index != index {
            if forward { progress.advance() } else { progress.goBack() }
        }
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
        let dotSpacing: CGFloat = 6
        let activeWidth: CGFloat = 26
        let inactiveWidth: CGFloat = 10
        let dotHeight: CGFloat = 10
        let hitPadding: CGFloat = 8
        let totalWidth = CGFloat(route.steps.count - 1) * dotSpacing
            + activeWidth
            + CGFloat(max(0, route.steps.count - 1)) * inactiveWidth

        func nearestIndex(at x: CGFloat) -> Int {
            var bestIndex = 0
            var bestDistance = CGFloat.greatestFiniteMagnitude
            var leading: CGFloat = 0
            for index in route.steps.indices {
                let width = (index == route.index) ? activeWidth : inactiveWidth
                let mid = leading + width / 2
                let distance = abs(x - mid)
                if distance < bestDistance {
                    bestDistance = distance
                    bestIndex = index
                }
                leading += width + dotSpacing
            }
            return bestIndex
        }

        return HStack(spacing: dotSpacing) {
            ForEach(route.steps.indices, id: \.self) { index in
                ZStack {
                    if index == route.index {
                        Capsule()
                            .fill(VesumColors.textPrimary)
                            .matchedGeometryEffect(id: "active-step", in: stepNamespace)
                    } else {
                        Capsule()
                            .fill(index < route.index ? VesumColors.textPrimary : VesumColors.outline)
                    }
                }
                .frame(width: index == route.index ? activeWidth : inactiveWidth, height: dotHeight)
            }
        }
        .padding(.horizontal, hitPadding)
        .frame(height: 44)
        .frame(maxWidth: totalWidth + hitPadding * 2)
        .contentShape(Rectangle())
        .gesture(
            SpatialTapGesture()
                .onEnded { value in
                    let x = min(max(0, value.location.x - hitPadding), totalWidth)
                    goToStep(nearestIndex(at: x))
                }
        )
        .animation(reduceMotion ? nil : .spring(response: 0.28, dampingFraction: 0.82), value: route.index)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Steps")
        .accessibilityValue("\(route.index + 1) of \(route.steps.count)")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment:
                moveStep(forward: true)
            case .decrement:
                moveStep(forward: false)
            @unknown default:
                break
            }
        }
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
        let artRegionWidth = lateral ? bounds.width - panelWidth - 2 * inset : bounds.width
        let sceneInset: CGFloat = 16

        let headerProposal = ProposedViewSize(width: max(1, artRegionWidth - 2 * sceneInset), height: nil)
        let headerHeight = subviews[0].sizeThatFits(headerProposal).height
        let captionProposal = ProposedViewSize(width: max(1, artRegionWidth - 32), height: nil)
        let captionHeight = subviews[6].sizeThatFits(captionProposal).height
        let captionSpace = captionHeight + 14

        let panelLimit = bounds.height * 0.68
        let maxPanel = subviews[5].sizeThatFits(ProposedViewSize(width: panelWidth, height: nil))
        let panelSpace = min(maxPanel.height, panelLimit)

        let artTop = bounds.minY + 8 + headerHeight + 10
        let artBottom = lateral ? bounds.maxY - 8 : bounds.maxY - panelSpace - inset
        let freeHeight = max(1, artBottom - artTop)
        let artHeight = max(1, freeHeight - captionSpace)
        let artWidth = min(artRegionWidth, artHeight * artworkRatio)
        let artProposal = ProposedViewSize(width: artWidth, height: artWidth / artworkRatio)
        let artCenterY = artTop + captionSpace + artHeight / 2

        subviews[0].place(at: CGPoint(x: bounds.minX + sceneInset, y: bounds.minY + 8),
                          anchor: .topLeading, proposal: headerProposal)
        subviews[1].place(at: CGPoint(x: bounds.minX + artRegionWidth / 2, y: artCenterY),
                          anchor: .center, proposal: artProposal)
        subviews[2].place(at: CGPoint(x: bounds.minX + artRegionWidth / 2, y: artTop + captionHeight / 2),
                          anchor: .center, proposal: captionProposal)
        subviews[3].place(at: CGPoint(x: lateral ? bounds.maxX - inset : bounds.midX,
                                      y: lateral ? bounds.midY : bounds.maxY - inset),
                          anchor: lateral ? .trailing : .bottom,
                          proposal: ProposedViewSize(width: panelWidth, height: panelLimit))
        // Hidden measurement subviews (4: header, 5: panel, 6: caption)
        subviews[4].place(at: CGPoint(x: bounds.minX - 2000, y: bounds.minY), anchor: .topLeading, proposal: headerProposal)
        subviews[5].place(at: CGPoint(x: bounds.minX - 2000, y: bounds.minY), anchor: .topLeading, proposal: ProposedViewSize(width: panelWidth, height: nil))
        subviews[6].place(at: CGPoint(x: bounds.minX - 2000, y: bounds.minY), anchor: .topLeading, proposal: captionProposal)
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
            let highest = min(leading, trailing) - rise * rect.height
            let control = CGPoint(x: rect.midX, y: 2 * highest - (leading + trailing) / 2)
            var path = Path()
            path.move(to: CGPoint(x: rect.minX, y: leading))
            path.addQuadCurve(to: CGPoint(x: rect.maxX, y: trailing), control: control)
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.closeSubpath()
            return path
        }
    }
}
