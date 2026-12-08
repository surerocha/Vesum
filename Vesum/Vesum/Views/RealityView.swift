import SwiftUI

struct RealityView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .largeTitle) private var numberSize = 76.0
    let onContinue: () -> Void
    let onSources: () -> Void

    var body: some View {
        GeometryReader { geometry in
            let wide = geometry.size.width >= 760 && !dynamicTypeSize.isAccessibilitySize
            let layout = wide
                ? AnyLayout(HStackLayout(alignment: .center, spacing: VesumSpacing.extraLarge))
                : AnyLayout(VStackLayout(alignment: .leading, spacing: VesumSpacing.large))

            ScrollView {
                VStack(alignment: .leading, spacing: VesumSpacing.large) {
                    Text("And that's just one kind of waste.")
                        .font(VesumTypography.title)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)

                    layout {
                        estimate
                        ClosingIllustration(scene: .scale)
                            .frame(maxWidth: 470)
                            .frame(maxWidth: .infinity)
                    }

                    if dynamicTypeSize.isAccessibilitySize {
                        continueButton
                    }
                }
                .frame(maxWidth: wide ? 940 : 560, alignment: .leading)
                .padding(VesumSpacing.large)
                .frame(maxWidth: .infinity)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !dynamicTypeSize.isAccessibilitySize {
                continueButton
                    .frame(maxWidth: 560)
                    .padding(.horizontal, VesumSpacing.large)
                    .padding(.vertical, VesumSpacing.small)
                    .frame(maxWidth: .infinity)
                    .background(VesumColors.background)
            }
        }
        .foregroundStyle(VesumColors.textPrimary)
        .background(VesumColors.background.ignoresSafeArea())
        .toolbar(.visible, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: onSources) {
                    Image(systemName: "info.circle")
                        .frame(minWidth: 44, minHeight: 44)
                }
                .accessibilityLabel("Sources and notes")
            }
        }
    }

    private var estimate: some View {
        VStack(alignment: .leading, spacing: VesumSpacing.small) {
            ViewThatFits(in: .horizontal) {
                Text(BrazilWasteEstimate.value)
                    .font(.system(size: numberSize, weight: .black, design: .rounded))
                    .fixedSize()
                Text(BrazilWasteEstimate.value)
                    .font(VesumTypography.title)
            }
            Text(BrazilWasteEstimate.unit).font(VesumTypography.question)
            Text(BrazilWasteEstimate.context)
            Text(BrazilWasteEstimate.credit)
                .font(.subheadline)
                .foregroundStyle(VesumColors.textSecondary)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Estimated \(BrazilWasteEstimate.value) \(BrazilWasteEstimate.unit) of municipal solid waste generated in Brazil in 2024. \(BrazilWasteEstimate.credit)")
    }

    private var continueButton: some View {
        ClosingAction(title: "What can change?", action: onContinue)
    }
}
