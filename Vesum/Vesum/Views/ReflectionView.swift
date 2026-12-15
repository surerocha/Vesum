import SwiftUI

struct ReflectionView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @ScaledMetric(relativeTo: .title) private var roomyTitle = 33.0
    @ScaledMetric(relativeTo: .headline) private var roomyAlternativeTitle = 22.0
    @ScaledMetric(relativeTo: .body) private var roomyDescription = 17.0
    @ScaledMetric(relativeTo: .title2) private var roomyMessage = 30.0
    @ScaledMetric(relativeTo: .title2) private var roomyWordmark = 29.0
    @State private var routeStarted = false

    let onExploreAgain: () -> Void
    let onSources: () -> Void

    var body: some View {
        GeometryReader { geometry in
            let layout = VesumSceneLayout(viewport: geometry.size)
            let roomy = layout.hasWideColumn && verticalSizeClass != .compact
            let sideBySide = geometry.size.width >= 360 && dynamicTypeSize <= .large
                || roomy && !dynamicTypeSize.isAccessibilitySize
            let alternatives = sideBySide
                ? AnyLayout(HStackLayout(alignment: .top, spacing: roomy ? VesumSpacing.medium : 12))
                : AnyLayout(VStackLayout(alignment: .leading, spacing: VesumSpacing.large))

            let columns = layout.hasLandscapeColumns(sizeClass: horizontalSizeClass, typeSize: dynamicTypeSize)
            let composition = columns
                ? AnyLayout(HStackLayout(alignment: .center, spacing: VesumSpacing.extraLarge))
                : AnyLayout(VStackLayout(alignment: .leading, spacing: VesumSpacing.large))

            ScrollView {
                composition {
                    if !columns {
                        heading(roomy: roomy)
                    }

                    alternatives {
                        alternative(.reflectionSorting, background: VesumColors.warmYellow.opacity(0.38), roomy: roomy,
                                    title: "Change its possible path",
                                    detail: "Sorting can support recovery where systems exist.")
                        alternative(.reflectionReuse, background: VesumColors.sage.opacity(0.28), roomy: roomy, cropFooter: true,
                                    title: "Prevent some waste",
                                    detail: "Reusables can avoid some disposable packaging when practical.")
                    }
                    VStack(alignment: .leading, spacing: roomy ? 20 : VesumSpacing.medium) {
                        if columns {
                            heading(roomy: roomy)
                        }
                        closingPanel(sideBySide: sideBySide, roomy: roomy)
                        actions(roomy: roomy)
                    }
                    .frame(maxWidth: .infinity)
                }
                .vesumContentWidth(layout.columnWidth(compact: 520, wide: columns ? 1020 : 680), inset: layout.horizontalInset)
                .padding(.top, VesumSpacing.medium)
                .padding(.bottom, VesumSpacing.medium)
                .frame(maxWidth: .infinity, minHeight: layout.minimumHeight)
            }
            .vesumScrollBehavior()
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
                .hoverEffect(.highlight)
            }
        }
    }

    private func heading(roomy: Bool) -> some View {
        Text("Change the trace.")
            .font(roomy
                  ? .system(size: roomyTitle, weight: .black, design: .rounded)
                  : .system(.title, design: .rounded, weight: .black))
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }

    private func alternative(
        _ artwork: ImageResource, background: Color, roomy: Bool, cropFooter: Bool = false,
        title: LocalizedStringKey, detail: LocalizedStringKey
    ) -> some View {
        VStack(alignment: .leading, spacing: roomy ? VesumSpacing.medium : 12) {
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
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(artwork == .reflectionSorting
                                    ? "A bottle follows the sorting route toward possible recovery"
                                    : "A reusable bottle beside the outline of a disposable bottle")
                .accessibilityAddTraits(.isImage)

            VStack(alignment: .leading, spacing: roomy ? VesumSpacing.small : 6) {
                Text(title)
                    .font(roomy
                          ? .system(size: roomyAlternativeTitle, weight: .bold, design: .rounded)
                          : .system(.headline, design: .rounded, weight: .black))
                    .accessibilityAddTraits(.isHeader)
                Text(detail)
                    .font(roomy ? .system(size: roomyDescription) : .subheadline)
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

    private func closingPanel(sideBySide: Bool, roomy: Bool) -> some View {
        let layout = sideBySide
            ? AnyLayout(HStackLayout(spacing: roomy ? VesumSpacing.large : VesumSpacing.medium))
            : AnyLayout(VStackLayout(alignment: .leading, spacing: VesumSpacing.medium))

        return layout {
            Image(.reflectionDots)
                .resizable()
                .scaledToFit()
                .frame(width: roomy ? 104 : 76, height: roomy ? 104 : 76)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: roomy ? 12 : VesumSpacing.small) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Your choice is just one.")
                    Text("But it's never the only one.")
                        .foregroundStyle(VesumColors.warmYellow)
                }
                .font(roomy
                      ? .system(size: roomyMessage, weight: .black, design: .rounded)
                      : .system(.title3, design: .rounded, weight: .black))
                .accessibilityElement(children: .combine)

                Rectangle()
                    .fill(VesumColors.ivory.opacity(0.18))
                    .frame(height: 1)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    Text("vesum\(Text(".").foregroundStyle(VesumColors.terracotta))")
                        .font(roomy
                              ? .system(size: roomyWordmark, weight: .black, design: .rounded)
                              : .system(.title2, design: .rounded, weight: .black))
                        .accessibilityLabel("Vesum")
                    Text("Every trace adds up.")
                        .font(.system(roomy ? .body : .subheadline, design: .rounded, weight: .bold))
                        .foregroundStyle(VesumColors.ivory.opacity(0.86))
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(roomy ? 28 : VesumSpacing.medium)
        .foregroundStyle(VesumColors.ivory)
        .background(VesumColors.forest, in: RoundedRectangle(cornerRadius: 22))
    }

    private func actions(roomy: Bool) -> some View {
        VStack(spacing: roomy ? VesumSpacing.small : 0) {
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
            .vesumActionStyle(primary: false)
            .tint(VesumColors.textPrimary)
            .foregroundStyle(VesumColors.textPrimary)
            .keyboardShortcut(.defaultAction)

            Button(action: onSources) {
                Text("Sources & notes")
                    .font(.subheadline.weight(.semibold))
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .vesumActionStyle(primary: false)
            .tint(VesumColors.textPrimary)
            .accessibilityLabel("Sources and notes")
        }
    }
}
