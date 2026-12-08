enum ConsequenceStep {
    case generalWaste
    case mixedCollection
    case finalDisposal
    case separated
    case separateCollection
    case sorting
    case possibleRecycling

    var title: String {
        switch self {
        case .generalWaste: "General waste"
        case .mixedCollection: "Mixed collection"
        case .finalDisposal: "Possible final disposal"
        case .separated: "Separated"
        case .separateCollection: "Collection"
        case .sorting: "Sorting"
        case .possibleRecycling: "Possible recycling"
        }
    }

    var explanation: String {
        switch self {
        case .generalWaste: "The bottle goes into the general waste bin."
        case .mixedCollection: "It may be collected together with mixed waste."
        case .finalDisposal: "It could go to a disposal site without the plastic being recovered."
        case .separated: "You set the bottle apart from general waste."
        case .separateCollection: "Where a suitable service exists, the bottle may be collected separately."
        case .sorting: "The bottle may be sorted by material."
        case .possibleRecycling: "If accepted and properly processed, the plastic can be recovered for recycling."
        }
    }
}

struct ConsequenceProgress {
    let choice: DisposalChoice
    let steps: [ConsequenceStep]
    private(set) var index = 0

    init(choice: DisposalChoice) {
        self.choice = choice
        switch choice {
        case .generalWaste:
            steps = [.generalWaste, .mixedCollection, .finalDisposal]
        case .sortedForRecycling:
            steps = [.separated, .separateCollection, .sorting, .possibleRecycling]
        }
    }

    var heading: String {
        switch choice {
        case .generalWaste: "Where could it go?"
        case .sortedForRecycling: "A different possible path."
        }
    }

    var takeaway: String {
        switch choice {
        case .generalWaste:
            "Once mixed with general waste, recovering materials can become more difficult."
        case .sortedForRecycling:
            "Sorting can help materials reach recycling, but recovery depends on local systems."
        }
    }

    var step: ConsequenceStep { steps[index] }
    var isLast: Bool { index == steps.count - 1 }

    mutating func advance() {
        index = min(index + 1, steps.count - 1)
    }

    mutating func goBack() {
        index = max(index - 1, 0)
    }
}
