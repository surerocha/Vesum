import SwiftUI

struct ClosingIllustration: View {
    enum Scene {
        case scale, recovery, reuse, traces
    }

    let scene: Scene

    var body: some View {
        Canvas { context, size in
            let height: CGFloat = scene == .scale ? 210 : scene == .traces ? 90 : 118
            let scale = min(size.width / 320, size.height / height)
            var drawing = context
            drawing.translateBy(x: (size.width - 320 * scale) / 2, y: (size.height - height * scale) / 2)
            drawing.scaleBy(x: scale, y: scale)

            switch scene {
            case .scale:
                drawWaste(drawing)
            case .recovery:
                drawRecovery(drawing)
            case .reuse:
                drawReuse(drawing)
            case .traces:
                drawTraces(drawing)
            }
        }
        .aspectRatio(scene == .scale ? 320.0 / 210.0 : 320.0 / 118.0, contentMode: .fit)
        .accessibilityHidden(true)
    }

    private func drawWaste(_ drawing: GraphicsContext) {
        let ground = Path { path in
            path.move(to: CGPoint(x: 18, y: 146))
            path.addCurve(to: CGPoint(x: 137, y: 36), control1: CGPoint(x: 18, y: 78), control2: CGPoint(x: 78, y: 29))
            path.addCurve(to: CGPoint(x: 298, y: 124), control1: CGPoint(x: 214, y: 52), control2: CGPoint(x: 290, y: 35))
            path.addCurve(to: CGPoint(x: 172, y: 189), control1: CGPoint(x: 304, y: 180), control2: CGPoint(x: 248, y: 205))
            path.addQuadCurve(to: CGPoint(x: 18, y: 146), control: CGPoint(x: 35, y: 207))
            path.closeSubpath()
        }
        drawing.fill(ground, with: .color(VesumColors.forest))

        for (x, y, angle) in [(80.0, 104.0, -19.0), (210, 133, 15), (147, 152, -12)] {
            carton(object(drawing, x: x, y: y, angle: angle), color: VesumColors.warmYellow)
        }
        for (x, y, angle) in [(122.0, 77.0, 14.0), (258, 122, -14), (56, 150, 21)] {
            can(object(drawing, x: x, y: y, angle: angle))
        }
        painted(bag(in: CGRect(x: -25, y: -24, width: 50, height: 48)),
                in: object(drawing, x: 189, y: 79, angle: 13), color: VesumColors.sage)
        bottle(drawing, x: 112, y: 132, scale: 0.31, angle: -32)
        bottle(drawing, x: 228, y: 82, scale: 0.25, angle: 36)
        traces(drawing, points: [(33, 63, 11), (274, 55, 14), (296, 160, 10), (69, 195, 8)])
    }

