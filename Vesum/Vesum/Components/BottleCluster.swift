import SwiftUI

struct BottleCluster: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var revealStart: Date?

    let simulation: WasteSimulation
    let reduceMotion: Bool
    let availableWidth: CGFloat

    private let tileDuration = 0.26
    private let maximumStagger = 0.68
    private let groupSide: CGFloat = 100

    private var artworkScale: CGFloat {
        min(1.6, max(1, availableWidth / 500))
    }

    var body: some View {
        ZStack {
            // Measure the largest arrangement without drawing any bottles.
            periods(for: WasteSimulation(people: .hundred, days: .thirty), elapsed: nil, sizingOnly: true)
                .hidden()
                .accessibilityHidden(true)

            TimelineView(.animation(paused: revealStart == nil || reduceMotion)) { timeline in
                let elapsed = revealStart.map { timeline.date.timeIntervalSince($0) }
                periods(for: simulation, elapsed: reduceMotion ? nil : elapsed, sizingOnly: false)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 178 * artworkScale)
        .background { traces }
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

    @ViewBuilder
    private func periods(for simulation: WasteSimulation, elapsed: TimeInterval?, sizingOnly: Bool) -> some View {
        switch simulation.days {
        case .one:
            period("Day 1", days: 0..<1, height: 142, elapsed: elapsed, simulation: simulation, sizingOnly: sizingOnly)
                .frame(maxWidth: 148 * artworkScale)
        case .seven:
            period("Week 1", days: 0..<7, height: 80, elapsed: elapsed, simulation: simulation, sizingOnly: sizingOnly)
                .frame(maxWidth: 440 * artworkScale)
        case .thirty:
            let row = dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(spacing: 8))
                : AnyLayout(HStackLayout(spacing: 10))
            VStack(spacing: 6) {
                ForEach([0, 2], id: \.self) { firstWeek in
                    row {
                        ForEach(firstWeek..<(firstWeek + 2), id: \.self) { week in
                            let start = week * 7
                            period("Week \(week + 1)", days: start..<(start + 7), height: 40, elapsed: elapsed, simulation: simulation, sizingOnly: sizingOnly)
                        }
                    }
                }
                period("Days 29–30", days: 28..<30, height: 40, elapsed: elapsed, simulation: simulation, sizingOnly: sizingOnly)
            }
        }
    }

    private func period(
        _ title: String, days: Range<Int>, height: CGFloat, elapsed: TimeInterval?,
        simulation: WasteSimulation, sizingOnly: Bool
    ) -> some View {
        let columns = simulation.bottlesPerGroup == 100 && days.count == 7 ? 4 : days.count
        let rows = (days.count + columns - 1) / columns
        let panelHeight = rows > 1 ? max(height, 78) * artworkScale : height * artworkScale
        let shape = RoundedRectangle(cornerRadius: min(21, height * 0.42), style: .continuous)
        let amount = days.count * simulation.bottlesPerGroup
        let unit = amount == 1 ? "bottle" : "bottles"

        return VStack(spacing: 2) {
            Group {
                if sizingOnly {
                    Color.clear
                } else {
                    bottles(days: days, columns: columns, rows: rows, elapsed: elapsed)
                }
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 5)
            .frame(maxWidth: days.count == 2 ? 60 * artworkScale : .infinity)
            .frame(height: panelHeight)
            .background(VesumColors.ivory.opacity(0.075), in: shape)
            .overlay { shape.strokeBorder(VesumColors.ivory.opacity(0.16)) }
            Text(title)
                .font(.system(horizontalSizeClass == .regular ? .subheadline : .caption, design: .rounded, weight: .semibold))
                .foregroundStyle(VesumColors.ivory)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), \(amount) \(unit)")
    }

    private func bottles(days: Range<Int>, columns: Int, rows: Int, elapsed: TimeInterval?) -> some View {
        Canvas { context, size in
            let cellWidth = size.width / CGFloat(columns)
            let cellHeight = size.height / CGFloat(rows)
            let artwork = context.resolve(Image(.simulationBottle))
            let group = context.resolveSymbol(id: simulation.bottlesPerGroup)
            let stagger = min(0.065, maximumStagger / Double(max(simulation.groupCount - 1, 1)))

            for day in days {
                let progress = elapsed.map {
                    min(1, max(0, ($0 - Double(day) * stagger) / tileDuration))
                } ?? 1
                guard progress > 0 else { break }
                let eased = 1 - pow(1 - progress, 3)
                let index = day - days.lowerBound
                let itemsInRow = min(columns, days.count - index / columns * columns)
                let lead = CGFloat(columns - itemsInRow) * cellWidth / 2
                let x = lead + (CGFloat(index % columns) + 0.5) * cellWidth
                let y = (CGFloat(index / columns) + 0.5) * cellHeight
                var tile = context
                tile.opacity = eased
                tile.translateBy(x: x, y: y + (1 - eased) * 3)
                let settle = 1 - progress
                let scale = 1 - 0.3 * settle * settle * cos(progress * 2 * .pi)
                tile.scaleBy(x: scale, y: scale)
                if let group {
                    let ratio = min(cellWidth * 0.93, cellHeight * 0.92) / groupSide
                    tile.scaleBy(x: ratio, y: ratio)
                    tile.draw(group, at: .zero)
                } else {
                    let width = min(cellWidth * 0.86, cellHeight * artwork.size.width / artwork.size.height)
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

    private var traces: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24, paused: reduceMotion)) { timeline in
            let time = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                let colors = [VesumColors.terracotta, VesumColors.sage, VesumColors.warmYellow]
                for index in 0..<20 {
                    let phase = Double(index) * 2.4
                    let x = size.width * (0.5 + 0.47 * sin(phase))
                    let y = size.height * (0.5 + 0.44 * cos(phase * 1.8)) + 3 * sin(time * 0.8 + phase)
                    var mark = context
                    mark.translateBy(x: x, y: y)
                    mark.rotate(by: .radians(phase + 0.3 * sin(time + phase)))
                    mark.opacity = 0.38
                    let ink = GraphicsContext.Shading.color(colors[index % colors.count])
                    switch index % 4 {
                    case 0:
                        mark.stroke(Path(ellipseIn: CGRect(x: -3, y: -3, width: 6, height: 6)), with: ink, lineWidth: 1.3)
                    case 1:
                        let wave = Path { path in
                            path.move(to: CGPoint(x: -5, y: 0))
                            path.addCurve(to: CGPoint(x: 5, y: 0), control1: CGPoint(x: -1, y: -6),
                                          control2: CGPoint(x: 1, y: 6))
                        }
                        mark.stroke(wave, with: ink, style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
                    default:
                        mark.fill(Path(ellipseIn: CGRect(x: -2, y: -1.5, width: 4, height: 3)), with: ink)
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func groupArtwork(unit: Int) -> some View {
        Canvas { context, size in
            let bounds = CGRect(origin: .zero, size: size).insetBy(dx: 1.5, dy: 1.5)
            let crate = Path(roundedRect: bounds, cornerRadius: 15)
            context.fill(crate, with: .color(VesumColors.forest))
            context.fill(crate, with: .color(VesumColors.ivory.opacity(0.10)))
            context.stroke(crate, with: .color(VesumColors.warmYellow.opacity(0.8)), lineWidth: 2.5)

            let columns = unit == 10 ? 5 : 10
            let rows = unit / columns
            let grid = bounds.insetBy(dx: 5, dy: 5)
            let cell = CGSize(width: grid.width / CGFloat(columns), height: grid.height / CGFloat(rows))
            let artwork = context.resolve(Image(.simulationBottle))
            let width = min(cell.width, cell.height * artwork.size.width / artwork.size.height) * 0.92

            for index in 0..<unit {
                draw(artwork, in: context,
                     x: grid.minX + (CGFloat(index % columns) + 0.5) * cell.width,
                     y: grid.minY + (CGFloat(index / columns) + 0.5) * cell.height,
                     width: width)
            }
        }
        .frame(width: groupSide, height: groupSide)
    }

    private func draw(
        _ artwork: GraphicsContext.ResolvedImage, in context: GraphicsContext,
        x: CGFloat, y: CGFloat, width: CGFloat
    ) {
        let height = width * artwork.size.height / artwork.size.width
        context.draw(artwork, in: CGRect(x: x - width / 2, y: y - height / 2, width: width, height: height))
    }
}
