import SwiftUI

struct AccumulationView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverEnabled
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @AccessibilityFocusState(for: .voiceOver) private var focusedMoment: AccumulationMoment?
    @Binding var moment: AccumulationMoment
    @Binding var simulation: WasteSimulation
    let choice: DisposalChoice?
    let onContinue: () -> Void

    @State private var didAdjustControls = false
    @ScaledMetric(relativeTo: .largeTitle) private var countSize = 68.0

    var body: some View {
        ZStack {
            switch moment {
            case .reveal:
                CollectiveReveal(titleFocus: $focusedMoment) {
                    show(.simulation)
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
            let wide = geometry.size.width >= 760 && !dynamicTypeSize.isAccessibilitySize
            let layout = wide
                ? AnyLayout(HStackLayout(alignment: .center, spacing: VesumSpacing.extraLarge))
                : AnyLayout(VStackLayout(alignment: .leading, spacing: VesumSpacing.medium))

            ScrollView {
                VStack(alignment: .leading, spacing: VesumSpacing.medium) {
                    layout {
                        VStack(alignment: .leading, spacing: VesumSpacing.small) {
                            counter
                            BottleCluster(simulation: simulation, reduceMotion: reduceMotion)
                        }
                        VStack(alignment: .leading, spacing: VesumSpacing.medium) {
                            controls
                            if let choice {
                                Text(context(for: choice))
                                    .font(.subheadline)
                                    .foregroundStyle(VesumColors.ivory.opacity(0.85))
                            }
                            takeaway
                        }
                        .frame(maxWidth: wide ? 360 : .infinity)
                    }

                    if dynamicTypeSize.isAccessibilitySize {
                        simulationActions
                    }
                }
                .frame(maxWidth: wide ? 940 : 560, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.vertical, VesumSpacing.small)
                .frame(maxWidth: .infinity)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !dynamicTypeSize.isAccessibilitySize {
                simulationActions
                    .frame(maxWidth: 560)
                    .padding(.horizontal, 20)
                    .frame(maxWidth: .infinity)
                    .background(VesumColors.forest)
            }
        }
        .foregroundStyle(VesumColors.ivory)
        .tint(VesumColors.warmYellow)
        .background(VesumColors.forest.ignoresSafeArea())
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
            Text("One seems small. Until it adds up.")
                .font(.system(.headline, design: .rounded))
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($focusedMoment, equals: .simulation)

            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: VesumSpacing.small) {
                    total
                    unitLabel
                }
                VStack(alignment: .leading, spacing: 0) {
                    total
                        .minimumScaleFactor(0.65)
                        .lineLimit(1)
                    unitLabel
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(summary)

            Text("\(peopleLabel(simulation.people.rawValue)) × \(daysLabel(simulation.days.rawValue))")
                .font(.subheadline.weight(.medium))
                .accessibilityHidden(true)

            Text("Hypothetical example — not an actual consumption average.")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(VesumColors.warmYellow)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .overlay {
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(VesumColors.warmYellow.opacity(0.65))
                }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var total: some View {
        Text(simulation.totalBottles.formatted(.number.locale(Locale(identifier: "en_US"))))
            .font(.system(size: countSize, weight: .black, design: .rounded))
            .foregroundStyle(VesumColors.warmYellow)
            .monospacedDigit()
    }

    private var unitLabel: some View {
        Text(simulation.totalBottles == 1 ? "bottle used" : "bottles used")
            .font(.system(.headline, design: .rounded))
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: VesumSpacing.small) {
            segments("People", options: WasteSimulation.People.allCases, selection: $simulation.people, label: peopleLabel)
            segments("Days", options: WasteSimulation.Days.allCases, selection: $simulation.days, label: daysLabel)
        }
        .padding(VesumSpacing.small)
        .background(VesumColors.ivory.opacity(0.08), in: RoundedRectangle(cornerRadius: 24))
    }

    private var takeaway: some View {
        VStack(spacing: 2) {
            Text("The bottle didn't change.")
            Text("Our perspective did.")
                .foregroundStyle(VesumColors.warmYellow)
        }
        .font(.system(.headline, design: .rounded, weight: .black))
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func segments<Option: RawRepresentable & Hashable>(
        _ title: LocalizedStringKey, options: [Option], selection: Binding<Option>, label: @escaping (Int) -> String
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
            Text(title)
                .font(.subheadline.weight(.semibold))
                .frame(minWidth: 54, alignment: .leading)
                .accessibilityHidden(true)

            if dynamicTypeSize.isAccessibilitySize {
                Picker(selection: updatingSelection) {
                    ForEach(options, id: \.self) { option in
                        Text(label(option.rawValue)).tag(option)
                    }
                } label: {
                    Text(title)
                } currentValueLabel: {
                    Text(label(selection.wrappedValue.rawValue))
                        .frame(minWidth: 44, minHeight: 44)
                }
                .pickerStyle(.menu)
                .accessibilityLabel(Text(title))
            } else {
                HStack(spacing: 0) {
                    ForEach(options, id: \.self) { option in
                        let selected = selection.wrappedValue == option

                        Button {
                            updatingSelection.wrappedValue = option
                        } label: {
                            Text(label(option.rawValue))
                                .font(.footnote.weight(selected ? .bold : .medium))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 2)
                                .padding(.vertical, 4)
                                .frame(minWidth: 44, maxWidth: .infinity, minHeight: 44)
                                .background {
                                    if selected {
                                        Capsule().fill(VesumColors.warmYellow)
                                            .overlay { Capsule().strokeBorder(VesumColors.forest) }
                                    }
                                }
                                .foregroundStyle(selected ? VesumColors.forest : VesumColors.ivory)
                                .contentShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(selected ? [.isSelected] : [])
                    }
                }
                .padding(3)
                .background(VesumColors.ivory.opacity(0.10), in: Capsule())
                .accessibilityElement(children: .contain)
                .accessibilityLabel(Text(title))
            }
        }
    }

    private var simulationActions: some View {
        VStack(spacing: 0) {
            Button(action: onContinue) {
                HStack {
                    Text("See the bigger picture")
                    Image(systemName: "arrow.forward").accessibilityHidden(true)
                }
                    .font(.system(.headline, design: .rounded, weight: .bold))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .foregroundStyle(VesumColors.forest)
            Button {
                show(.reveal)
            } label: {
                Text("Back to the people")
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
        }
    }

    private func show(_ nextMoment: AccumulationMoment) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.22)) {
            moment = nextMoment
        }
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

    private func context(for choice: DisposalChoice) -> String {
        switch choice {
        case .generalWaste:
            "This bottle may not be recovered."
        case .sortedForRecycling:
            "Sorting can help its materials reach recovery."
        }
    }
}
