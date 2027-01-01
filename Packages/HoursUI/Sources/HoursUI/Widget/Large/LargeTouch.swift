import AppIntents
import HoursScreen
import SwiftUI

/// What a finger touches in the large widget and what VoiceOver finds there.
///
/// It lies over the drawing and is not seen.
struct LargeTouch: View {
    /// The figures and the words.
    let page: WidgetPage
    /// Where things stand.
    let measures: WidgetMeasures

    private var list: [WidgetPage.Week] { page.weeks.filter { $0.place != .glass } }

    var body: some View {
        Board {
            OnlyHeard(words: page.spoken).fills(LargeDesign.glass(in: measures.size))
            ForEach(list) { week in
                Button(intent: ReadWeek(week.id, in: .list)) { Color.clear.contentShape(.rect) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(week.spoken)
                    .fills(row(LargeDesign.middle(of: week.place), LargeDesign.List.pitch))
            }
            ForEach(Array(zip(page.rows, LargeDesign.Foot.rows)), id: \.0.id) { row, place in
                OnlyHeard(words: row.spoken)
                    .fills(self.row(place.foot, LargeDesign.Foot.pitch))
            }
        }
    }

    /// Returns a box over the whole width.
    private func row(_ middle: Double, _ height: Double) -> CGRect {
        CGRect(x: 0, y: middle - height.half, width: measures.size.width, height: height)
    }
}
