import SwiftUI

struct ChoiceCard: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .headline) private var labelSize = 19.0
    let choice: DisposalChoice
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            let iconSize: CGFloat = dynamicTypeSize.isAccessibilitySize ? 36 : 48
            let tileSize: CGFloat = dynamicTypeSize.isAccessibilitySize ? 44 : 64

            HStack(spacing: 14) {
                Image(choice.icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: iconSize, height: iconSize)
                    .frame(width: tileSize, height: tileSize)
                    .background(VesumColors.ivory, in: RoundedRectangle(cornerRadius: 18))
                    .accessibilityHidden(true)
                Text(choice.title)
                    .font(.system(size: labelSize, weight: .heavy, design: .rounded))
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.forward")
                    .font(.subheadline.weight(.semibold))
                    .accessibilityHidden(true)
            }
            .padding(12)
            .frame(minHeight: 44)
            .contentShape(.rect)
        }
        .buttonStyle(ChoiceCardStyle())
        .hoverEffect(.highlight)
    }
}

private struct ChoiceCardStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: 24)
        configuration.label
            .foregroundStyle(VesumColors.textPrimary)
            .background(VesumColors.choiceCardSurface, in: shape)
            .overlay {
                shape.strokeBorder(
                    configuration.isPressed ? VesumColors.textPrimary : VesumColors.outline,
                    lineWidth: configuration.isPressed ? 3 : 1
                )
            }
            .modifier(VesumPressEffect(isPressed: configuration.isPressed))
    }
}

extension DisposalChoice {
    var title: LocalizedStringKey {
        switch self {
        case .generalWaste: "Put it in general waste"
        case .sortedForRecycling: "Sort it for recycling"
        }
    }

    fileprivate var icon: ImageResource {
        switch self {
        case .generalWaste: .choiceMixedBin
        case .sortedForRecycling: .choiceSortedBin
        }
    }
}
