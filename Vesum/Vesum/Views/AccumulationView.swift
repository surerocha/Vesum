import SwiftUI
import UIKit

struct AccumulationView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverEnabled
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.colorSchemeContrast) private var contrast
    @AccessibilityFocusState(for: .voiceOver) private var focusedMoment: AccumulationMoment?
    @Binding var moment: AccumulationMoment
    @Binding var simulation: WasteSimulation
    let onContinue: () -> Void

    @State private var didAdjustControls = false
    @ScaledMetric(relativeTo: .largeTitle) private var countSize = 68.0

    var body: some View {
        ZStack {
            switch moment {
            case .reveal:
                CollectiveReveal(titleFocus: $focusedMoment) {
                    withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.22)) {
                        moment = .simulation
                    }
                }
                .transition(.opacity)
            case .simulation:
                simulationContent
                    .transition(.opacity)
            }
        }
        .background(VesumColors.background.ignoresSafeArea())
        .vesumNavigationBar()
        .onChange(of: moment) { _, newMoment in
            focusedMoment = newMoment
        }
    }

    private var simulationContent: some View {
        GeometryReader { geometry in
            let layout = VesumSceneLayout(viewport: geometry.size)
            let roomy = layout.balancesVertically
            let compactHeight = geometry.size.height < 560
            let columns = layout.hasLandscapeColumns(sizeClass: horizontalSizeClass, typeSize: dynamicTypeSize)
            let columnWidth = layout.columnWidth(compact: 640, wide: columns ? 1000 : 680)
            let artworkWidth = columns ? (columnWidth - VesumSpacing.extraLarge) / 2 : columnWidth
            let pinFooter = geometry.size.width < 560 && !compactHeight && !dynamicTypeSize.isAccessibilitySize
            let composition = columns
                ? AnyLayout(HStackLayout(alignment: .center, spacing: VesumSpacing.extraLarge))
                : AnyLayout(VStackLayout(alignment: .leading, spacing: compactHeight ? 12 : VesumSpacing.medium))

            ScrollView {
                composition {
                    if !columns {
                        counter
                    }

                    BottleCluster(simulation: simulation, reduceMotion: reduceMotion, availableWidth: artworkWidth)
                        .frame(maxWidth: artworkWidth)

                    VStack(alignment: .leading, spacing: roomy ? VesumSpacing.large : VesumSpacing.medium) {
                        if columns {
                            counter
                        }
                        controls
                            .frame(maxWidth: layout.hasWideColumn ? 500 : .infinity)
                        if !pinFooter {
                            simulationFooter
                                .frame(maxWidth: 520)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .vesumContentWidth(columnWidth, inset: layout.horizontalInset)
                .padding(.vertical, VesumSpacing.small)
                .frame(maxWidth: .infinity, minHeight: layout.minimumHeight)
            }
            .vesumScrollBehavior()
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if pinFooter {
                    simulationFooter
                        .frame(maxWidth: 520)
                        .padding(.horizontal, layout.horizontalInset)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, VesumSpacing.small)
                        .background(VesumColors.forest)
                }
            }
        }
        .foregroundStyle(VesumColors.ivory)
        .tint(VesumColors.warmYellow)
        .background(VesumColors.forest.ignoresSafeArea())
        .sensoryFeedback(.selection, trigger: simulation) { _, _ in didAdjustControls }
        .task(id: simulation) {
            guard didAdjustControls && voiceOverEnabled else { return }
            let announcement = summary
            do {
                try await Task.sleep(for: .milliseconds(300))
                AccessibilityNotification.Announcement(announcement).post()
            } catch {
                // A newer selection supersedes this announcement.
            }
        }
    }

    private var counter: some View {
        VStack(alignment: .leading, spacing: VesumSpacing.small) {
            VStack(alignment: .leading, spacing: 2) {
                Text("One seems small.")
                    .font(.system(.title3, design: .rounded, weight: .semibold))
                    .foregroundStyle(secondaryInk)
                Text("Until it adds up.")
                    .font(.system(.largeTitle, design: .rounded, weight: .black))
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            .accessibilityFocused($focusedMoment, equals: .simulation)

            ViewThatFits(in: .horizontal) {
                counterRow(HStackLayout(alignment: .firstTextBaseline, spacing: VesumSpacing.small))
                counterRow(VStackLayout(alignment: .leading, spacing: 0), compact: true)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(summary)

            ZStack(alignment: .topLeading) {
                Text("\(peopleLabel(WasteSimulation.People.hundred.rawValue)) × \(daysLabel(WasteSimulation.Days.thirty.rawValue))")
                    .hidden()
                Text("\(peopleLabel(simulation.people.rawValue)) × \(daysLabel(simulation.days.rawValue))")
            }
            .font(.subheadline.weight(.medium))
            .accessibilityHidden(true)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func counterRow(_ layout: some Layout, compact: Bool = false) -> some View {
        // Base the horizontal/vertical layout and its height on the widest result.
        let maximum = WasteSimulation(people: .hundred, days: .thirty).totalBottles
        return ZStack(alignment: .topLeading) {
            layout {
                totalLabel(maximum)
                Text("bottles").font(.system(.headline, design: .rounded))
            }
            .hidden()

            layout {
                total
                Text(simulation.totalBottles == 1 ? "bottle" : "bottles")
                    .font(.system(.headline, design: .rounded))
            }
        }
        .minimumScaleFactor(compact ? 0.65 : 1)
        .lineLimit(1)
    }

    private func totalLabel(_ amount: Int) -> some View {
        Text(amount.formatted(.number.locale(Locale(identifier: "en_US"))))
            .font(.system(size: countSize, weight: .black, design: .rounded))
            .foregroundStyle(VesumColors.warmYellow)
            .monospacedDigit()
    }

    private var total: some View {
        totalLabel(simulation.totalBottles)
            .contentTransition(.identity)
            .keyframeAnimator(initialValue: 1.0, trigger: simulation.totalBottles) { [reduceMotion] text, scale in
                text.scaleEffect(reduceMotion ? 1 : scale)
            } keyframes: { _ in
                LinearKeyframe(0.98, duration: 0.07)
                SpringKeyframe(1, duration: 0.20, spring: .smooth)
            }
    }

    private var secondaryInk: Color {
        VesumColors.ivory.opacity(contrast == .increased ? 1 : 0.86)
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: 10) {
            segments("People", options: WasteSimulation.People.allCases, selection: $simulation.people, label: peopleLabel)
            segments("Days", options: WasteSimulation.Days.allCases, selection: $simulation.days, label: daysLabel)
            Text("Hypothetical example — one bottle per person, per day.")
                .font(horizontalSizeClass == .regular ? .subheadline : .footnote)
                .foregroundStyle(secondaryInk)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var simulationFooter: some View {
        VStack(spacing: 12) {
            let emphasis = Text("Our perspective did.").bold().foregroundStyle(VesumColors.warmYellow)
            Text("The bottle didn't change. \(emphasis)")
                .font(.system(horizontalSizeClass == .regular ? .title3 : .subheadline,
                              design: .rounded, weight: .semibold))
                .foregroundStyle(secondaryInk)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            continueButton
        }
        .frame(maxWidth: .infinity)
    }

    private func segments<Option: RawRepresentable & Hashable>(
        _ title: String, options: [Option], selection: Binding<Option>, label: @escaping (Int) -> String
    ) -> some View where Option.RawValue == Int {
        let updatingSelection = Binding<Option>(
            get: { selection.wrappedValue },
            set: { option in
                guard selection.wrappedValue != option else { return }
                didAdjustControls = true
                selection.wrappedValue = option
            }
        )

        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(spacing: VesumSpacing.small))

        return layout {
            Text(LocalizedStringKey(title))
                .font(.body.weight(.semibold))
                .frame(minWidth: 74, alignment: .leading)
                .accessibilityHidden(true)

            if dynamicTypeSize.isAccessibilitySize {
                Picker(selection: updatingSelection) {
                    ForEach(options, id: \.self) { option in
                        Text(label(option.rawValue)).tag(option)
                    }
                } label: {
                    Text(LocalizedStringKey(title))
                } currentValueLabel: {
                    Text(label(selection.wrappedValue.rawValue))
                        .frame(minWidth: 44, minHeight: 44)
                }
                .pickerStyle(.menu)
                .accessibilityLabel(Text(LocalizedStringKey(title)))
            } else {
                let selectedIndex = options.firstIndex(of: selection.wrappedValue) ?? 0

                GeometryReader { geometry in
                    let segmentWidth = geometry.size.width / CGFloat(options.count)
                    HStack(spacing: 0) {
                        ForEach(options, id: \.self) { option in
                            let selected = selection.wrappedValue == option

                            Button {
                                updatingSelection.wrappedValue = option
                            } label: {
                                Text(option.rawValue, format: .number)
                                    .font(.body.weight(selected ? .bold : .medium))
                                    .foregroundStyle(selected ? VesumColors.forest : VesumColors.ivory)
                                    .frame(width: segmentWidth, height: geometry.size.height)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(label(option.rawValue))
                            .accessibilityAddTraits(selected ? [.isSelected] : [])
                        }
                    }
                    .background(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(VesumColors.warmYellow)
                            .frame(width: segmentWidth)
                            .offset(x: segmentWidth * CGFloat(selectedIndex))
                            .animation(reduceMotion ? nil : .easeInOut(duration: 0.20), value: selectedIndex)
                            .allowsHitTesting(false)
                    }
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel(Text(LocalizedStringKey(title)))
                    .contentShape(Rectangle())
                    .gesture(SegmentPan { x in
                        guard segmentWidth > 0 else { return }
                        let index = Int(max(0, min(x / segmentWidth, CGFloat(options.count - 1))))
                        updatingSelection.wrappedValue = options[index]
                    })
                }
                .frame(minWidth: 44 * CGFloat(options.count))
                .frame(height: 44)
                .padding(3)
                .background(VesumColors.ivory.opacity(contrast == .increased ? 0.05 : 0.11),
                            in: RoundedRectangle(cornerRadius: 13))
                .overlay {
                    if contrast == .increased {
                        RoundedRectangle(cornerRadius: 13)
                            .strokeBorder(VesumColors.ivory)
                            .allowsHitTesting(false)
                    }
                }
            }
        }
    }

    private var continueButton: some View {
        Button(action: onContinue) {
            Text("See the bigger picture")
                .fixedSize(horizontal: false, vertical: true)
            .font(.system(.headline, design: .rounded, weight: .bold))
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 44)
        }
        .vesumActionStyle(primary: true)
        .keyboardShortcut(.defaultAction)
        .tint(VesumColors.warmYellow)
        .foregroundStyle(VesumColors.forest)
    }

    private var bottleCount: String {
        let amount = simulation.totalBottles.formatted(.number.locale(Locale(identifier: "en_US")))
        return simulation.totalBottles == 1 ? "\(amount) bottle" : "\(amount) bottles"
    }

    private var summary: String {
        let participants = peopleLabel(simulation.people.rawValue)
        let duration = daysLabel(simulation.days.rawValue)
        return "\(participants) using one bottle each day for \(duration). Total used: \(bottleCount). Hypothetical example."
    }

    private func peopleLabel(_ value: Int) -> String {
        value == 1 ? "1 person" : "\(value) people"
    }

    private func daysLabel(_ value: Int) -> String {
        value == 1 ? "1 day" : "\(value) days"
    }
}


private struct SegmentPan: UIGestureRecognizerRepresentable {
    let selectAt: (CGFloat) -> Void

    func makeCoordinator(converter: CoordinateSpaceConverter) -> DirectionDelegate {
        DirectionDelegate()
    }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let recognizer = UIPanGestureRecognizer()
        recognizer.maximumNumberOfTouches = 1
        recognizer.delegate = context.coordinator
        return recognizer
    }

    func handleUIGestureRecognizerAction(_ recognizer: UIPanGestureRecognizer, context: Context) {
        switch recognizer.state {
        case .began, .changed, .ended:
            selectAt(context.converter.localLocation.x)
        default:
            break
        }
    }

    final class DirectionDelegate: NSObject, UIGestureRecognizerDelegate {
        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            guard let pan = gestureRecognizer as? UIPanGestureRecognizer else { return false }
            let translation = pan.translation(in: pan.view)
            return abs(translation.x) > abs(translation.y)
        }

        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer
        ) -> Bool {
            (other.view as? UIScrollView)?.panGestureRecognizer === other
        }
    }
}
