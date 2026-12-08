import SwiftUI

struct AccumulationView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverEnabled
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Binding var simulation: WasteSimulation
    let choice: DisposalChoice?
    let onContinue: () -> Void

    @State private var phase: Phase = .bottle
    @State private var didAdjustControls = false

    var body: some View {
        GeometryReader { geometry in
            let wide = geometry.size.width >= 760 && !dynamicTypeSize.isAccessibilitySize
            let layout = wide
                ? AnyLayout(HStackLayout(alignment: .center, spacing: VesumSpacing.extraLarge))
                : AnyLayout(VStackLayout(alignment: .leading, spacing: VesumSpacing.medium))

            ScrollView {
                VStack(alignment: .leading, spacing: VesumSpacing.medium) {
                    Text("You're not the only one.")
                        .font(VesumTypography.title)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)

                    layout {
                        visualization
                        controls
                            .frame(maxWidth: wide ? 360 : .infinity)
                    }

                    VStack(alignment: .leading, spacing: VesumSpacing.small) {
                        Text("The bottle didn't change. Our perspective did.")
                            .font(.body.weight(.semibold))
                        if let choice {
                            Text(context(for: choice))
                                .foregroundStyle(VesumColors.textSecondary)
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)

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
        .task(id: reduceMotion) {
            await revealCollective()
        }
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

    private var visualization: some View {
        VStack(alignment: .leading, spacing: VesumSpacing.small) {
            Text("One seems small. Until it adds up.")
                .font(VesumTypography.question)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)

            ZStack {
                if phase == .simulation {
                    BottleCluster(simulation: simulation, reduceMotion: reduceMotion)
                        .transition(.opacity)
                } else {
                    CollectiveReveal(expanded: phase == .people, reduceMotion: reduceMotion)
                        .transition(.opacity)
                }
            }
            .accessibilityHidden(true)

            Text(bottleCount)
                .font(VesumTypography.title)
                .monospacedDigit()
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityLabel(summary)

            if simulation.bottlesPerGroup > 1 {
                Text("Each group = \(simulation.bottlesPerGroup) bottles")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(VesumColors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: VesumSpacing.small) {
            Text("Imagine one bottle per person, every day.")
                .foregroundStyle(VesumColors.textSecondary)
                .fixedSize(horizontal: false, vertical: true)

            segments("People", options: WasteSimulation.People.allCases, selection: $simulation.people)
            segments("Days", options: WasteSimulation.Days.allCases, selection: $simulation.days)

            Text("Hypothetical example — not an actual consumption average.")
                .font(.subheadline)
                .foregroundStyle(VesumColors.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func segments<Option: RawRepresentable & Hashable>(
        _ title: LocalizedStringKey, options: [Option], selection: Binding<Option>
    ) -> some View where Option.RawValue == Int {
        let updatingSelection = Binding<Option>(
            get: { selection.wrappedValue },
            set: { option in
                if selection.wrappedValue != option {
                    didAdjustControls = true
                    selection.wrappedValue = option
                }
                finishReveal()
            }
        )

        return VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.headline).accessibilityHidden(true)

            if dynamicTypeSize.isAccessibilitySize {
                Picker(selection: updatingSelection) {
                    ForEach(options, id: \.self) { option in
                        Text(option.rawValue, format: .number).tag(option)
                    }
                } label: {
                    Text(title)
                } currentValueLabel: {
                    Text(selection.wrappedValue.rawValue, format: .number)
                        .frame(minWidth: 44, minHeight: 44)
                }
                .pickerStyle(.menu)
                .accessibilityLabel(Text(title))
            } else {
                HStack(spacing: 4) {
                    ForEach(options, id: \.self) { option in
                        let selected = selection.wrappedValue == option

                        Button {
                            updatingSelection.wrappedValue = option
                        } label: {
                            Text(option.rawValue, format: .number)
                                .font(.body.weight(selected ? .bold : .medium))
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .background(
                                    selected ? VesumColors.textPrimary : VesumColors.surface,
                                    in: RoundedRectangle(cornerRadius: 12)
                                )
                                .foregroundStyle(selected ? VesumColors.background : VesumColors.textPrimary)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(selected ? [.isSelected] : [])
                    }
                }
                .padding(4)
                .background(VesumColors.surface, in: RoundedRectangle(cornerRadius: 16))
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(VesumColors.outline, lineWidth: 1)
                        .allowsHitTesting(false)
                }
                .accessibilityElement(children: .contain)
                .accessibilityLabel(Text(title))
            }
        }
    }

    private var continueButton: some View {
        Button(action: onContinue) {
            Text("See the bigger picture")
                .font(.headline)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(.borderedProminent)
        .tint(VesumColors.textPrimary)
        .foregroundStyle(VesumColors.background)
    }

    private var bottleCount: String {
        let amount = simulation.totalBottles.formatted(.number.locale(Locale(identifier: "en_US")))
        return simulation.totalBottles == 1 ? "\(amount) bottle" : "\(amount) bottles"
    }

    private var summary: String {
        let people = simulation.people.rawValue
        let days = simulation.days.rawValue
        let participants = people == 1 ? "1 person" : "\(people) people"
        let duration = days == 1 ? "1 day" : "\(days) days"
        return "\(participants) using one bottle each day for \(duration). Total used: \(bottleCount). Hypothetical example."
    }

    private func context(for choice: DisposalChoice) -> String {
        switch choice {
        case .generalWaste:
            "This bottle may not be recovered. The simulation counts bottles used."
        case .sortedForRecycling:
            "Sorting can help its materials reach recovery. The simulation counts bottles used."
        }
    }

    private func revealCollective() async {
        guard phase != .simulation else { return }
        do {
            if phase == .bottle {
                try await Task.sleep(for: .milliseconds(reduceMotion ? 0 : 240))
                guard phase == .bottle else { return }
                withAnimation(.easeInOut(duration: reduceMotion ? 0.12 : 0.42)) {
                    phase = .people
                }
            }
            try await Task.sleep(for: .milliseconds(reduceMotion ? 260 : 620))
            finishReveal()
        } catch {
            // SwiftUI cancels the sequence when the view goes offscreen.
        }
    }

    private func finishReveal() {
        guard phase != .simulation else { return }
        withAnimation(.easeInOut(duration: reduceMotion ? 0.12 : 0.22)) {
            phase = .simulation
        }
    }

    private enum Phase {
        case bottle
        case people
        case simulation
    }
}
