import SwiftUI

struct ClosingIllustration: View, Animatable {
    enum Scene {
        case scale, recovery, reuse, traces
    }

    let scene: Scene
    var revealProgress: Double = 1
    var motionTime: TimeInterval? = nil

    var animatableData: Double {
        get { revealProgress }
        set { revealProgress = newValue }
    }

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
        // Stagger the layers of the illustration without encoding quantities.
        func layer(start: Double, rise: CGFloat = 5) -> GraphicsContext {
            var layer = drawing
            let fraction = min(1, max(0, (revealProgress - start) / 0.34))
            layer.opacity = fraction * fraction * (3 - 2 * fraction)
            layer.translateBy(x: 0, y: rise * (1 - layer.opacity))
            return layer
        }

        func floating(_ context: GraphicsContext, x: CGFloat, y: CGFloat, angle: Double, phase: Double) -> GraphicsContext {
            guard let time = motionTime else { return object(context, x: x, y: y, angle: angle) }
            let wave = time * 1.35 + phase
            return object(context, x: x + 1.3 * cos(time * 0.85 + phase),
                          y: y + 3 * sin(wave), angle: angle + 2 * sin(time + phase))
        }

        let base = layer(start: 0, rise: 0)
        base.fill(ground, with: .color(VesumColors.sage.opacity(0.42)))
        let back = layer(start: 0.12)
        carton(floating(back, x: 75, y: 105, angle: -14, phase: 0.4), color: VesumColors.warmYellow)
        can(floating(back, x: 133, y: 68, angle: 13, phase: 2.1))
        painted(bag(in: CGRect(x: -25, y: -24, width: 50, height: 48)),
                in: floating(layer(start: 0.23), x: 189, y: 80, angle: 13, phase: 4.2), color: VesumColors.sage)
        can(floating(layer(start: 0.27), x: 254, y: 120, angle: -14, phase: 1.2))

        let front = layer(start: 0.39)
        carton(floating(front, x: 153, y: 149, angle: -8, phase: 3.4), color: VesumColors.terracotta)
        carton(floating(front, x: 210, y: 138, angle: 15, phase: 0.8), color: VesumColors.warmYellow)
        can(floating(front, x: 55, y: 153, angle: 21, phase: 4.7))

        let details = layer(start: 0.66)
        let pet = details.resolve(Image(.simulationBottle))
        for (x, y, angle, phase) in [(109.0, 125.0, -25.0, 1.5), (232, 65, 29, 5.3)] {
            let local = floating(details, x: x, y: y, angle: angle, phase: phase)
            local.draw(pet, in: CGRect(x: -15, y: -35, width: 30, height: 70))
        }
        var dots = details
        if let time = motionTime {
            dots.translateBy(x: 2 * sin(time * 0.8), y: 4 * cos(time * 1.1))
        }
        traces(dots, points: [(33, 63, 9), (274, 55, 12), (296, 160, 8), (69, 195, 6)])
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
        drawing.fill(Path(ellipseIn: CGRect(x: 26, y: 21, width: 116, height: 77)),
                     with: .color(VesumColors.warmYellow))
        drawing.fill(Path(ellipseIn: CGRect(x: 170, y: 8, width: 125, height: 102)),
                     with: .color(VesumColors.sage))
        bottle(drawing, x: 85, y: 59, scale: 0.38, angle: -15)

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