    private func drawRecovery(_ drawing: GraphicsContext) {
        drawing.fill(Path(ellipseIn: CGRect(x: 24, y: 11, width: 268, height: 96)),
                     with: .color(VesumColors.warmYellow))
        let route = Path { path in
            path.move(to: CGPoint(x: 115, y: 76))
            path.addCurve(to: CGPoint(x: 251, y: 43), control1: CGPoint(x: 176, y: 96), control2: CGPoint(x: 195, y: 40))
        }
        drawing.stroke(route, with: .color(VesumColors.forest),
                       style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [3, 5]))
        painted(bag(in: CGRect(x: 48, y: 54, width: 49, height: 37)), in: drawing, color: VesumColors.terracotta)
        bottle(drawing, x: 136, y: 48, scale: 0.40, angle: -21)
        carton(object(drawing, x: 250, y: 38, angle: 9), color: VesumColors.sage)
    }

    private func drawReuse(_ drawing: GraphicsContext) {
        drawing.fill(Path(ellipseIn: CGRect(x: 24, y: 11, width: 268, height: 96)),
                     with: .color(VesumColors.sage))
        bottle(drawing, x: 92, y: 61, scale: 0.40, angle: -23)

        let arrow = Path { path in
            path.move(to: CGPoint(x: 136, y: 68))
            path.addQuadCurve(to: CGPoint(x: 183, y: 57), control: CGPoint(x: 159, y: 46))
            path.move(to: CGPoint(x: 171, y: 45))
            path.addLine(to: CGPoint(x: 183, y: 57))
            path.addLine(to: CGPoint(x: 168, y: 62))
        }
        drawing.stroke(arrow, with: .color(VesumColors.forest),
                       style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))

        let flask = object(drawing, x: 226, y: 58, angle: 12)
        painted(Path(roundedRect: CGRect(x: -18, y: -30, width: 36, height: 70), cornerRadius: 12),
                in: flask, color: VesumColors.terracotta)
        painted(Path(roundedRect: CGRect(x: -12, y: -39, width: 24, height: 13), cornerRadius: 4),
                in: flask, color: VesumColors.forest)
        flask.fill(Path(roundedRect: CGRect(x: -13, y: -8, width: 26, height: 18), cornerRadius: 4),
                   with: .color(VesumColors.warmYellow))
    }

    private func drawTraces(_ drawing: GraphicsContext) {
        traces(drawing, points: [(24, 62, 19), (63, 47, 24), (107, 68, 28),
                                 (143, 33, 35), (197, 51, 43), (253, 28, 50)])
    }

    private func traces(_ drawing: GraphicsContext, points: [(CGFloat, CGFloat, CGFloat)]) {
        for (index, point) in points.enumerated() {
            let (x, y, size) = point
            drawing.fill(Path(ellipseIn: CGRect(x: x, y: y, width: size, height: size)),
                         with: .color(index.isMultiple(of: 2) ? VesumColors.terracotta : VesumColors.sage))
        }
    }

    private func carton(_ drawing: GraphicsContext, color: Color) {
        let box = Path { path in
            path.move(to: CGPoint(x: -21, y: -14))
            path.addLines([CGPoint(x: 11, y: -22), CGPoint(x: 25, y: -13), CGPoint(x: 25, y: 15),
                           CGPoint(x: -7, y: 24), CGPoint(x: -21, y: 14)])
            path.closeSubpath()
        }
        painted(box, in: drawing, color: color)
        let folds = Path { path in
            path.move(to: CGPoint(x: -21, y: -14))
            path.addLines([CGPoint(x: -7, y: -5), CGPoint(x: 25, y: -13)])
            path.move(to: CGPoint(x: -7, y: -5))
            path.addLine(to: CGPoint(x: -7, y: 24))
        }
        drawing.stroke(folds, with: .color(VesumColors.forest), lineWidth: 2)
    }

    private func can(_ drawing: GraphicsContext) {
        painted(Path(roundedRect: CGRect(x: -14, y: -21, width: 28, height: 42), cornerRadius: 7),
                in: drawing, color: VesumColors.terracotta)
        painted(Path(ellipseIn: CGRect(x: -13, y: -21, width: 26, height: 9)),
                in: drawing, color: VesumColors.sage)
        drawing.fill(Path(CGRect(x: -11, y: -6, width: 22, height: 13)), with: .color(VesumColors.warmYellow))
    }

    private func bag(in bounds: CGRect) -> Path {
        Path { path in
            let x = bounds.midX
            let y = bounds.minY
            path.move(to: CGPoint(x: x - 6, y: y + 9))
            path.addLines([CGPoint(x: x - 9, y: y), CGPoint(x: x + 9, y: y), CGPoint(x: x + 6, y: y + 9)])
            path.addQuadCurve(to: CGPoint(x: x, y: bounds.maxY), control: CGPoint(x: bounds.maxX + 32, y: bounds.maxY))
            path.addQuadCurve(to: CGPoint(x: x - 6, y: y + 9), control: CGPoint(x: bounds.minX - 32, y: bounds.maxY))
            path.closeSubpath()
        }
    }

    private func object(_ drawing: GraphicsContext, x: CGFloat, y: CGFloat, angle: Double) -> GraphicsContext {
        var local = drawing
        local.translateBy(x: x, y: y)
        local.rotate(by: .degrees(angle))
        return local
    }

    private func bottle(_ drawing: GraphicsContext, x: CGFloat, y: CGFloat, scale: CGFloat, angle: Double) {
        var local = object(drawing, x: x, y: y, angle: angle)
        local.scaleBy(x: scale, y: scale)
        BottleArtwork.draw(in: local)
    }

    private func painted(_ path: Path, in drawing: GraphicsContext, color: Color) {
        drawing.fill(path, with: .color(color))
        drawing.stroke(path, with: .color(VesumColors.forest),
                       style: StrokeStyle(lineWidth: 2.5, lineJoin: .round))
    }
}
