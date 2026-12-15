import SwiftUI

struct CollectiveReveal: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var phaseFeedback = 0
    @State private var revealPhase = RevealPhase.bottle
    @ScaledMetric(relativeTo: .title) private var titleSize = 28.0

    let titleFocus: AccessibilityFocusState<AccumulationMoment?>.Binding
    let onContinue: () -> Void

    var body: some View {
        GeometryReader { geometry in
            let layout = VesumSceneLayout(viewport: geometry.size)
            let roomy = layout.balancesVertically
            let fillPortrait = geometry.size.width < 600 && geometry.size.height >= 560
                && !dynamicTypeSize.isAccessibilitySize
            let contentWidth = layout.columnWidth(compact: 362, wide: roomy ? 610 : 362)
            let heightFraction = dynamicTypeSize.isAccessibilitySize ? 0.48 : 0.68
            let illustrationWidth = min(contentWidth, max(180, geometry.size.height * heightFraction))

            ScrollView {
                VStack(alignment: .leading, spacing: roomy ? VesumSpacing.large : VesumSpacing.medium) {
                    Text("You're not the only one.")
                        .font(.system(size: titleSize, weight: .black, design: .rounded))
                        .tracking(-0.84)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityFocused(titleFocus, equals: .reveal)
                        .fixedSize(horizontal: false, vertical: true)

                    communityIllustration(width: illustrationWidth)
                        .frame(maxWidth: .infinity)

                    Text("And many others, every day.")
                        .font(.system(.headline, design: .rounded, weight: .semibold))
                        .foregroundStyle(VesumColors.warmYellow)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity)

                    if fillPortrait {
                        Spacer(minLength: 0)
                    }

                    advanceButton
                }
                .vesumContentWidth(contentWidth, inset: layout.horizontalInset)
                .padding(.top, VesumSpacing.small)
                .padding(.bottom, VesumSpacing.medium)
                .frame(maxWidth: .infinity, minHeight: fillPortrait ? geometry.size.height : layout.minimumHeight)
            }
            .vesumScrollBehavior()
        }
        .foregroundStyle(VesumColors.ivory)
        .background(VesumColors.forest.ignoresSafeArea())
        .tint(VesumColors.ivory)
    }

    private enum RevealPhase: Equatable {
        case bottle, person, neighbors, community
    }

    private func communityIllustration(width: CGFloat) -> some View {
        let phase = reduceMotion ? .community : revealPhase
        let unit = width / 400
        let fullyOpen = phase == .neighbors || phase == .community

        return ZStack {
            Color(.collectiveArtworkBackground)

            crowdLayer(isOuter: false)
                .scaleEffect(fullyOpen ? 1 : 0.78)
                .opacity(fullyOpen ? 1 : 0)
                .animation(reduceMotion ? nil : .spring(response: 0.56, dampingFraction: 0.80), value: fullyOpen)
            crowdLayer(isOuter: true)
                .scaleEffect(phase == .community ? 1 : 0.84)
                .opacity(phase == .community ? 1 : 0)
                .animation(reduceMotion ? nil : .spring(response: 0.53, dampingFraction: 0.83),
                           value: phase == .community)

            highlightHalo
                .frame(width: unit * (phase == .bottle ? 350 : fullyOpen ? 106 : 214))

            if phase == .bottle {
                Canvas { context, size in
                    var bottle = context
                    bottle.translateBy(x: size.width / 2, y: size.height / 2)
                    bottle.rotate(by: .degrees(9))
                    bottle.scaleBy(x: unit * 0.68, y: unit * 0.68)
                    BottleArtwork.draw(in: bottle)
                }
                .transition(.opacity)
            } else {
                highlightedPerson
                    .frame(width: 70 * unit, height: 104 * unit)
                    .scaleEffect(fullyOpen ? 1 : 1.85)
                    .transition(.opacity)
            }
        }
        .frame(width: width, height: width * 1.24)
        .clipShape(RoundedRectangle(cornerRadius: width * 32 / 362, style: .circular))
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isImage)
        .accessibilityLabel("A community of people holding bottles. The person in the center is highlighted and labeled you.")
        .sensoryFeedback(.impact(weight: .light), trigger: phaseFeedback)
        .task(id: reduceMotion) {
            if reduceMotion {
                if revealPhase != .community {
                    phaseFeedback += 1
                }
                revealPhase = .community
                return
            }
            guard revealPhase != .community else { return }

            do {
                try await Task.sleep(for: .milliseconds(240))
                withAnimation(.easeInOut(duration: 0.38)) { revealPhase = .person }
                phaseFeedback += 1
                try await Task.sleep(for: .milliseconds(440))
                withAnimation(.easeInOut(duration: 0.70)) { revealPhase = .neighbors }
                phaseFeedback += 1
                try await Task.sleep(for: .milliseconds(310))
                withAnimation(.easeOut(duration: 0.58)) { revealPhase = .community }
                phaseFeedback += 1
            } catch {
                // Leaving the reveal cancels the visual sequence.
            }
        }
    }

    private var highlightHalo: some View {
        Canvas { context, size in
            // Sample a solid patch of the original halo to match the portrait's color.
            let artwork = context.resolve(Image(.collectiveCrowd))
            let scale = size.width / 2
            var halo = context
            halo.clip(to: Path(ellipseIn: CGRect(origin: .zero, size: size)))
            halo.scaleBy(x: scale, y: scale)
            halo.translateBy(x: -157, y: -159)
            halo.draw(artwork, in: CGRect(x: 0, y: 0, width: 400, height: 400))
        }
        .aspectRatio(1, contentMode: .fit)
    }

    private var highlightedPerson: some View {
        Canvas { context, size in
            let unit = size.width / 70
            let artwork = context.resolve(Image(.collectiveCrowd))
            let portrait = CGRect(x: 155, y: 146, width: 52, height: 70)
            drawPortrait(portrait, at: CGPoint(x: size.width / 2, y: size.height * 0.59),
                         scale: unit, artwork: artwork, in: context)

            let label = Path(roundedRect: CGRect(x: size.width / 2 - 19 * unit, y: 4 * unit,
                                                 width: 38 * unit, height: 17 * unit), cornerRadius: 8 * unit)
            context.fill(label, with: .color(VesumColors.forest))
            context.draw(Text("you").font(.system(size: 12 * unit, weight: .bold, design: .rounded))
                .foregroundStyle(VesumColors.ivory), at: CGPoint(x: size.width / 2, y: 12.5 * unit))
        }
    }

    private func crowdLayer(isOuter: Bool) -> some View {
        Canvas { context, size in
            let artwork = context.resolve(Image(.collectiveCrowd))
            let portraits = [
                CGRect(x: 95, y: 6, width: 50, height: 70),
                CGRect(x: 192, y: 11, width: 52, height: 74),
                CGRect(x: 266, y: 25, width: 49, height: 79),
                CGRect(x: 215, y: 218, width: 48, height: 69)
            ]
            let positions: [CGPoint] = isOuter ? [
                CGPoint(x: 37, y: 43), CGPoint(x: 112, y: 57), CGPoint(x: 189, y: 39),
                CGPoint(x: 266, y: 56), CGPoint(x: 357, y: 43),
                CGPoint(x: 36, y: 166), CGPoint(x: 364, y: 183),
                CGPoint(x: 35, y: 252), CGPoint(x: 366, y: 270),
                CGPoint(x: 36, y: 340), CGPoint(x: 362, y: 353),
                CGPoint(x: 43, y: 439), CGPoint(x: 121, y: 454), CGPoint(x: 203, y: 431),
                CGPoint(x: 288, y: 452), CGPoint(x: 362, y: 433)
            ] : [
                CGPoint(x: 70, y: 111), CGPoint(x: 154, y: 119), CGPoint(x: 240, y: 108),
                CGPoint(x: 322, y: 124), CGPoint(x: 103, y: 185), CGPoint(x: 290, y: 191),
                CGPoint(x: 119, y: 262), CGPoint(x: 281, y: 265),
                CGPoint(x: 90, y: 337), CGPoint(x: 169, y: 339), CGPoint(x: 239, y: 325),
                CGPoint(x: 313, y: 334), CGPoint(x: 100, y: 397), CGPoint(x: 283, y: 396)
            ]
            let unit = size.width / 400
            let scales: [CGFloat] = [0.69, 0.73, 0.67, 0.71]

            for (index, position) in positions.enumerated() {
                let variation = (index + (isOuter ? 1 : 0)) % portraits.count
                drawPortrait(portraits[variation], at: CGPoint(x: position.x * unit, y: position.y * unit),
                             scale: unit * scales[variation], artwork: artwork, in: context)
            }
        }
    }

    private func drawPortrait(
        _ portrait: CGRect, at center: CGPoint, scale: CGFloat,
        artwork: GraphicsContext.ResolvedImage, in context: GraphicsContext
    ) {
        var drawing = context
        drawing.translateBy(x: center.x, y: center.y)
        drawing.scaleBy(x: scale, y: scale)
        drawing.translateBy(x: -portrait.midX, y: -portrait.midY)
        drawing.clip(to: Path(portrait))
        drawing.draw(artwork, in: CGRect(x: 0, y: 0, width: 400, height: 400))
    }

    private var advanceButton: some View {
        Button(action: onContinue) {
            Text("See how it adds up")
                .fixedSize(horizontal: false, vertical: true)
            .font(.system(.headline, design: .rounded, weight: .bold))
            .frame(maxWidth: .infinity, minHeight: 44)
        }
        .vesumActionStyle(primary: true)
        .keyboardShortcut(.defaultAction)
        .tint(VesumColors.warmYellow)
        .foregroundStyle(VesumColors.forest)
    }
}
