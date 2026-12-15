import SwiftUI

struct ContentView: View {
    @State private var experience = ExperienceState()
    @State private var choiceFeedback = 0
    @State private var restartFeedback = 0
    @State private var showingSources = false

    var body: some View {
        NavigationStack(path: $experience.path) {
            ChoiceView(onChoice: choose)
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: ExperienceStep.self) { step in
                    switch step {
                    case .choice:
                        ChoiceView(onChoice: choose)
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
                            simulation: $experience.simulation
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
                            restartFeedback += 1
                            experience.reset()
                        } onSources: {
                            showingSources = true
                        }
                    }
                }
        }
        .sensoryFeedback(.impact(weight: .medium), trigger: choiceFeedback)
        .sensoryFeedback(.impact, trigger: restartFeedback)
        .tint(VesumColors.textPrimary)
        .preferredColorScheme(
            experience.path.last == .accumulation ? .dark : nil
        )
        .sheet(isPresented: $showingSources) {
            SourcesSheet()
        }
    }

    private func choose(_ choice: DisposalChoice) {
        choiceFeedback += 1
        experience.choose(choice)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
