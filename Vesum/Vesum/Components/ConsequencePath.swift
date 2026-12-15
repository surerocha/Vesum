import SwiftUI

struct ConsequencePath: View {
    let step: ConsequenceStep
    let isAdvancing: Bool
    let reduceMotion: Bool

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Image(step.illustration)
                    .resizable()
                    .scaledToFit()
                    .id(step)
                    .transition(stepTransition)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .clipShape(RoundedRectangle(cornerRadius: geometry.size.width * 28 / 362, style: .circular))
        }
        .aspectRatio(362.0 / 381.0, contentMode: .fit)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.20), value: step)
        .accessibilityHidden(true)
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
    var illustration: ImageResource {
        switch self {
        case .generalWaste: .consequenceGeneralWaste
        case .mixedCollection: .consequenceMixedCollection
        case .finalDisposal: .consequenceFinalDisposal
        case .separated: .consequenceSeparated
        case .separateCollection: .consequenceSeparateCollection
        case .sorting: .consequenceSorting
        case .possibleRecycling: .consequencePossibleRecovery
        }
    }
}
