import SwiftUI

struct CollectiveReveal: View {
    let titleFocus: AccessibilityFocusState<AccumulationMoment?>.Binding
    let onContinue: () -> Void

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(alignment: .leading, spacing: VesumSpacing.medium) {
                    Text("You're not the only one.")
                        .font(VesumTypography.title)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityFocused(titleFocus, equals: .reveal)
                        .fixedSize(horizontal: false, vertical: true)

                    CrowdIllustration()
                        .frame(maxWidth: 520)
                        .frame(maxWidth: .infinity)

                    Text("And many others, every day.")
                        .font(VesumTypography.question)
                        .fixedSize(horizontal: false, vertical: true)

                    advanceButton
                }
                .frame(maxWidth: 520, alignment: .leading)
                .padding(VesumSpacing.large)
                .frame(maxWidth: .infinity)
                .frame(minHeight: geometry.size.height)
            }
        }
        .foregroundStyle(VesumColors.ivory)
        .background(VesumColors.forest.ignoresSafeArea(edges: .bottom))
    }

    private var advanceButton: some View {
        Button(action: onContinue) {
            Text("See how it adds up")
                .font(.headline)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.capsule)
        .tint(VesumColors.warmYellow)
        .foregroundStyle(VesumColors.forest)
    }
}

private struct CrowdIllustration: View {
    private let people: [Portrait] = [
        .init(x: 58, y: 89, shirt: VesumColors.sage, skin: .ivory, hair: .bun, bottle: true),
        .init(x: 147, y: 74, shirt: VesumColors.terracotta, skin: .terracotta, hair: .curly),
        .init(x: 256, y: 77, shirt: VesumColors.warmYellow, skin: .ivory, hair: .short, bottle: true),
        .init(x: 342, y: 94, shirt: VesumColors.forest, skin: .terracotta, hair: .long),
        .init(x: 54, y: 211, shirt: VesumColors.terracotta, skin: .ivory, hair: .long, bottle: true),
        .init(x: 124, y: 219, shirt: VesumColors.warmYellow, skin: .terracotta, hair: .short),
        .init(x: 280, y: 209, shirt: VesumColors.sage, skin: .terracotta, hair: .bun),
        .init(x: 348, y: 218, shirt: VesumColors.warmYellow, skin: .ivory, hair: .curly, bottle: true),
        .init(x: 58, y: 334, shirt: VesumColors.forest, skin: .terracotta, hair: .curly),
        .init(x: 152, y: 330, shirt: VesumColors.sage, skin: .ivory, hair: .short, bottle: true),
        .init(x: 248, y: 335, shirt: VesumColors.terracotta, skin: .terracotta, hair: .long),
        .init(x: 342, y: 328, shirt: VesumColors.forest, skin: .ivory, hair: .bun, bottle: true)
    ]

    var body: some View {
        Canvas { context, size in
            var artwork = context
            artwork.scaleBy(x: size.width / 400, y: size.height / 400)

            for (x, y, diameter) in [(28.0, 122.0, 6.0), (99, 128, 8), (302, 131, 7),
                                     (368, 151, 5), (27, 268, 7), (108, 286, 5),
                                     (205, 374, 7), (286, 274, 6), (361, 282, 8)] {
                artwork.fill(Path(ellipseIn: CGRect(x: x, y: y, width: diameter, height: diameter)),
                             with: .color(VesumColors.terracotta))
            }

            let highlight = Path(ellipseIn: CGRect(x: 150, y: 148, width: 100, height: 105))
            artwork.fill(highlight, with: .color(VesumColors.warmYellow))
            artwork.stroke(highlight, with: .color(VesumColors.forest), lineWidth: 2)

            for person in people {
                draw(person, in: artwork)
            }

            draw(.init(x: 200, y: 206, shirt: VesumColors.forest, skin: .ivory, hair: .curly, bottle: true),
                 in: artwork, scale: 1.15)

            let marker = Path(roundedRect: CGRect(x: 176, y: 140, width: 48, height: 25), cornerRadius: 12)
            artwork.fill(marker, with: .color(VesumColors.forest))
            artwork.draw(Text("you").font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(VesumColors.ivory), at: CGPoint(x: 200, y: 152))
        }
        .aspectRatio(1, contentMode: .fit)
        .background(VesumColors.ivory, in: RoundedRectangle(cornerRadius: 32))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Illustration of many people with disposable bottles. The person in the center is highlighted and labeled you.")
        .accessibilityAddTraits(.isImage)
    }

