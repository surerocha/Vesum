import SwiftUI

struct BottleCluster: View {
    let simulation: WasteSimulation
    let reduceMotion: Bool

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 6)

    var body: some View {
        // Keep the field stable so the controls never move while the count changes.
        ZStack {
            UnevenRoundedRectangle(
                topLeadingRadius: 42, bottomLeadingRadius: 28,
                bottomTrailingRadius: 54, topTrailingRadius: 32
            )
            .fill(VesumColors.surface)

            if simulation.totalBottles == 1 {
                Canvas { context, size in
                    var bottle = context
                    bottle.translateBy(x: size.width / 2, y: size.height / 2)
                    bottle.rotate(by: .degrees(-12))
                    bottle.scaleBy(x: 0.48, y: 0.48)
                    BottleArtwork.draw(in: bottle)
                }
                .transition(.opacity)
            } else {
                LazyVGrid(columns: columns, spacing: 4) {
                    ForEach(0..<simulation.groupCount, id: \.self) { _ in
                        BottleTile(unit: simulation.bottlesPerGroup)
                            .transition(.opacity)
                    }
                }
                .id(simulation.bottlesPerGroup)
                .transition(.opacity)
                .padding(.horizontal, VesumSpacing.medium)
            }
        }
        .frame(height: 166)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.20), value: simulation)
        .accessibilityHidden(true)
    }
}

private struct BottleTile: View {
    let unit: Int

    var body: some View {
        Canvas { context, size in
            if unit == 1 {
                drawBottle(in: context, x: size.width / 2, y: size.height / 2, scale: 0.13)
            } else {
                let badge = Path(roundedRect: CGRect(origin: .zero, size: size).insetBy(dx: 2, dy: 1), cornerRadius: 7)
                context.fill(badge, with: .color(unit == 10 ? VesumColors.sage : VesumColors.warmYellow))
                context.stroke(badge, with: .color(VesumColors.forest),
                               style: StrokeStyle(lineWidth: 1, dash: unit == 10 ? [2, 2] : []))

                for offset in [-0.22, 0, 0.22] {
                    drawBottle(in: context, x: size.width * (0.5 + offset), y: size.height / 2,
                               scale: min(size.width * 0.002, 0.10))
                }
            }
        }
        .frame(height: 26)
    }

    private func drawBottle(in context: GraphicsContext, x: CGFloat, y: CGFloat, scale: CGFloat) {
        var bottle = context
        bottle.translateBy(x: x, y: y)
        bottle.scaleBy(x: scale, y: scale)
        BottleArtwork.draw(in: bottle)
    }
}
