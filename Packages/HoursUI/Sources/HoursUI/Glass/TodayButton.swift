import HoursScreen
import SwiftUI

/// The button that leads back to today, with a chevron on the side on which today lies.
struct TodayButton: View {
    private typealias Design = GlassDesign.Today

    /// The words and where today lies.
    let way: WayToToday
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(\.palette)
    private var palette

    var body: some View {
        GlassButton(text: way.button, width: Design.width, take: take) {
            HStack(spacing: Design.chevron - Design.chevronWidth.half) {
                if !way.isAhead { chevron }
                Text(verbatim: way.button.text)
                    .font(.system(size: HomeDesign.Size.name, weight: .semibold))
                    .foregroundStyle(palette.color(of: .ink))
                if way.isAhead { chevron }
            }
        }
    }

    private var chevron: some View {
        SideChevron(isForward: way.isAhead, height: Design.chevronHeight)
    }
}
