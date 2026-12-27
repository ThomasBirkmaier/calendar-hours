import HoursScreen
import SwiftUI

/// The text of the settings above their three plain lines, uncovered by the figures as they sink.
///
/// While the settings close, the text stays where it was and fades.
struct SettingsLayer: View {
    private typealias Design = SettingsDesign.Curtain

    /// What the settings say, or nil while they are closed.
    let page: SettingsPage?
    /// Where everything stands now.
    let measures: HomeMeasures
    /// The room that the text shares with the figures.
    let room: Room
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
                let box = room.sentences
                let area = max(box.height, 0)
                SettingsText(
                    page: page,
                    geometry: SettingsGeometry(
                        area: area,
                        fitsText: false,
                        text: room.text,
                        line: room.sentenceLine,
                        sizes: .touch,
                    ),
                    sides: box.left...max(box.left, box.right),
                    formats: formats,
                    take: take,
                )
                .frame(width: measures.width, height: area)
                .padding(.top, box.top)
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
