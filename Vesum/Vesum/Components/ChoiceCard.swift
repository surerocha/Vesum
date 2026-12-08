import SwiftUI

struct ChoiceCard: View {
    let choice: DisposalChoice
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: VesumSpacing.medium) {
                Image(systemName: choice.symbol)
                    .accessibilityHidden(true)
                Text(choice.title)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.forward")
                    .font(.subheadline.weight(.semibold))
                    .accessibilityHidden(true)
            }
            .font(.headline)
            .padding(VesumSpacing.medium)
            .frame(minHeight: 44)
            .contentShape(.rect)
        }
        .buttonStyle(ChoiceCardStyle())
    }
}

private struct ChoiceCardStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: 20)
        configuration.label
            .foregroundStyle(VesumColors.textPrimary)
            .background(VesumColors.surface, in: shape)
            .overlay {
                shape.strokeBorder(
                    configuration.isPressed ? VesumColors.textPrimary : VesumColors.outline,
                    lineWidth: configuration.isPressed ? 3 : 1
                )
            }
    }
}

extension DisposalChoice {
    var title: LocalizedStringKey {
        switch self {
        case .generalWaste: "Put it in general waste"
        case .sortedForRecycling: "Sort it for recycling"
        }
    }

    fileprivate var symbol: String {
        switch self {
        case .generalWaste: "trash"
        case .sortedForRecycling: "arrow.triangle.2.circlepath"
        }
    }
}
