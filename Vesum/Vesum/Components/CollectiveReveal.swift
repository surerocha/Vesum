import SwiftUI

struct CollectiveReveal: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var phaseFeedback = 0
    @State private var revealPhase = RevealPhase.person

    @ScaledMetric(relativeTo: .title) private var titleSize = 28.0

    let titleFocus: AccessibilityFocusState<AccumulationMoment?>.Binding
    let onContinue: () -> Void

    private let backdrop = Color(.collectiveArtworkBackground)

    var body: some View {
        GeometryReader { geometry in
            let minimumHeight = titleSize * 3 + 320

            if dynamicTypeSize.isAccessibilitySize && geometry.size.height < minimumHeight {
                ScrollView {
                    scene(in: CGSize(width: geometry.size.width, height: minimumHeight), scrollable: true)
                        .frame(height: minimumHeight)
                }
            } else {
                scene(in: geometry.size, scrollable: false)
            }
        }
        .background(backdrop.ignoresSafeArea())
        .tint(VesumColors.forest)
        .toolbarBackground(backdrop, for: .navigationBar)
        .toolbarBackgroundVisibility(.visible, for: .navigationBar)
        .sensoryFeedback(.impact(weight: .light), trigger: phaseFeedback)
        .task(id: reduceMotion) { await revealCommunity() }
    }

    private func scene(in size: CGSize, scrollable: Bool) -> some View {
        let layout = VesumSceneLayout(viewport: size)
        let maxButtonWidth: CGFloat = min(520, size.width - layout.horizontalInset * 2)
        let titleReserve = titleSize * 1.6 + VesumSpacing.small
        let crowdHeight = scrollable ? max(220, size.height * 0.42) : max(260, size.height - titleReserve - 150)

        return ZStack(alignment: .topLeading) {
            VStack(alignment: .leading, spacing: 0) {
                Spacer()
                    .frame(height: titleReserve)

                crowdArea(height: crowdHeight)
                    .frame(maxWidth: .infinity)
                    .frame(height: crowdHeight)
                    .accessibilityElement(children: .ignore)
                    .accessibilityAddTraits(.isImage)
                    .accessibilityLabel("A community of people holding bottles. The person in the center is highlighted and labeled you.")

                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

            VStack {
                topLegibilityGradient
                    .frame(height: titleReserve + 110)
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .allowsHitTesting(false)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 0) {
                Text("You're not the only one.")
                    .font(.system(size: titleSize, weight: .black, design: .rounded))
                    .foregroundStyle(VesumColors.forest)
                    .tracking(-0.84)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityFocused(titleFocus, equals: .reveal)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, layout.horizontalInset)
                    .padding(.top, VesumSpacing.small)
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

            VStack(spacing: VesumSpacing.small) {
                Spacer(minLength: 0)

                Text("And many others, every day.")
                    .font(.system(.headline, design: .rounded, weight: .semibold))
                    .foregroundStyle(VesumColors.forest)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, layout.horizontalInset)

                advanceButton
                    .frame(maxWidth: maxButtonWidth)
                    .padding(.horizontal, layout.horizontalInset)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.bottom, VesumSpacing.small)
            .background(alignment: .bottom) {
                bottomLegibilityGradient
                    .frame(height: max(160, size.height * 0.28))
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
    }

    private enum RevealPhase: Int, Comparable {
        case person = 0
        case neighbors = 1
        case community = 2

        static func < (lhs: RevealPhase, rhs: RevealPhase) -> Bool { lhs.rawValue < rhs.rawValue }
    }

    private struct CrowdMember: Identifiable {
        let id: Int
        let position: CGPoint
        let distance: CGFloat
        let portrait: ImageResource
        let width: CGFloat
        let height: CGFloat
        let opacity: Double
        var isNeighbor: Bool
        var order: Int
    }

    private static let portraits: [ImageResource] = [.crowdPerson1, .crowdPerson2, .crowdPerson3, .crowdPerson4]
    // Original SVG proportions (width/height).
    private static let portraitAspect: CGFloat = 48.0 / 65.0
    private static let youAspect: CGFloat = 48.0 / 65.0

    private func crowdArea(height: CGFloat) -> some View {
        GeometryReader { geometry in
            let size = CGSize(width: geometry.size.width, height: height)
            let phase = reduceMotion ? .community : revealPhase
            let averageWidth: CGFloat = size.width >= 700 ? 62 : 60
            let youWidth = min(100, max(78, averageWidth * 1.35))
            let youHeight = youWidth / Self.youAspect
            let center = CGPoint(x: size.width * 0.5, y: size.height * 0.46)
            let members = crowdLayout(in: size, center: center, youWidth: youWidth, youHeight: youHeight)

            ZStack {
                // Crowd bleeds to edges; figures are positioned in the full area.
                ForEach(members) { member in
                    let visible = isVisible(member: member, phase: phase)
                    let delay = revealDelay(for: member, members: members, phase: phase)

                    Image(member.portrait)
                        .resizable()
                        .scaledToFit()
                        .frame(width: member.width, height: member.height)
                        .opacity(member.opacity * (visible ? 1 : 0))
                        .scaleEffect(visible || reduceMotion ? 1 : 0.6)
                        .animation(reduceMotion ? nil : .spring(response: 0.42, dampingFraction: 0.72).delay(delay), value: visible)
                        .position(member.position)
                        .accessibilityHidden(true)
                }

                highlightHalo(youWidth: youWidth)
                    .position(center)
                    .opacity(1)
                    .animation(reduceMotion ? nil : .easeOut(duration: 0.35), value: phase >= .person)

                highlightedYou(width: youWidth, height: youHeight)
                    .position(center)
                    .scaleEffect(phase >= .neighbors ? 1 : 1.04)
                    .animation(reduceMotion ? nil : .spring(response: 0.45, dampingFraction: 0.75), value: phase >= .neighbors)
                    .accessibilityHidden(true)
            }
            .frame(width: size.width, height: size.height)
        }
    }

    private func isVisible(member: CrowdMember, phase: RevealPhase) -> Bool {
        switch phase {
        case .person:
            return false
        case .neighbors:
            return member.isNeighbor
        case .community:
            return true
        }
    }

    private func revealDelay(for member: CrowdMember, members: [CrowdMember], phase: RevealPhase) -> Double {
        guard !reduceMotion else { return 0 }
        let neighbors = members.filter(\.isNeighbor)
        let others = members.filter { !$0.isNeighbor }
        let totalWindow = 0.6
        if member.isNeighbor {
            let index = neighbors.firstIndex(where: { $0.id == member.id }) ?? 0
            let count = max(1, neighbors.count - 1)
            return totalWindow * 0.45 * Double(index) / Double(count)
        } else {
            let index = others.firstIndex(where: { $0.id == member.id }) ?? 0
            let count = max(1, others.count - 1)
            return 0.12 + totalWindow * 0.55 * Double(index) / Double(count)
        }
    }

    private func crowdLayout(in size: CGSize, center: CGPoint, youWidth: CGFloat, youHeight: CGFloat) -> [CrowdMember] {
        let isPad = size.width >= 700
        let baseWidth: CGFloat = isPad ? 62 : 60
        let columns = isPad ? max(10, Int((size.width / 92).rounded())) : 6
        let rows = isPad ? max(9, Int((size.height / 88).rounded())) : 9

        let xSpacing = size.width / CGFloat(max(columns - 1, 1)) * 0.98
        let ySpacing = max(58, size.height / CGFloat(max(rows - 1, 1)))
        let startX = -xSpacing * 0.15
        let startY = -ySpacing * 0.10

        var members: [CrowdMember] = []
        var id = 0

        for row in 0..<rows {
            let depth = CGFloat(row) / CGFloat(max(rows - 1, 1)) // 0 top, 1 bottom
            let rowOffset = row.isMultiple(of: 2) ? 0.0 : xSpacing * 0.5
            let colsInRow = columns + (row.isMultiple(of: 2) ? 1 : 1)
            for col in 0..<colsInRow {
                let jitterX = deterministicJitter(seed: row * 131 + col * 17 + 3) * xSpacing * 0.18
                let jitterY = deterministicJitter(seed: row * 59 + col * 97 + 11) * ySpacing * 0.16
                let x = startX + CGFloat(col) * xSpacing + rowOffset + jitterX
                let y = startY + CGFloat(row) * ySpacing + jitterY

                let dx = x - center.x
                let dy = y - center.y
                let distance = hypot(dx, dy)

                // Keep a clear area around "you".
                let clearRadius = youWidth * 0.95
                if distance < clearRadius { continue }

                let scale = (0.72 + depth * 0.40) * (isPad ? 1.05 : 1.0)
                let width = baseWidth * scale
                let height = width / Self.portraitAspect
                let opacity = 0.52 + depth * 0.48

                // Alternate portraits so none repeats adjacent.
                let portraitIndex = portraitIndexFor(row: row, col: col)
                let portrait = Self.portraits[portraitIndex]

                // Avoid duplicates too close? grid already controls.
                members.append(CrowdMember(
                    id: id,
                    position: CGPoint(x: x, y: y),
                    distance: distance,
                    portrait: portrait,
                    width: width,
                    height: height,
                    opacity: opacity,
                    isNeighbor: false,
                    order: 0
                ))
                id += 1
            }
        }

        // Sort by distance for reveal order and determine neighbors.
        let sortedByDistance = members.sorted { $0.distance < $1.distance }
        let neighborIDs = Set(sortedByDistance.prefix(8).map(\.id))

        // Assign ring/order.
        var orderedNeighbors: [Int] = []
        var orderedOthers: [Int] = []
        for member in sortedByDistance {
            if neighborIDs.contains(member.id) {
                orderedNeighbors.append(member.id)
            } else {
                orderedOthers.append(member.id)
            }
        }
        let neighborOrder = Dictionary(uniqueKeysWithValues: orderedNeighbors.enumerated().map { ($1, $0) })
        let otherOrder = Dictionary(uniqueKeysWithValues: orderedOthers.enumerated().map { ($1, $0) })

        return members.map { member in
            var copy = member
            copy.isNeighbor = neighborIDs.contains(member.id)
            copy.order = copy.isNeighbor ? (neighborOrder[member.id] ?? 0) : (otherOrder[member.id] ?? 0)
            return copy
        }
    }

    private func portraitIndexFor(row: Int, col: Int) -> Int {
        // Checker-like alternation so adjacent (horizontal/vertical/diagonal-ish) differs.
        let base = (row % 2 == 0) ? 0 : 2
        let index = (base + col) % Self.portraits.count
        return index
    }

    private func deterministicJitter(seed: Int) -> CGFloat {
        // Returns -1...1 deterministically.
        let x = sin(Double(seed) * 12.9898) * 43758.5453
        let frac = x - floor(x)
        return CGFloat(frac * 2 - 1)
    }

    private func highlightHalo(youWidth: CGFloat) -> some View {
        let diameter = youWidth * 1.7
        return Circle()
            .fill(Color(red: 0.95, green: 0.92, blue: 0.85))
            .frame(width: diameter, height: diameter)
            .overlay {
                Circle()
                    .strokeBorder(Color.white.opacity(0.35), lineWidth: 1)
            }
            .accessibilityHidden(true)
    }

    private func highlightedYou(width: CGFloat, height: CGFloat) -> some View {
        VStack(spacing: 4) {
            Text("you")
                .font(.system(size: max(12, width * 0.17), weight: .bold, design: .rounded))
                .foregroundStyle(VesumColors.ivory)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(VesumColors.forest, in: Capsule())

            Image(.crowdYou)
                .resizable()
                .scaledToFit()
                .frame(width: width, height: height)
        }
        .accessibilityHidden(true)
    }

    private var topLegibilityGradient: some View {
        LinearGradient(
            colors: [
                Color(.collectiveArtworkBackground).opacity(0.98),
                Color(.collectiveArtworkBackground).opacity(0.90),
                Color(.collectiveArtworkBackground).opacity(0.0)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private var bottomLegibilityGradient: some View {
        LinearGradient(
            colors: [
                VesumColors.ivory.opacity(0.0),
                VesumColors.ivory.opacity(0.82),
                VesumColors.ivory.opacity(0.96)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private func revealCommunity() async {
        if reduceMotion {
            if revealPhase != .community {
                phaseFeedback += 1
            }
            revealPhase = .community
            return
        }

        guard revealPhase != .community else { return }

        do {
            try await Task.sleep(for: .milliseconds(260))
            withAnimation(.easeInOut(duration: 0.45)) { revealPhase = .neighbors }
            phaseFeedback += 1
            try await Task.sleep(for: .milliseconds(420))
            withAnimation(.easeOut(duration: 0.35)) { revealPhase = .community }
            phaseFeedback += 1
        } catch {
            // Leaving the reveal cancels the sequence.
        }
    }

    private var advanceButton: some View {
        Button(action: onContinue) {
            Text("See how it adds up")
                .font(.system(.headline, design: .rounded, weight: .bold))
                .foregroundStyle(VesumColors.ivory)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(.glassProminent)
        .tint(VesumColors.forest)
        .keyboardShortcut(.defaultAction)
    }
}
