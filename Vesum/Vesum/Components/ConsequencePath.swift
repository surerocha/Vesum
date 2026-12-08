import SwiftUI

struct ConsequencePath: View {
    let progress: ConsequenceProgress
    let reduceMotion: Bool

    private var accent: Color {
        progress.choice == .generalWaste ? VesumColors.terracotta : VesumColors.sage
    }

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            let stations = stationPoints(in: geometry.size)

            ZStack {
                UnevenRoundedRectangle(
                    topLeadingRadius: 48, bottomLeadingRadius: 80,
                    bottomTrailingRadius: 52, topTrailingRadius: 100
                )
                .fill(VesumColors.surface)
                .padding(.horizontal, width * 0.06)

                Canvas { context, _ in
                    let trail = Path { path in
                        path.move(to: stations[0])
                        for (start, end) in zip(stations, stations.dropFirst()) {
                            let middle = (start.x + end.x) / 2
                            path.addCurve(
                                to: end,
                                control1: CGPoint(x: middle, y: start.y),
                                control2: CGPoint(x: middle, y: end.y)
                            )
                        }
                    }
                    context.stroke(trail, with: .color(VesumColors.outline),
                                   style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [3, 5]))
                }

                RoundedRectangle(cornerRadius: width * 0.08)
                    .fill(accent)
                    .frame(width: width * 0.34, height: height * 0.45)
                    .rotationEffect(.degrees(progress.choice == .generalWaste ? 9 : -9))
                    .position(x: width * 0.68, y: height * 0.40)

                BottleIllustration()
                    .frame(width: width * 0.65)
                    .rotationEffect(.degrees(reduceMotion ? 0 : Double(progress.index) * 5))
                    .position(
                        x: width * (0.28 + (reduceMotion ? 0 : CGFloat(progress.index) * 0.055)),
                        y: height * 0.42
                    )
                    .animation(reduceMotion ? nil : .easeInOut(duration: 0.26), value: progress.index)

                Image(systemName: progress.step.symbol)
                    .font(.system(size: width * 0.15, weight: .semibold))
                    .foregroundStyle(VesumColors.forest)
                    .contentTransition(.symbolEffect(.replace))
                    .position(x: width * 0.68, y: height * 0.40)
                    .animation(reduceMotion ? nil : .easeInOut(duration: 0.22), value: progress.index)

                ForEach(stations.indices, id: \.self) { index in
                    let current = index == progress.index
                    Circle()
                        .fill(current ? accent : VesumColors.surface)
                        .strokeBorder(current ? VesumColors.textPrimary : VesumColors.outline, lineWidth: 2)
                        .frame(width: current ? 18 : 10, height: current ? 18 : 10)
                        .position(stations[index])
                }
            }
        }
        .aspectRatio(1.6, contentMode: .fit)
        .accessibilityHidden(true)
    }

    private func stationPoints(in size: CGSize) -> [CGPoint] {
        let heights: [CGFloat] = switch progress.choice {
        case .generalWaste: [0.78, 0.87, 0.84]
        case .sortedForRecycling: [0.85, 0.73, 0.88, 0.76]
        }

        return heights.enumerated().map { index, height in
            let fraction = CGFloat(index) / CGFloat(heights.count - 1)
            return CGPoint(x: size.width * (0.19 + fraction * 0.62), y: size.height * height)
        }
    }
}

private extension ConsequenceStep {
    var symbol: String {
        switch self {
        case .generalWaste: "trash.fill"
        case .mixedCollection: "truck.box.fill"
        case .finalDisposal: "mountain.2.fill"
        case .separated: "tray.fill"
        case .separateCollection: "truck.box"
        case .sorting: "square.split.2x2.fill"
        case .possibleRecycling: "shippingbox.fill"
        }
    }
}
