import SwiftUI

struct BottleCluster: View {
    @State private var revealStart: Date?

    let simulation: WasteSimulation
    let reduceMotion: Bool

    private let tileDuration = 0.18
    private let maximumStagger = 0.46
    private let groupSize = CGSize(width: 42, height: 31)

    var body: some View {
        VStack(alignment: .trailing, spacing: 0) {
            if simulation.bottlesPerGroup > 1 {
                Text("\(simulation.bottlesPerGroup) per group")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(VesumColors.warmYellow)
                    .multilineTextAlignment(.trailing)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel("Each group represents \(simulation.bottlesPerGroup) bottles")
                    .padding(.horizontal, 14)
                    .padding(.top, VesumSpacing.small)
            }

            TimelineView(.animation(paused: revealStart == nil || reduceMotion)) { timeline in
                let elapsed = revealStart.map { timeline.date.timeIntervalSince($0) }
                bottles(elapsed: reduceMotion ? nil : elapsed)
            }
            .frame(height: 160)
            .accessibilityHidden(true)
        }
        .background(VesumColors.ivory.opacity(0.07), in: RoundedRectangle(cornerRadius: 22))
        .overlay {
            RoundedRectangle(cornerRadius: 22)
                .strokeBorder(VesumColors.ivory.opacity(0.14))
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
        .onChange(of: simulation) {
            revealStart = reduceMotion ? nil : .now
        }
        .onChange(of: reduceMotion) {
            if reduceMotion {
                revealStart = nil
            }
        }
        .task(id: revealStart) {
            guard revealStart != nil else { return }
            try? await Task.sleep(for: .seconds(maximumStagger + tileDuration))
            guard !Task.isCancelled else { return }
            revealStart = nil
        }
    }

    private func bottles(elapsed: TimeInterval?) -> some View {
        Canvas { context, size in
            guard size.width >= 120 else { return }
            let count = simulation.groupCount
            let grouped = simulation.bottlesPerGroup > 1
            let columns = count <= 7 ? count : max(1, min(8, Int((size.width - 16) / 32)))
            let rows = (count + columns - 1) / columns
            let rowHeight = min((size.height - 20) / CGFloat(rows), 92)
            let cellWidth = min((size.width - 16) / CGFloat(columns), grouped ? 46 : rowHeight * 0.54)
            let artwork = context.resolve(Image(.simulationBottle))
            let group = context.resolveSymbol(id: simulation.bottlesPerGroup)

            let stagger = min(0.045, maximumStagger / Double(max(count - 1, 1)))
            for index in 0..<count {
                let progress = elapsed.map {
                    min(1, max(0, ($0 - Double(index) * stagger) / tileDuration))
                } ?? 1
                guard progress > 0 else { break }
                let eased = 1 - pow(1 - progress, 3)
                let row = index / columns
                let rowCount = min(columns, count - row * columns)
                let x = size.width / 2 + (CGFloat(index % columns) - CGFloat(rowCount - 1) / 2) * cellWidth
                let y = size.height / 2 + (CGFloat(row) - CGFloat(rows - 1) / 2) * rowHeight

                var tile = context
                tile.opacity = eased
                tile.translateBy(x: x, y: y + (1 - eased) * 4)
                let scale = 0.92 + 0.08 * eased
                tile.scaleBy(x: scale, y: scale)

                if let group {
                    tile.scaleBy(x: (cellWidth - 4) / groupSize.width,
                                 y: min(rowHeight - 5, groupSize.height) / groupSize.height)
                    tile.draw(group, at: .zero)
                } else {
                    let width = min(cellWidth - 3, (rowHeight - 4) * artwork.size.width / artwork.size.height)
                    draw(artwork, in: tile, x: 0, y: 0, width: width)
                }
            }
        } symbols: {
            if simulation.bottlesPerGroup > 1 {
                groupArtwork(unit: simulation.bottlesPerGroup)
                    .tag(simulation.bottlesPerGroup)
            }
        }
    }

    private func groupArtwork(unit: Int) -> some View {
        Canvas { context, size in
            let bounds = CGRect(origin: .zero, size: size).insetBy(dx: 0.5, dy: 0.5)
            let crate = Path(roundedRect: bounds, cornerRadius: 6)
            context.fill(crate, with: .color(VesumColors.ivory.opacity(0.10)))
            context.stroke(crate, with: .color(VesumColors.warmYellow.opacity(0.8)), lineWidth: 0.75)

            let columns = unit == 10 ? 5 : 10
            let rows = (unit + columns - 1) / columns
            let grid = bounds.insetBy(dx: 3, dy: 3)
            let cell = CGSize(width: grid.width / CGFloat(columns), height: grid.height / CGFloat(rows))
            let artwork = context.resolve(Image(.simulationBottle))
            let width = min(cell.width, cell.height * artwork.size.width / artwork.size.height) * 0.88

            for index in 0..<unit {
                draw(artwork, in: context,
                     x: grid.minX + (CGFloat(index % columns) + 0.5) * cell.width,
                     y: grid.minY + (CGFloat(index / columns) + 0.5) * cell.height,
                     width: width)
            }
        }
        .frame(width: groupSize.width, height: groupSize.height)
    }

    private func draw(
        _ artwork: GraphicsContext.ResolvedImage, in context: GraphicsContext,
        x: CGFloat, y: CGFloat, width: CGFloat
    ) {
        let height = width * artwork.size.height / artwork.size.width
        context.draw(artwork, in: CGRect(x: x - width / 2, y: y - height / 2, width: width, height: height))
    }
}
