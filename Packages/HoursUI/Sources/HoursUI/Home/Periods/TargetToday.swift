import HoursScreen
import SwiftUI

/// The words that tell the target up to today, as long as the hours are open: below its mark, or
/// beside a name that stands above the hours.
struct TargetToday: View {
    /// The mark with its words.
    let today: UpToToday
    /// Whether the time with the commute is told as well, which takes this place where only one of
    /// them has room.
    let hasCommute: Bool
    /// Where it stands.
    let place: PeriodPlace
    /// Where everything stands.
    let measures: HomeMeasures
    @Environment(\.light)
    private var light

    private var columns: Columns { place.columns }
    /// They stand around the mark, or above the hours at the end of the line of the name.
    private var lean: TextPlace.Lean {
        guard place.heights.stacked < 1.0.half else { return .part(1) }
        return .around(columns.left + (columns.hours - columns.left) * today.place)
    }

    /// How much of them is seen while nothing else takes their place.
    private var strength: Double {
        guard today.isTold else { return 0 }
        return hasCommute ? place.commute.note : 1
    }

    var body: some View {
        // They are always there, because words that leave the picture stay behind when their row
        // moves on.
        Text(verbatim: today.words)
            .lettering(HomeDesign.Size.note, .semibold, .soft)
            .opacity(strength)
            .animation(.calm(Springs.sign), value: today.isTold)
            .animation(.calm(Springs.sign), value: hasCommute)
            // Only what is seen of them takes its time, and their place is that of the row.
            .geometryGroup()
            .opacity(
                measures.narrowing.rest(of: HomeDesign.Row.todayGoes)
                    * measures.strengthOfPeriodNotes * measures.heights.notes * light[.target]
            )
            .stands(
                TextPlace(
                    foot: place.height(of: \.note),
                    left: columns.left,
                    right: columns.hours,
                    lean: lean,
                )
            )
    }
}
