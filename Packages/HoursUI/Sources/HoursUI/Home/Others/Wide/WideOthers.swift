import HoursScreen
import SwiftUI

/// What has the place of the other calendars where the days of the week always stand: these
/// calendars or, while days on site are open, what the signs of the days mean.
///
/// Neither opens anything there, so both only fade.
struct WideOthers: View {
    /// How long one takes to go, and then the other one to come, in seconds.
    private static let goes = 0.12
    private static let comes = 0.24
    static let leaves = Animation.easeOut(duration: goes)
    private static let arrives = Animation.easeOut(duration: comes).delay(goes)

    /// The calendars, or nil when there are none or something else has their place.
    let others: OtherCalendars?
    /// Those of them that have room.
    let lineup: OthersLineup?
    /// What the signs mean, or nil while no days on site are open.
    let key: DayKey?
    /// Where everything stands.
    let measures: HomeMeasures
    /// Does what a tap asks for.
    let take: (Step) -> Void

    private var period: PeriodName? { key?.name ?? others?.name }

    var body: some View {
        Group {
            if let period { head(period.title) }
            content.fades(in: Self.arrives, out: Self.leaves)
        }
        .opacity(measures.strengthOfOthers)
    }

    @ViewBuilder
    private var content: some View {
        if let key {
            DayKeyView(key: key, measures: measures)
        } else if let others, let lineup {
            if measures.places.isEmpty {
                OthersRow(
                    name: others.name.title,
                    lineup: lineup,
                    opened: nil,
                    closing: 0,
                    isSeen: true,
                    take: take,
                )
                .fills(measures.boxOfLine)
            } else {
                CalendarGridView(
                    lineup: lineup,
                    places: measures.places,
                    dots: measures.calendarDots,
                    take: take,
                )
            }
        }
    }

    /// Returns the name of the period, which stands in front of a line or in the first place.
    private func head(_ name: String) -> some View {
        Text(verbatim: name)
            .lettering(HomeDesign.Size.small, .regular, .soft)
            .fixedSize()
            .allowsHitTesting(false)
            .stands(
                TextPlace(
                    foot: measures.heights.calendars,
                    left: measures.others.left,
                    right: measures.others.right,
                    lean: .part(0),
                )
            )
    }
}
