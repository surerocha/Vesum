enum DisposalChoice: CaseIterable, Hashable {
    case generalWaste
    case sortedForRecycling
}

enum ExperienceStep: Hashable {
    case choice
    case consequence(DisposalChoice)
    case accumulation
    case reality
    case reflection
}

enum AccumulationMoment {
    case reveal
    case simulation
}

struct WasteSimulation: Equatable {
    enum People: Int, CaseIterable {
        case one = 1, ten = 10, hundred = 100
    }

    enum Days: Int, CaseIterable {
        case one = 1, seven = 7, thirty = 30
    }

    var people: People = .one
    var days: Days = .one

    var totalBottles: Int {
        people.rawValue * days.rawValue
    }

    var bottlesPerGroup: Int {
        switch totalBottles {
        case ...30: 1
        case ...300: 10
        default: 100
        }
    }

    var groupCount: Int { totalBottles / bottlesPerGroup }
}

struct ExperienceState {
    private(set) var choice: DisposalChoice?
    var accumulationMoment: AccumulationMoment = .reveal
    var simulation = WasteSimulation()
    var path: [ExperienceStep] = []

    mutating func choose(_ choice: DisposalChoice) {
        self.choice = choice
        path = [.consequence(choice)]
    }

    mutating func tryOtherPath() {
        guard case let .consequence(current) = path.last else { return }
        choose(current == .generalWaste ? .sortedForRecycling : .generalWaste)
    }

    mutating func continueFromConsequence() {
        guard case .consequence = path.last else { return }
        accumulationMoment = .reveal
        path.append(.accumulation)
    }

    mutating func continueFromAccumulation() {
        guard path.last == .accumulation else { return }
        path.append(.reality)
    }

    mutating func continueFromReality() {
        guard path.last == .reality else { return }
        path.append(.reflection)
    }

    mutating func reset() {
        self = ExperienceState()
    }
}