    private func draw(_ person: Portrait, in artwork: GraphicsContext, scale: CGFloat = 1) {
        var portrait = artwork
        portrait.translateBy(x: person.x, y: person.y)
        portrait.scaleBy(x: scale, y: scale)

        let ink = VesumColors.forest
        if person.hair == .long {
            portrait.fill(Path(roundedRect: CGRect(x: -22, y: -37, width: 44, height: 58), cornerRadius: 20),
                          with: .color(ink))
        } else if person.hair == .bun {
            portrait.fill(Path(ellipseIn: CGRect(x: -10, y: -49, width: 20, height: 23)), with: .color(ink))
        }

        let shirt = Path { path in
            path.move(to: CGPoint(x: -30, y: 34))
            path.addQuadCurve(to: CGPoint(x: -9, y: 4), control: CGPoint(x: -30, y: 10))
            path.addQuadCurve(to: CGPoint(x: 9, y: 4), control: CGPoint(x: 0, y: 15))
            path.addQuadCurve(to: CGPoint(x: 30, y: 34), control: CGPoint(x: 30, y: 10))
            path.addQuadCurve(to: CGPoint(x: -30, y: 34), control: CGPoint(x: 0, y: 42))
            path.closeSubpath()
        }
        portrait.fill(shirt, with: .color(person.shirt))
        portrait.stroke(shirt, with: .color(ink), lineWidth: 1.5)

        let skin = person.skin == .ivory ? VesumColors.ivory : VesumColors.terracotta
        let face = Path(ellipseIn: CGRect(x: -16, y: -32, width: 32, height: 38))
        portrait.fill(face, with: .color(skin))
        portrait.stroke(face, with: .color(ink), lineWidth: 1.5)

        if person.hair == .curly {
            for x: CGFloat in [-16, -7, 3, 12] {
                portrait.fill(Path(ellipseIn: CGRect(x: x - 4, y: -36, width: 12, height: 14)), with: .color(ink))
            }
        } else {
            let fringe = Path { path in
                path.move(to: CGPoint(x: -18, y: -18))
                path.addQuadCurve(to: CGPoint(x: 16, y: -26), control: CGPoint(x: -17, y: -48))
                path.addQuadCurve(to: CGPoint(x: 1, y: -25), control: CGPoint(x: 12, y: -16))
                path.addQuadCurve(to: CGPoint(x: -18, y: -18), control: CGPoint(x: -9, y: -17))
                path.closeSubpath()
            }
            portrait.fill(fringe, with: .color(ink))
        }

        for x: CGFloat in [-7, 6] {
            portrait.fill(Path(ellipseIn: CGRect(x: x, y: -15, width: 2.5, height: 3)), with: .color(ink))
        }
        let smile = Path { path in
            path.move(to: CGPoint(x: -3, y: -7))
            path.addQuadCurve(to: CGPoint(x: 4, y: -7), control: CGPoint(x: 0, y: -2))
        }
        portrait.stroke(smile, with: .color(ink), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))

        if person.bottle {
            portrait.translateBy(x: 23, y: 18)
            portrait.rotate(by: .degrees(17))
            portrait.scaleBy(x: 0.17, y: 0.17)
            BottleArtwork.draw(in: portrait)
        }
    }

    private struct Portrait {
        enum Skin { case ivory, terracotta }
        enum Hair { case short, long, curly, bun }

        let x: CGFloat
        let y: CGFloat
        let shirt: Color
        let skin: Skin
        let hair: Hair
        var bottle = false
    }
}
