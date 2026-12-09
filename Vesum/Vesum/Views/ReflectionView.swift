import SwiftUI

struct ReflectionView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let onExploreAgain: () -> Void
    let onSources: () -> Void

    var body: some View {
        GeometryReader { geometry in
            let wide = geometry.size.width >= 760 && !dynamicTypeSize.isAccessibilitySize
            let compact = !wide && !dynamicTypeSize.isAccessibilitySize && geometry.size.width >= 350
            let layout = wide
                ? AnyLayout(HStackLayout(alignment: .top, spacing: VesumSpacing.large))
                : AnyLayout(VStackLayout(alignment: .leading, spacing: VesumSpacing.medium))

            ScrollView {
                VStack(alignment: .leading, spacing: VesumSpacing.medium) {
                    VStack(alignment: .leading, spacing: VesumSpacing.small) {
                        Text("Change the trace.")
                            .font(VesumTypography.title)
                            .accessibilityAddTraits(.isHeader)
                        Text("How we dispose of waste matters. So does how much we generate.")
                            .font(.body)
                    }
                    .fixedSize(horizontal: false, vertical: true)

                    layout {
                        alternative(.recovery, compact: compact, title: "Change its possible path",
                                    message: "Sort for possible recovery.",
                                    detail: "Separate materials when suitable collection systems are available.")
                        alternative(.reuse, compact: compact, title: "Prevent some waste",
                                    message: "Choose reusable options when practical.",
                                    detail: "Some everyday choices can avoid the need for disposable packaging.")
                    }

                    Text("Collection services, businesses and public policies also shape what’s possible.")
                        .foregroundStyle(VesumColors.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)

                    VStack(alignment: .leading, spacing: VesumSpacing.small) {
                        ClosingIllustration(scene: .traces)
                            .frame(width: 106, height: 32)
                        Text("Your choice is just one.\nBut it's never the only one.")
                            .font(VesumTypography.question)
                        Text("vesum.").font(VesumTypography.wordmark)
                        Text("Every trace adds up.").foregroundStyle(VesumColors.textSecondary)
                    }
                    .fixedSize(horizontal: false, vertical: true)

                    VStack(spacing: 0) {
                        ClosingAction(title: "Explore again", action: onExploreAgain)
                        Button(action: onSources) {
                            Text("Sources & notes")
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity, minHeight: 44)
                        }
                        .accessibilityLabel("Sources and notes")
                    }
                    .frame(maxWidth: 560)
                    .frame(maxWidth: .infinity)
                }
                .frame(maxWidth: wide ? 940 : 560, alignment: .leading)
                .padding(VesumSpacing.large)
                .frame(maxWidth: .infinity)
            }
        }
        .foregroundStyle(VesumColors.textPrimary)
        .background(VesumColors.background.ignoresSafeArea())
        .vesumNavigationBar()
    }

    private func alternative(
        _ scene: ClosingIllustration.Scene, compact: Bool, title: LocalizedStringKey,
        message: LocalizedStringKey, detail: LocalizedStringKey
    ) -> some View {
        let layout = compact
            ? AnyLayout(HStackLayout(alignment: .center, spacing: VesumSpacing.small))
            : AnyLayout(VStackLayout(alignment: .leading, spacing: VesumSpacing.small))

        return layout {
            ClosingIllustration(scene: scene)
                .frame(maxWidth: compact ? 104 : 320)
                .frame(maxWidth: compact ? 104 : .infinity)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(compact ? .headline : VesumTypography.question)
                    .accessibilityAddTraits(.isHeader)
                Text(message).font(.subheadline.weight(.semibold))
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(VesumColors.textSecondary)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(VesumSpacing.small)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(VesumColors.surface, in: RoundedRectangle(cornerRadius: 18))
    }
}

struct ClosingAction: View {
    let title: LocalizedStringKey
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(.borderedProminent)
        .tint(VesumColors.textPrimary)
        .foregroundStyle(VesumColors.background)
    }
}
