import SwiftUI

struct VesumPanelScrollTarget: Equatable {
    let id: String
    let anchor: UnitPoint
    let revision: Int
}

struct VesumPanel<Content: View>: View {
    @Environment(\.colorSchemeContrast) private var contrast
    private let maxHeight: CGFloat?
    private let scrollTarget: VesumPanelScrollTarget?
    private let glassTint: Color?
    private let content: Content

    init(
        maxHeight: CGFloat? = nil,
        scrollTarget: VesumPanelScrollTarget? = nil,
        glassTint: Color? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.maxHeight = maxHeight
        self.scrollTarget = scrollTarget
        self.glassTint = glassTint
        self.content = content()
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 26)

        let panel = ViewThatFits(in: .vertical) {
            content.fixedSize(horizontal: false, vertical: true)

            ScrollViewReader { scroll in
                ScrollView { content }
                    .onChange(of: scrollTarget, initial: true) { _, target in
                        if let target {
                            scroll.scrollTo(target.id, anchor: target.anchor)
                        }
                    }
            }
            .clipShape(shape)
        }
        .frame(maxHeight: maxHeight)

        if contrast == .increased {
            panel
                .background(VesumColors.surface, in: shape)
                .overlay {
                    shape.strokeBorder(VesumColors.outline)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
        } else {
            panel.glassEffect(.regular.tint(glassTint), in: shape)
        }
    }
}
