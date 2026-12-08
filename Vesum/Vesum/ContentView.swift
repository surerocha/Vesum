import SwiftUI

struct ContentView: View {
    @State private var experience = ExperienceState()

    var body: some View {
        NavigationStack(path: $experience.path) {
            ChoiceView { experience.choose($0) }
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: ExperienceStep.self) { step in
                    switch step {
                    case .choice:
                        ChoiceView { experience.choose($0) }
                    case .consequence(let choice):
                        ConsequenceView(choice: choice) {
                            experience.tryOtherPath()
                        } onContinue: {
                            experience.continueFromConsequence()
                        }
                        .id(choice)
                    case .accumulation:
                        AccumulationView(simulation: $experience.simulation, choice: experience.choice) {
                            experience.continueFromAccumulation()
                        }
                    case .reality:
                        realityPlaceholder
                    case .reflection:
                        EmptyView()
                    }
                }
        }
        .tint(VesumColors.textPrimary)
    }

    private var realityPlaceholder: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: VesumSpacing.medium) {
                Text("The bigger picture")
                    .font(VesumTypography.title)
                    .accessibilityAddTraits(.isHeader)
                Text("The next scene will explore waste beyond plastic bottles.")
                    .foregroundStyle(VesumColors.textSecondary)
            }
            .frame(maxWidth: 560, alignment: .leading)
            .padding(VesumSpacing.large)
            .frame(maxWidth: .infinity)
        }
        .foregroundStyle(VesumColors.textPrimary)
        .background(VesumColors.background.ignoresSafeArea())
        .toolbar(.visible, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
