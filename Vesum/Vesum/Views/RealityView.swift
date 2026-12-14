import SwiftUI

struct RealityView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.colorSchemeContrast) private var contrast
    @ScaledMetric(relativeTo: .largeTitle) private var numberSize = 90.0
    @ScaledMetric(relativeTo: .title2) private var unitSize = 25.0
    @State private var revealed = false

    let onContinue: () -> Void
    let onSources: () -> Void

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let wide = size.width >= 760 && size.width > size.height && !dynamicTypeSize.isAccessibilitySize
            let pinFooter = size.width < 560 && size.height >= 560 && !dynamicTypeSize.isAccessibilitySize
            let artworkWidth = min(440, (geometry.size.width - 80) * 0.48)
            let textWidth = wide
                ? min(940, geometry.size.width - 40) - artworkWidth - VesumSpacing.extraLarge
                : min(520, geometry.size.width - 40)
            let layout = wide
                ? AnyLayout(HStackLayout(alignment: .center, spacing: VesumSpacing.extraLarge))
                : AnyLayout(VStackLayout(alignment: .leading, spacing: 0))

            ScrollView {
                VStack(alignment: .leading, spacing: VesumSpacing.medium) {
                    layout {
                        VStack(alignment: .leading, spacing: VesumSpacing.small) {
                            Text("And that's just one kind of waste.")
                                .font(.system(.title, design: .rounded, weight: .bold))
                                .fixedSize(horizontal: false, vertical: true)
                                .accessibilityAddTraits(.isHeader)
                            estimate(width: textWidth)
                            Text("ABREMA · Panorama 2025")
                                .font(.footnote)
                                .foregroundStyle(secondaryInk)
                                .fixedSize(horizontal: false, vertical: true)
                                .accessibilityLabel(BrazilWasteEstimate.credit)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        wasteArtwork
                            .frame(width: wide ? artworkWidth : nil, height: wide ? artworkWidth * 210 / 320 : nil)
                            .frame(maxWidth: wide ? 440 : 390)
                            .frame(maxWidth: .infinity)
                    }

                    if !pinFooter {
                        continueButton
                            .frame(maxWidth: 440)
                    }
                }
                .frame(maxWidth: wide ? 940 : 520, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.vertical, VesumSpacing.medium)
                .frame(maxWidth: .infinity)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if pinFooter {
                    continueButton
                        .frame(maxWidth: 520)
                        .padding(.horizontal, 20)
                        .padding(.vertical, VesumSpacing.small)
                        .frame(maxWidth: .infinity)
                        .background(VesumColors.background)
                }
            }
        }
        .foregroundStyle(VesumColors.textPrimary)
        .background(VesumColors.background.ignoresSafeArea())
        .vesumNavigationBar()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: onSources) {
                    Image(systemName: "info.circle")
                        .frame(minWidth: 44, minHeight: 44)
                }
                .accessibilityLabel("Sources and notes")
            }
        }
        .onAppear { revealed = true }
    }

    private var wasteArtwork: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reduceMotion || scenePhase != .active)) { timeline in
            ClosingIllustration(
                scene: .scale,
                revealProgress: revealed || reduceMotion ? 1 : 0,
                motionTime: reduceMotion ? nil : timeline.date.timeIntervalSinceReferenceDate
            )
            .animation(reduceMotion ? nil : .linear(duration: 0.9).delay(0.1), value: revealed)
        }
    }

    private var secondaryInk: Color {
        contrast == .increased ? VesumColors.textPrimary : VesumColors.textSecondary
    }

    private func estimate(width: CGFloat) -> some View {
        let size = min(numberSize, max(1, width) * 0.45)

        return VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text(BrazilWasteEstimate.value)
                    .font(.system(size: size, weight: .black, design: .rounded))
                    .lineLimit(1)
                    // Remove the unused descender space beneath the digits.
                    .padding(.bottom, -size * 0.21)
                Text(BrazilWasteEstimate.unit)
                    .font(.system(size: unitSize, weight: .bold, design: .rounded))
            }
            Text(BrazilWasteEstimate.context)
                .foregroundStyle(secondaryInk)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Estimated \(BrazilWasteEstimate.value) \(BrazilWasteEstimate.unit) of municipal solid waste generated in Brazil in 2024.")
    }

    private var continueButton: some View {
        Button(action: onContinue) {
            Text("What can change?")
                .font(.system(.headline, design: .rounded, weight: .bold))
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.roundedRectangle(radius: 18))
        .tint(VesumColors.forest)
        .foregroundStyle(VesumColors.ivory)
    }
}
