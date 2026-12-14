import SwiftUI

struct ReflectionView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var routeStarted = false

    let onExploreAgain: () -> Void
    let onSources: () -> Void

    var body: some View {
        GeometryReader { geometry in
            let roomy = geometry.size.width >= 600 && geometry.size.height >= 600
            let sideBySide = geometry.size.width >= 360 && dynamicTypeSize <= .large
                || geometry.size.width >= 760 && !dynamicTypeSize.isAccessibilitySize
            let alternatives = sideBySide
                ? AnyLayout(HStackLayout(alignment: .top, spacing: 12))
                : AnyLayout(VStackLayout(alignment: .leading, spacing: VesumSpacing.large))

            ScrollView {
                VStack(alignment: .leading, spacing: VesumSpacing.large) {
                    Text("Change the trace.")
                        .font(.system(.title, design: .rounded, weight: .black))
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)

                    alternatives {
                        alternative(.reflectionSorting, background: VesumColors.warmYellow.opacity(0.38),
                                    title: "Change its possible path",
                                    detail: "Sorting can support recovery where systems exist.")
                        alternative(.reflectionReuse, background: VesumColors.sage.opacity(0.28), cropFooter: true,
                                    title: "Prevent some waste",
                                    detail: "Reusables can avoid some disposable packaging when practical.")
                    }

                    VStack(spacing: VesumSpacing.medium) {
                        closingPanel(sideBySide: sideBySide)
                        actions
                    }
                }
                .frame(maxWidth: roomy ? 780 : geometry.size.width >= 760 ? 590 : 520)
                .padding(.horizontal, 20)
                .padding(.top, VesumSpacing.medium)
                .padding(.bottom, VesumSpacing.medium)
                .frame(maxWidth: .infinity, minHeight: roomy ? geometry.size.height : nil)
            }
        }
        .foregroundStyle(VesumColors.textPrimary)
        .background(VesumColors.background.ignoresSafeArea())
        .vesumNavigationBar()
    }

    private func alternative(
        _ artwork: ImageResource, background: Color, cropFooter: Bool = false,
        title: LocalizedStringKey, detail: LocalizedStringKey
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            background
                .aspectRatio(1, contentMode: .fit)
                .overlay(alignment: .top) {
                    GeometryReader { geometry in
                        Image(artwork)
                            .resizable()
                            // The reuse export has a prototype caption below the square artwork.
                            .frame(width: geometry.size.width,
                                   height: geometry.size.width * (cropFooter ? 1.2 : 1))

                        if artwork == .reflectionSorting {
                            routeBottle(size: geometry.size.width)
                        }
                    }
                }
                .clipShape(.rect(cornerRadius: 20))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(.headline, design: .rounded, weight: .black))
                    .accessibilityAddTraits(.isHeader)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(VesumColors.textSecondary)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func routeBottle(size: CGFloat) -> some View {
        Image(.reflectionRouteBottle)
            .resizable()
            .frame(width: size, height: size)
            .keyframeAnimator(initialValue: 0.0, trigger: routeStarted) { [reduceMotion] bottle, progress in
                let travel = reduceMotion ? 1 : progress
                // Start above the fork and follow the solid curve toward the sorting bin.
                let horizontal = -54 * pow(1 - travel, 1.45)
                let vertical = -57 * (1 - travel * travel)

                bottle
                    .rotationEffect(.degrees(-25 * (1 - travel)), anchor: UnitPoint(x: 0.47, y: 0.53))
                    .offset(x: size * horizontal / 175, y: size * vertical / 175)
            } keyframes: { _ in
                LinearKeyframe(0, duration: 0.22)
                CubicKeyframe(1, duration: 1.25)
            }
            .onScrollVisibilityChange(threshold: 0.5) { visible in
                if visible && !routeStarted && !reduceMotion {
                    routeStarted = true
                }
            }
    }

    private func closingPanel(sideBySide: Bool) -> some View {
        let layout = sideBySide
            ? AnyLayout(HStackLayout(spacing: VesumSpacing.medium))
            : AnyLayout(VStackLayout(alignment: .leading, spacing: VesumSpacing.medium))

        return layout {
            Image(.reflectionDots)
                .resizable()
                .scaledToFit()
                .frame(width: 76, height: 76)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: VesumSpacing.small) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Your choice is just one.")
                    Text("But it's never the only one.")
                        .foregroundStyle(VesumColors.warmYellow)
                }
                .font(.system(.title3, design: .rounded, weight: .black))
                .accessibilityElement(children: .combine)

                Rectangle()
                    .fill(VesumColors.ivory.opacity(0.18))
                    .frame(height: 1)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    Text("vesum\(Text(".").foregroundStyle(VesumColors.terracotta))")
                        .font(.system(.title2, design: .rounded, weight: .black))
                        .accessibilityLabel("Vesum")
                    Text("Every trace adds up.")
                        .font(.system(.subheadline, design: .rounded, weight: .bold))
                        .foregroundStyle(VesumColors.ivory.opacity(0.86))
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(VesumSpacing.medium)
        .foregroundStyle(VesumColors.ivory)
        .background(VesumColors.forest, in: RoundedRectangle(cornerRadius: 22))
    }

    private var actions: some View {
        VStack(spacing: 0) {
            Button(action: onExploreAgain) {
                Label {
                    Text("Explore again")
                        .fixedSize(horizontal: false, vertical: true)
                } icon: {
                    Image(systemName: "arrow.counterclockwise")
                        .accessibilityHidden(true)
                }
                .font(.system(.headline, design: .rounded, weight: .bold))
                .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .tint(VesumColors.forest)
            .foregroundStyle(VesumColors.ivory)

            Button(action: onSources) {
                Text("Sources & notes")
                    .font(.subheadline.weight(.semibold))
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .accessibilityLabel("Sources and notes")
        }
    }
}
