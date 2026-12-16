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
    @State private var appeared = false
    @State private var dotsBreathing = false

    let onExploreAgain: () -> Void
    let onSources: () -> Void

    var body: some View {
        GeometryReader { geometry in
            let layout = VesumSceneLayout(viewport: geometry.size)
            let roomy = layout.hasWideColumn && verticalSizeClass != .compact
            let compact = !roomy
            let sideBySide = roomy && !dynamicTypeSize.isAccessibilitySize
            let stackRows = !sideBySide

            let columns = layout.hasLandscapeColumns(sizeClass: horizontalSizeClass, typeSize: dynamicTypeSize)
            let composition = columns
                ? AnyLayout(HStackLayout(alignment: .top, spacing: VesumSpacing.extraLarge))
                : AnyLayout(VStackLayout(alignment: .leading, spacing: VesumSpacing.large))

            ScrollView {
                composition {
                    if !columns {
                        heading(roomy: roomy)
                            .entrance(appeared: appeared, reduceMotion: reduceMotion, delay: 0)
                    }

                    alternatives(sideBySide: sideBySide, stackRows: stackRows, roomy: roomy)

                    VStack(alignment: .leading, spacing: roomy ? 28 : VesumSpacing.large) {
                        if columns {
                            heading(roomy: roomy)
                                .entrance(appeared: appeared, reduceMotion: reduceMotion, delay: 0)
                        }
                        closingSection(roomy: roomy)
                            .entrance(appeared: appeared, reduceMotion: reduceMotion, delay: sideBySide ? 0.16 : 0.24)
                    }
                    .frame(maxWidth: columns ? .infinity : .infinity, alignment: .leading)
                }
                .vesumContentWidth(layout.columnWidth(compact: 520, wide: columns ? 1020 : 720), inset: layout.horizontalInset)
                .padding(.top, VesumSpacing.medium)
                .padding(.bottom, VesumSpacing.large)
                .frame(maxWidth: .infinity, minHeight: layout.minimumHeight, alignment: .top)
            }
            .vesumScrollBehavior()
            .scrollEdgeEffectStyle(.soft, for: .bottom)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                actions()
                    .vesumContentWidth(layout.columnWidth(compact: 520, wide: columns ? 1020 : 720), inset: layout.horizontalInset)
                    .padding(.top, VesumSpacing.small)
                    .padding(.bottom, VesumSpacing.small)
                    .frame(maxWidth: .infinity)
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
                .hoverEffect(.highlight)
            }
        }
        .onAppear {
            guard !appeared else { return }
            if reduceMotion {
                appeared = true
            } else {
                withAnimation(.easeOut(duration: 0.45)) {
                    appeared = true
                }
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

    @ViewBuilder
    private func alternatives(sideBySide: Bool, stackRows: Bool, roomy: Bool) -> some View {
        if sideBySide {
            HStack(alignment: .top, spacing: roomy ? VesumSpacing.large : VesumSpacing.medium) {
                alternativeColumn(.reflectionSorting, background: VesumColors.warmYellow.opacity(0.38), roomy: roomy,
                                  title: "Change its possible path",
                                  detail: "Sorting can support recovery where systems exist.")
                    .entrance(appeared: appeared, reduceMotion: reduceMotion, delay: 0.08)

                alternativeColumn(.reflectionReuse, background: VesumColors.sage.opacity(0.28), roomy: roomy, cropFooter: true,
                                  title: "Prevent some waste",
                                  detail: "Reusables can avoid some disposable packaging when practical.")
                    .entrance(appeared: appeared, reduceMotion: reduceMotion, delay: 0.16)
            }
        } else {
            VStack(alignment: .leading, spacing: VesumSpacing.medium) {
                alternativeRow(.reflectionSorting, background: VesumColors.warmYellow.opacity(0.38), roomy: roomy,
                               title: "Change its possible path",
                               detail: "Sorting can support recovery where systems exist.")
                    .entrance(appeared: appeared, reduceMotion: reduceMotion, delay: 0.08)

                Divider()

                alternativeRow(.reflectionReuse, background: VesumColors.sage.opacity(0.28), roomy: roomy, cropFooter: true,
                               title: "Prevent some waste",
                               detail: "Reusables can avoid some disposable packaging when practical.")
                    .entrance(appeared: appeared, reduceMotion: reduceMotion, delay: 0.16)
            }
        }
    }

    private func alternativeRow(
        _ artwork: ImageResource, background: Color, roomy: Bool, cropFooter: Bool = false,
        title: LocalizedStringKey, detail: LocalizedStringKey
    ) -> some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: VesumSpacing.small))
            : AnyLayout(HStackLayout(alignment: .center, spacing: VesumSpacing.medium))

        return layout {
            artworkTile(artwork, background: background, cropFooter: cropFooter, size: dynamicTypeSize.isAccessibilitySize ? 140 : 96)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(.headline, design: .rounded, weight: .black))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(detail)
                    .font(.callout)
                    .foregroundStyle(VesumColors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .contain)
    }

    private func alternativeColumn(
        _ artwork: ImageResource, background: Color, roomy: Bool, cropFooter: Bool = false,
        title: LocalizedStringKey, detail: LocalizedStringKey
    ) -> some View {
        VStack(alignment: .leading, spacing: roomy ? VesumSpacing.medium : 12) {
            artworkTile(artwork, background: background, cropFooter: cropFooter, size: nil)

            VStack(alignment: .leading, spacing: roomy ? VesumSpacing.small : 6) {
                Text(title)
                    .font(roomy
                          ? .system(size: roomyAlternativeTitle, weight: .bold, design: .rounded)
                          : .system(.headline, design: .rounded, weight: .black))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(detail)
                    .font(roomy ? .system(size: roomyDescription) : .subheadline)
                    .foregroundStyle(VesumColors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func artworkTile(_ artwork: ImageResource, background: Color, cropFooter: Bool, size: CGFloat?) -> some View {
        let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)

        return Group {
            if let size {
                background
                    .frame(width: size, height: size)
                    .overlay {
                        artworkContent(artwork, cropFooter: cropFooter)
                    }
                    .clipShape(shape)
            } else {
                background
                    .aspectRatio(1, contentMode: .fit)
                    .overlay {
                        artworkContent(artwork, cropFooter: cropFooter)
                    }
                    .clipShape(shape)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(artwork == .reflectionSorting
                            ? "A bottle follows the sorting route toward possible recovery"
                            : "A reusable bottle beside the outline of a disposable bottle")
        .accessibilityAddTraits(.isImage)
    }

    private func artworkContent(_ artwork: ImageResource, cropFooter: Bool) -> some View {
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
            .onAppear {
                guard !routeStarted, !reduceMotion else { return }
                // Fallback for layouts that do not scroll: the row can be visible immediately.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    if !routeStarted { routeStarted = true }
                }
            }
            .onScrollVisibilityChange(threshold: 0.5) { visible in
                if visible && !routeStarted && !reduceMotion {
                    routeStarted = true
                }
            }
    }

    private func closingSection(roomy: Bool) -> some View {
        VStack(spacing: roomy ? VesumSpacing.medium : 12) {
            Image(.reflectionDots)
                .resizable()
                .scaledToFit()
                .frame(width: roomy ? 112 : 96, height: roomy ? 112 : 96)
                .scaleEffect(reduceMotion ? 1 : (dotsBreathing ? 1.03 : 1.0))
                .animation(reduceMotion ? nil : .easeInOut(duration: 4).repeatForever(autoreverses: true), value: dotsBreathing)
                .onAppear {
                    guard !reduceMotion, !dotsBreathing else { return }
                    dotsBreathing = true
                }
                .accessibilityHidden(true)

            VStack(spacing: 4) {
                Text("Your choice is just one.")
                    .foregroundStyle(VesumColors.textPrimary)
                Text("But it's never the only one.")
                    .foregroundStyle(VesumColors.choiceQuestion)
            }
            .font(roomy
                  ? .system(size: roomyMessage, weight: .black, design: .rounded)
                  : .system(.title2, design: .rounded, weight: .black))
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)

            VStack(spacing: 2) {
                Text("vesum\(Text(".").foregroundStyle(VesumColors.terracotta))")
                    .font(roomy
                          ? .system(size: roomyWordmark, weight: .black, design: .rounded)
                          : .system(.title2, design: .rounded, weight: .black))
                    .foregroundStyle(VesumColors.textPrimary)
                    .accessibilityLabel("Vesum")
                Text("Every trace adds up.")
                    .font(.system(roomy ? .body : .subheadline, design: .rounded, weight: .bold))
                    .foregroundStyle(VesumColors.textSecondary)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, roomy ? VesumSpacing.small : 0)
    }

    private func actions() -> some View {
        VStack(spacing: 6) {
            Button(action: onExploreAgain) {
                Label {
                    Text("Explore again")
                        .fixedSize(horizontal: false, vertical: true)
                } icon: {
                    Image(systemName: "arrow.counterclockwise")
                        .accessibilityHidden(true)
                }
                .font(.system(.headline, design: .rounded, weight: .bold))
                .foregroundStyle(VesumColors.ivory)
                .frame(maxWidth: .infinity, minHeight: 44)
            }
            .vesumActionStyle(primary: true)
            .tint(VesumColors.forest)
            .keyboardShortcut(.defaultAction)

            Button(action: onSources) {
                Text("Sources & notes")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(VesumColors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
            .accessibilityLabel("Sources and notes")
        }
        .frame(maxWidth: 520)
    }
}

private extension View {
    func entrance(appeared: Bool, reduceMotion: Bool, delay: Double) -> some View {
        modifier(ReflectionEntranceModifier(appeared: appeared, reduceMotion: reduceMotion, delay: delay))
    }
}

private struct ReflectionEntranceModifier: ViewModifier {
    let appeared: Bool
    let reduceMotion: Bool
    let delay: Double

    func body(content: Content) -> some View {
        content
            .opacity(appeared || reduceMotion ? 1 : 0)
            .offset(y: appeared || reduceMotion ? 0 : 12)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.45).delay(delay), value: appeared)
    }
}
