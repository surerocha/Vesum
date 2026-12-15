import SwiftUI

struct BottlePose {
    let center: CGPoint
    let width: CGFloat
    let rotation: Angle

    static func floating(in frame: CGRect, at date: Date, still: Bool = false) -> Self {
        let time = still ? 0 : date.timeIntervalSinceReferenceDate
        let unit = frame.width / 362
        return Self(
            center: CGPoint(
                x: frame.midX + 2 * unit * sin(time * 0.85),
                y: frame.midY - 7 * unit * sin(time * 1.55)
            ),
            width: frame.width,
            rotation: .degrees(1.8 * sin(time * 1.05))
        )
    }
}

struct ConsequencePath: View {
    let step: ConsequenceStep
    let isAdvancing: Bool
    let reduceMotion: Bool
    let wide: Bool
    let departingBottle: BottlePose?
    @State private var arrived = false

    private var artworkWidth: CGFloat { wide ? 506 : 362 }

    var body: some View {
        GeometryReader { geometry in
            let unit = geometry.size.width / artworkWidth

            ZStack {
                Image(step.illustration(wide: wide))
                    .resizable()
                    .scaledToFit()
                    .id(step)
                    .transition(stepTransition)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .clipShape(RoundedRectangle(cornerRadius: 28 * unit))
            .overlay {
                if let landing = step.bottleLanding {
                    bottle(at: landing, unit: unit, in: geometry)
                        .id(step)
                        .transition(reduceMotion ? .identity : .opacity)
                }
            }
        }
        .aspectRatio(artworkWidth / 381, contentMode: .fit)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.20), value: step)
        .task(id: reduceMotion) {
            guard !arrived else { return }
            guard departingBottle != nil, !reduceMotion else {
                arrived = true
                return
            }
            // Give the destination a frame at the departure pose before moving the bottle.
            do {
                try await Task.sleep(for: .milliseconds(20))
            } catch {
                return
            }
            withAnimation(.easeInOut(duration: 0.44)) {
                arrived = true
            }
        }
        .accessibilityHidden(true)
    }

    private func bottle(at landing: CGPoint, unit: CGFloat, in geometry: GeometryProxy) -> some View {
        let frame = geometry.frame(in: .global)
        let origin = !arrived && !reduceMotion ? departingBottle : nil
        let inset = (artworkWidth - 362) / 2

        return Image(.choiceBottle)
            .resizable()
            .frame(width: origin?.width ?? 63 * unit, height: origin?.width ?? 63 * unit)
            .rotationEffect(origin?.rotation ?? .degrees(-14))
            .position(
                x: origin.map { $0.center.x - frame.minX } ?? (landing.x + inset) * unit,
                y: origin.map { $0.center.y - frame.minY } ?? landing.y * unit
            )
            .allowsHitTesting(false)
    }

    private var stepTransition: AnyTransition {
        guard !reduceMotion else { return .identity }
        return .asymmetric(
            insertion: .move(edge: isAdvancing ? .trailing : .leading).combined(with: .opacity),
            removal: .move(edge: isAdvancing ? .leading : .trailing).combined(with: .opacity)
        )
    }
}

private extension ConsequenceStep {
    // Landing coordinates in the original 362 × 381 Figma artwork.
    var bottleLanding: CGPoint? {
        switch self {
        case .generalWaste: CGPoint(x: 61.3, y: 113.2)
        case .separated: CGPoint(x: 46.8, y: 212.4)
        default: nil
        }
    }

    func illustration(wide: Bool) -> ImageResource {
        switch self {
        case .generalWaste: wide ? .consequenceGeneralWasteWide : .consequenceGeneralWasteCompact
        case .mixedCollection: wide ? .consequenceMixedCollectionWide : .consequenceMixedCollection
        case .finalDisposal: wide ? .consequenceFinalDisposalWide : .consequenceFinalDisposal
        case .separated: wide ? .consequenceSeparatedWide : .consequenceSeparatedCompact
        case .separateCollection: wide ? .consequenceSeparateCollectionWide : .consequenceSeparateCollection
        case .sorting: wide ? .consequenceSortingWide : .consequenceSorting
        case .possibleRecycling: wide ? .consequencePossibleRecoveryWide : .consequencePossibleRecovery
        }
    }
}
