import SwiftUI

struct BottleIllustration: View {
    var body: some View {
        Canvas { context, size in
            var scene = context
            scene.scaleBy(x: size.width / 300, y: size.height / 250)

            let backdrop = Path { path in
                path.move(to: CGPoint(x: 38, y: 120))
                path.addCurve(to: CGPoint(x: 166, y: 22), control1: CGPoint(x: 46, y: 48), control2: CGPoint(x: 102, y: 18))
                path.addCurve(to: CGPoint(x: 266, y: 153), control1: CGPoint(x: 245, y: 27), control2: CGPoint(x: 285, y: 81))
                path.addCurve(to: CGPoint(x: 116, y: 227), control1: CGPoint(x: 247, y: 226), control2: CGPoint(x: 188, y: 250))
                path.addQuadCurve(to: CGPoint(x: 38, y: 120), control: CGPoint(x: 28, y: 204))
                path.closeSubpath()
            }
            scene.fill(backdrop, with: .color(VesumColors.warmYellow))

            for trace in [
                CGRect(x: 37, y: 41, width: 14, height: 14),
                CGRect(x: 248, y: 29, width: 9, height: 9),
                CGRect(x: 263, y: 200, width: 17, height: 17),
                CGRect(x: 21, y: 182, width: 8, height: 8)
            ] {
                scene.fill(Path(ellipseIn: trace), with: .color(VesumColors.terracotta))
            }

            scene.translateBy(x: 150, y: 125)
            scene.rotate(by: .degrees(-16))

            BottleArtwork.draw(in: scene)
        }
        .aspectRatio(300.0 / 250.0, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

// Drawn around the origin so the same artwork can be used at any scale.
enum BottleArtwork {
    static func draw(in scene: GraphicsContext) {
        let bottle = Path { path in
            path.move(to: CGPoint(x: -18, y: -81))
            path.addLine(to: CGPoint(x: 18, y: -81))
            path.addLine(to: CGPoint(x: 18, y: -60))
            path.addQuadCurve(to: CGPoint(x: 42, y: -27), control: CGPoint(x: 42, y: -48))
            path.addLine(to: CGPoint(x: 42, y: 75))
            path.addQuadCurve(to: CGPoint(x: 27, y: 91), control: CGPoint(x: 42, y: 91))
            path.addLine(to: CGPoint(x: -27, y: 91))
            path.addQuadCurve(to: CGPoint(x: -42, y: 75), control: CGPoint(x: -42, y: 91))
            path.addLine(to: CGPoint(x: -42, y: -27))
            path.addQuadCurve(to: CGPoint(x: -18, y: -60), control: CGPoint(x: -42, y: -48))
            path.closeSubpath()
        }
        scene.fill(bottle, with: .color(VesumColors.sage))

        let label = Path(CGRect(x: -42, y: -18, width: 84, height: 48))
        scene.fill(label, with: .color(VesumColors.forest))
        let mark = Path(ellipseIn: CGRect(x: -10, y: -4, width: 20, height: 20))
        scene.fill(mark, with: .color(VesumColors.warmYellow))
        scene.stroke(bottle, with: .color(VesumColors.forest), style: StrokeStyle(lineWidth: 3, lineJoin: .round))

        let cap = Path(roundedRect: CGRect(x: -22, y: -96, width: 44, height: 19), cornerRadius: 5)
        scene.fill(cap, with: .color(VesumColors.terracotta))
        scene.stroke(cap, with: .color(VesumColors.forest), lineWidth: 3)

        let ridges = Path { path in
            for y in [46.0, 61.0, 76.0] {
                path.move(to: CGPoint(x: -27, y: y))
                path.addQuadCurve(to: CGPoint(x: 27, y: y), control: CGPoint(x: 0, y: y + 7))
            }
        }
        scene.stroke(ridges, with: .color(VesumColors.forest), style: StrokeStyle(lineWidth: 2, lineCap: .round))
    }
}
