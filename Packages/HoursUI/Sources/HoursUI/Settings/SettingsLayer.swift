import HoursScreen
import SwiftUI

/// The text of the settings above their three plain lines, uncovered by the figures as they sink.
///
/// While the settings close, the text stays where it was and fades.
struct SettingsLayer: View {
    private typealias Design = SettingsDesign.Curtain

    /// What the settings say, or nil while they are closed.
    let page: SettingsPage?
    /// Where everything stands now, and where it will rest.
    let measures: HomeMeasures
    let rest: HomeMeasures
    /// How the device writes numbers.
    let formats: Formats
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    /// How far down the text is uncovered.
    private var edge: Double {
        max(measures.heights.headline - Design.edge * measures.text, 0)
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            if let page {
                let taken = SettingsDesign.Text.head + SettingsDesign.Text.foot
                let area = max(rest.headOfLines - taken, 0)
                SettingsText(
                    page: page,
                    geometry: SettingsGeometry(area: area, text: rest.text),
                    sides: rest.columns.left...max(rest.columns.left, rest.columns.right),
                    formats: formats,
                    take: take,
                )
                .frame(width: rest.width, height: area)
                .padding(.top, SettingsDesign.Text.head)
                .opacity(measures.settings.part(of: Design.comes))
                .transition(
                    CurtainTransition(fadesIn: reducesMotion)
                        .animation(reducesMotion ? .crossing : .easeOut(duration: Design.goes))
                )
            }
        }
        .frame(width: measures.width, height: edge, alignment: .topLeading)
        .clipped()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .accessibilityElement(children: .contain)
        .accessibilitySortPriority(VoiceOrder.sentences)
    }
}
