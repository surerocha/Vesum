import SwiftUI

enum BrazilWasteEstimate {
    static let value = "81.6"
    static let unit = "million tonnes"
    static let context = "Estimated municipal solid waste generated in Brazil in 2024."
    static let credit = "Source: ABREMA, Panorama 2025."
}

struct SourcesSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: VesumSpacing.large) {
                    section("ABREMA — Panorama dos Resíduos Sólidos no Brasil 2025") {
                        Text("\(BrazilWasteEstimate.value) \(BrazilWasteEstimate.unit)")
                            .font(.headline)
                        Text(BrazilWasteEstimate.context)
                        Text("Section 3.1, Figure 3.1, printed page 20.")
                        Text("The figure covers municipal solid waste across Brazil, including many materials besides plastic bottles.")
                        if let url = URL(string: "https://www.abrema.org.br/panorama/") {
                            Link(destination: url) {
                                Label {
                                    Text("Open ABREMA’s Panorama").underline()
                                } icon: {
                                    Image(systemName: "arrow.up.right").accessibilityHidden(true)
                                }
                                .font(.body.weight(.semibold))
                                .foregroundStyle(VesumColors.textPrimary)
                                .frame(minHeight: 44)
                            }
                        }
                    }

                    divider

                    section("Brazilian National Solid Waste Policy") {
                        Text("Law No. 12,305/2010, Article 9.")
                        Text("The law prioritizes preventing waste, then reducing, reusing, recycling and treating it. Environmentally sound final disposal comes last, for residual waste.")
                        if let url = URL(string: "https://www.planalto.gov.br/ccivil_03/_ato2007-2010/2010/lei/l12305.htm") {
                            Link(destination: url) {
                                Label {
                                    Text("Read the law on Planalto").underline()
                                } icon: {
                                    Image(systemName: "arrow.up.right").accessibilityHidden(true)
                                }
                                .font(.body.weight(.semibold))
                                .foregroundStyle(VesumColors.textPrimary)
                                .frame(minHeight: 44)
                            }
                        }
                    }

                    divider

                    section("About the simulation") {
                        Text("This hypothetical example assumes one bottle used per person per day. Multiply people by days to get the total used.")
                        Text("The scenario illustrates accumulation. It provides no measured consumption or recycling rates and cannot tell us where each bottle ends up. Sorting can help recovery, but it does not guarantee recycling.")
                    }

                    divider

                    section("Local conditions") {
                        Text("Waste management also depends on collection infrastructure, businesses, public policies and local conditions. Once mixed with general waste, recovering materials can become more difficult.")
                    }
                }
                .frame(maxWidth: 620, alignment: .leading)
                .padding(VesumSpacing.large)
                .frame(maxWidth: .infinity)
            }
            .vesumScrollBehavior()
            .foregroundStyle(VesumColors.textPrimary)
            .background(VesumColors.background.ignoresSafeArea())
            .navigationTitle("Sources & notes")
            .vesumNavigationBar()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Text("Done").frame(minWidth: 44, minHeight: 44)
                    }
                }
            }
        }
        .tint(VesumColors.textPrimary)
        .presentationSizing(.form)
        .presentationDetents([.large])
    }

    private var divider: some View {
        Rectangle()
            .fill(VesumColors.outline)
            .frame(height: 1)
            .accessibilityHidden(true)
    }

    private func section<Content: View>(
        _ title: LocalizedStringKey, @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: VesumSpacing.small) {
            Text(title)
                .font(VesumTypography.question)
                .accessibilityAddTraits(.isHeader)
            content()
                .foregroundStyle(VesumColors.textSecondary)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}
