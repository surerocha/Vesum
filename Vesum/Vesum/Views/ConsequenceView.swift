import SwiftUI

struct ConsequenceView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .title) private var titleSize = 25.0
    @AccessibilityFocusState(for: .voiceOver) private var focusedStep: Int?
    @State private var panelHeight: CGFloat = 0
    @State private var captionHeight: CGFloat = 0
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
            let lateral = size.width > size.height && size.width >= 650
            let panelWidth = lateral ? min(440, size.width * 0.40) : min(680, size.width - 24)
            let wide = size.width >= 600
            let ratio = (wide ? 506.0 : 362.0) / 381.0
            let freeHeight = lateral ? size.height : size.height - panelHeight
            let captionSpace = dynamicTypeSize.isAccessibilitySize ? captionHeight + 16 : 0
            let artRegionWidth = lateral ? size.width - panelWidth - 24 : size.width
            let fitsHeight = lateral || dynamicTypeSize.isAccessibilitySize
            let illustrationWidth = fitsHeight
                ? min(artRegionWidth, max(1, freeHeight - captionSpace) * ratio)
                : artRegionWidth
            let illustrationHeight = illustrationWidth / ratio
            let artTop = captionSpace + max(0, (freeHeight - captionSpace - illustrationHeight) / 2)
            let window = geometry.frame(in: .global)
            let artFrame = CGRect(x: (artRegionWidth - illustrationWidth) / 2,
                                  y: artTop, width: illustrationWidth, height: illustrationHeight)

            ZStack(alignment: .topLeading) {
                ConsequenceBackdrop(
                    choice: progress.choice,
                    artwork: artFrame.offsetBy(dx: window.minX, dy: window.minY),
                    wide: wide,
                    navigationInset: geometry.safeAreaInsets.top
                )
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.28), value: progress.choice)
                .ignoresSafeArea()
                .accessibilityHidden(true)

                ConsequencePath(
                    step: progress.step,
                    isAdvancing: isAdvancing,
                    reduceMotion: reduceMotion,
                    wide: wide,
                    departingBottle: departingBottle
                )
                .frame(width: artFrame.width, height: artFrame.height)
                .contentShape(Rectangle())
                .simultaneousGesture(stepSwipe)
                .position(x: artFrame.midX, y: artFrame.midY)

                sceneCaption
                    .frame(maxWidth: artRegionWidth - 32, alignment: .leading)
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { captionHeight = $0 }
                    .padding(.leading, 16)
                    .padding(.top, 8)

                panel(maxHeight: size.height * (lateral ? 0.94 : 0.72))
                    .frame(width: panelWidth)
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { panelHeight = $0 }
                    .padding(lateral ? .trailing : .bottom, 12)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: lateral ? .trailing : .bottom)
            }
            .frame(width: size.width, height: size.height)
        }
        .foregroundStyle(VesumColors.textPrimary)
        .focusable()
        .onKeyPress(keys: [.leftArrow, .rightArrow]) { press in
            moveStep(forward: press.key == .rightArrow) ? .handled : .ignored
        }
        .onChange(of: progress.index) { _, index in focusedStep = index }
        .tint(VesumColors.textPrimary)
        .toolbarBackground(.hidden, for: .navigationBar)
        .sensoryFeedback(trigger: progress.index) { previous, current in
            current > previous && progress.isLast ? .impact(weight: .light) : .selection
        }
        .tint(VesumColors.textPrimary)
        .vesumNavigationBar()
    }

    private var sceneCaption: some View {
        Text(progress.step.sceneCaption)
            .font(.system(.subheadline, design: .rounded, weight: .bold))
            .foregroundStyle(VesumColors.forest)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(VesumColors.ivory, in: RoundedRectangle(cornerRadius: 16))
    }

    private func panel(maxHeight: CGFloat) -> some View {
        let shape = RoundedRectangle(cornerRadius: 26)
        return Group {
            if dynamicTypeSize.isAccessibilitySize {
                ScrollViewReader { scroll in
                    ScrollView {
                        panelContents
                    }
                    .frame(maxHeight: maxHeight)
                    .clipShape(shape)
                    .onChange(of: progress.index) { _, _ in
                        scroll.scrollTo("consequence-step", anchor: .top)
                    }
                }
            } else {
                panelContents
            }
        }
        .background(VesumColors.surface.opacity(contrast == .increased ? 1 : 0.88), in: shape)
        .glassEffect(.regular, in: shape)
    }

    private var panelContents: some View {
        VStack(alignment: .leading, spacing: VesumSpacing.small) {
            introduction
            stepContent.id("consequence-step")
            actions
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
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
                Button {
                    isAdvancing = true
                    progress = ConsequenceProgress(choice: progress.choice.other)
                    onTryOtherPath()
                } label: {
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
