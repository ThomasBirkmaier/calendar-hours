import HoursScreen
import SwiftUI

/// A box that is filled and ticked when something is chosen, and otherwise only an outline.
struct TickBox: View {
    private typealias Design = ChoiceDesign.Box

    /// Whether something is chosen.
    let isChosen: Bool
    @Environment(\.palette)
    private var palette
    @Environment(\.signScale)
    private var scale

    var body: some View {
        let box = RoundedRectangle(cornerRadius: Design.corner * scale, style: .circular)
        ZStack {
            box.strokeBorder(palette.color(of: .home), lineWidth: LineWidth.plain)
                .opacity(isChosen ? 0 : 1)
            box.fill(palette.color(of: .site)).opacity(isChosen ? 1 : 0)
            Tick(isChosen: isChosen, size: Design.tick * scale, line: Design.line * scale)
                .foregroundStyle(palette.color(of: .siteText))
        }
        .animation(.easeInOut(duration: SettingsDesign.Sentence.fill), value: isChosen)
        .frame(width: Design.size * scale, height: Design.size * scale)
    }
}
