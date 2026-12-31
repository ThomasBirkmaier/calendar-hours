import AppIntents
import HoursScreen
import SwiftUI

/// What a finger touches in the widget of seven weeks and what VoiceOver finds there.
///
/// It lies over the drawing and is not seen.
struct WeeksTouch: View {
    private typealias Design = WeeksDesign

    /// The figures and the words.
    let page: WidgetPage
    /// Where things stand.
    let measures: WidgetMeasures

    private var width: Double { measures.size.width }

    var body: some View {
        Board {
            OnlyHeard(words: page.spoken)
                .fills(CGRect(x: 0, y: 0, width: width, height: Design.Glass.top))
            ForEach(Array(page.weeks.enumerated()), id: \.element.id) { index, week in
                // The one that is read has nothing to change, so a tap there opens the app.
                if !week.isRead {
                    Button(intent: ReadWeek(week.id, in: .columns)) {
                        Color.clear.contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(week.spoken)
                    .fills(Self.box(of: index, in: measures))
                }
            }
            ForEach(Array(page.rows.enumerated()), id: \.element.id) { index, row in
                OnlyHeard(words: row.spoken)
                    .fills(
                        CGRect(
                            x: Double(index) * width.half,
                            y: Design.Foot.top,
                            width: width.half,
                            height: measures.size.height - Design.Foot.top,
                        )
                    )
            }
        }
    }

    /// Returns what a finger touches for a column: all between the middles of the gaps beside it.
    static func box(of index: Int, in measures: WidgetMeasures) -> CGRect {
        let pitch = Design.pitch(in: measures)
        return CGRect(
            x: Design.middle(of: index, in: measures) - pitch.half,
            y: Design.Glass.top,
            width: pitch,
            height: Design.Glass.height,
        )
    }
}
