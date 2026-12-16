import SwiftUI

struct ConsequenceView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorSchemeContrast) private var contrast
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
            let safe = geometry.safeAreaInsets
            let screen = geometry.frame(in: .global)
            let fullFrame = CGRect(
                x: screen.minX - safe.leading, y: screen.minY - safe.top,
                width: screen.width + safe.leading + safe.trailing,
                height: screen.height + safe.top + safe.bottom
            )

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
                    .background {
                        ConsequenceBackdrop(
                            choice: progress.choice,
                            artwork: frame,
                            wide: wide,
                            navigationInset: safe.top
                        )
                        .animation(reduceMotion ? nil : .easeInOut(duration: 0.28), value: progress.choice)
                        .frame(width: fullFrame.width, height: fullFrame.height)
                        .position(x: fullFrame.midX - frame.minX, y: fullFrame.midY - frame.minY)
                        .accessibilityHidden(true)
                    }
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
        let shape = RoundedRectangle(cornerRadius: 26)
        return ViewThatFits(in: .vertical) {
            panelContents(for: progress)
                .fixedSize(horizontal: false, vertical: true)

            ScrollViewReader { scroll in
                ScrollView {
                    panelContents(for: progress)
                }
                .onChange(of: progress.index, initial: true) { _, index in
                    if progress.isLast {
                        scroll.scrollTo("other-path", anchor: .bottom)
                    } else if index == 0 {
                        scroll.scrollTo("consequence-intro", anchor: .top)
                    } else {
                        scroll.scrollTo("consequence-step", anchor: .top)
                    }
                }
            }
            .clipShape(shape)
        }
        .background(VesumColors.surface.opacity(contrast == .increased ? 1 : 0.88), in: shape)
        .glassEffect(.regular, in: shape)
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
    let artwork: CGRect
    let wide: Bool
    let navigationInset: CGFloat

    var body: some View {
        GeometryReader { geometry in
            let origin = geometry.frame(in: .global).origin
            let rect = artwork.offsetBy(dx: -origin.x, dy: -origin.y)

            ZStack {
                terrain(for: choice, in: rect, size: geometry.size)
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
        }
        .allowsHitTesting(false)
    }

    private func terrain(for choice: DisposalChoice, in artwork: CGRect, size: CGSize) -> some View {
        let general = choice == .generalWaste
        let unit = artwork.height / 381
        let shift = wide ? 72.0 : 0
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: artwork.minX + (x + shift) * unit, y: artwork.minY + y * unit)
        }

        return ZStack {
            color(general ? 0xD6D5CB : 0xF7E2B0)

            Path { path in
                path.move(to: CGPoint(x: min(0, point(-100, 280).x), y: point(0, 290).y))
                path.addCurve(to: point(292, general ? 268 : 272),
                              control1: point(0, 238), control2: point(150, 250))
                path.addQuadCurve(to: CGPoint(x: size.width, y: point(0, 293).y),
                                  control: point(405, 265))
                path.addLine(to: CGPoint(x: size.width, y: size.height))
                path.addLine(to: CGPoint(x: 0, y: size.height))
                path.closeSubpath()
            }
            .fill(color(general ? 0x99A296 : 0xB7C4B0))

            if general {
                // Extend the dark hill beyond the SVG and all the way down to the safe area.
                Path { path in
                    let bottom = max(size.height, point(0, 381).y)
                    path.move(to: CGPoint(x: point(168, 381).x - (bottom - point(0, 381).y) * 0.45, y: bottom))
                    path.addQuadCurve(to: point(267, 279), control: point(205, 303))
                    path.addQuadCurve(to: CGPoint(x: max(size.width, point(460, 262).x), y: point(0, 262).y),
                                      control: point(335, 245))
                    path.addLine(to: CGPoint(x: max(size.width, point(460, 262).x), y: bottom))
                    path.closeSubpath()
                }
                .fill(color(0x7E8A7C))
            } else {
                Path { path in
                    path.move(to: CGPoint(x: min(0, point(-100, 330).x), y: point(0, 333).y))
                    path.addQuadCurve(to: CGPoint(x: size.width, y: point(0, 333).y),
                                      control: point(175, 299))
                    path.addLine(to: CGPoint(x: size.width, y: size.height))
                    path.addLine(to: CGPoint(x: 0, y: size.height))
                    path.closeSubpath()
                }
                .fill(color(0xA9B8A2))
            }
        }
    }

    private func color(_ hex: UInt32) -> Color {
        Color(red: Double((hex >> 16) & 255) / 255,
              green: Double((hex >> 8) & 255) / 255,
              blue: Double(hex & 255) / 255)
    }
}
