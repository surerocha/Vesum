import SwiftUI

struct ContentView: View {
    @State private var experience = ExperienceState()
    @State private var showingSources = false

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
                        AccumulationView(
                            moment: $experience.accumulationMoment,
                            simulation: $experience.simulation,
                            choice: experience.choice
                        ) {
                            experience.continueFromAccumulation()
                        }
                    case .reality:
                        RealityView {
                            experience.continueFromReality()
                        } onSources: {
                            showingSources = true
                        }
                    case .reflection:
                        ReflectionView {
                            experience.reset()
                        } onSources: {
                            showingSources = true
                        }
                    }
                }
        }
        .tint(VesumColors.textPrimary)
        .preferredColorScheme(
            experience.path.last == .accumulation && experience.accumulationMoment == .reveal ? .dark : nil
        )
        .sheet(isPresented: $showingSources) {
            SourcesSheet()
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
