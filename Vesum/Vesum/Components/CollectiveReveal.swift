import SwiftUI

struct CollectiveReveal: View {
    let expanded: Bool
    let reduceMotion: Bool

    var body: some View {
        ZStack {
            BottleIllustration()
                .frame(width: 176)
                .scaleEffect(expanded && !reduceMotion ? 0.54 : 1)

            if expanded {
                HStack {
                    PersonIllustration(shirt: VesumColors.terracotta)
                    Spacer(minLength: 74)
                    PersonIllustration(shirt: VesumColors.sage)
                }
                .frame(maxWidth: 330)
                .padding(.horizontal, VesumSpacing.medium)
                .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 166)
        .accessibilityHidden(true)
    }
}

private struct PersonIllustration: View {
    let shirt: Color

    var body: some View {
        Canvas { context, size in
            var portrait = context
            portrait.scaleBy(x: size.width / 90, y: size.height / 90)

            let body = Path { path in
                path.move(to: CGPoint(x: 8, y: 81))
                path.addQuadCurve(to: CGPoint(x: 42, y: 47), control: CGPoint(x: 10, y: 47))
                path.addQuadCurve(to: CGPoint(x: 76, y: 81), control: CGPoint(x: 73, y: 47))
                path.closeSubpath()
            }
            let face = Path(ellipseIn: CGRect(x: 24, y: 15, width: 36, height: 40))
            portrait.fill(body, with: .color(shirt))
            portrait.stroke(body, with: .color(VesumColors.forest), style: StrokeStyle(lineWidth: 2.5, lineJoin: .round))
            portrait.fill(face, with: .color(VesumColors.warmYellow))
            portrait.stroke(face, with: .color(VesumColors.forest), lineWidth: 2.5)

            let hair = Path { path in
                path.move(to: CGPoint(x: 23, y: 32))
                path.addQuadCurve(to: CGPoint(x: 42, y: 12), control: CGPoint(x: 23, y: 12))
                path.addQuadCurve(to: CGPoint(x: 61, y: 31), control: CGPoint(x: 61, y: 12))
                path.addQuadCurve(to: CGPoint(x: 39, y: 24), control: CGPoint(x: 49, y: 33))
                path.addQuadCurve(to: CGPoint(x: 23, y: 32), control: CGPoint(x: 32, y: 30))
                path.closeSubpath()
            }
            portrait.fill(hair, with: .color(VesumColors.forest))
            for x in [34.0, 48.0] {
                portrait.fill(Path(ellipseIn: CGRect(x: x, y: 35, width: 3, height: 3)),
                              with: .color(VesumColors.forest))
            }

            var bottle = portrait
            bottle.translateBy(x: 69, y: 62)
            bottle.rotate(by: .degrees(13))
            bottle.scaleBy(x: 0.26, y: 0.26)
            BottleArtwork.draw(in: bottle)
        }
        .frame(width: 86, height: 86)
    }
}
