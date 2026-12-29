import HoursScreen
import SwiftUI

/// The text of the settings, uncovered by the figures as they sink.
///
/// While the settings close, the text stays where it was. In a wide window the figures cover it as
/// they come back, and elsewhere it fades at once.
struct SettingsLayer: View {
    private typealias Design = SettingsDesign.Curtain

    /// What the settings say, or nil while they are closed.
    let page: SettingsPage?
    /// Where the text stands now, and how far down it is uncovered.
    let space: SettingsSpace
    /// The room that the text shares with the figures.
    let room: Room
    /// How the device writes numbers.
    let formats: Formats
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    /// Reads the sentence on which the pointer rests by its question, or nil when there is none.
    let read: (Place.Question?) -> Void
    /// The question of the sentence below the pointer, or nil beside all of them.
    @State
    private var pointed: Place.Question?
    @Environment(\.isInFront)
    private var isInFront
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    private var sizes: SettingsSizes { .sizes(in: room) }

    private var goes: Animation {
        if reducesMotion { return .crossing }
        let fades = Animation.easeOut(duration: Design.goes)
        return room.arrangement.isWide ? fades.delay(Design.stays) : fades
    }

    var body: some View {
        Board {
            if let page {
                let pages = page.columns(space.columns.count)
                ForEach(pages.indices, id: \.self) { index in
                    text(of: pages[index], in: space.columns[index])
                }
                .transition(CurtainTransition(fadesIn: reducesMotion).animation(goes))
            }
        }
        .opacity(space.seen)
        .frame(maxWidth: .infinity)
        .frame(height: max(space.edge, 0))
        .clipped()
        .frame(maxHeight: .infinity, alignment: .top)
        .environment(\.sentenceBelowPointer, room.hasTitleBar ? $pointed : nil)
        .modifier(RestingOn(question: isInFront && page != nil ? pointed : nil, tell: read))
        .environment(\.settingsSizes, sizes)
        .environment(\.signScale, sizes.signs)
        .accessibilityElement(children: .contain)
        .accessibilitySortPriority(VoiceOrder.sentences)
    }

    /// Returns the text of a column with what stands over its sides.
    private func text(of page: SettingsPage, in box: Box) -> some View {
        let side = min(box.left, SettingsDesign.Text.side)
        let (width, height) = (max(box.width, 0), max(box.height, 0))
        return SettingsText(
            page: page,
            geometry: SettingsGeometry(
                area: height,
                text: room.text,
                line: space.line,
                sizes: sizes,
            ),
            sides: side...(side + width),
            formats: formats,
            take: take,
        )
        .fills(CGRect(x: box.left - side, y: box.top, width: width + side + side, height: height))
    }
}
