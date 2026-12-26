import HoursScreen
import SwiftUI

/// A month or a year in the list: its hours, its days on site and what is open of both.
struct PeriodGroup: View {
    /// What the month or the year says.
    let row: PeriodRow
    /// The words “On site”, or nil when nothing can be said about it.
    let rateTitle: String?
    /// The weeks of the open month or the months of the open year, or none.
    let parts: [PeriodPart]
    /// The days behind the rate that is open.
    let attendance: [AttendanceDay]
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(\.displayScale)
    private var density

    var body: some View {
        ListButton(
            spoken: row.hours.spoken,
            state: .of(isOpen: row.hours.isOpen),
            step: row.hours.step,
            take: take,
        ) {
            VStack(alignment: .leading, spacing: ListDesign.gap) {
                Text(verbatim: row.name.title).listText(.title3, .semibold, .ink)
                HoursLines(hours: row.hours, style: .title3, weight: .semibold)
                if let line = row.line {
                    HoursBar(
                        line: line,
                        today: row.upToToday?.place,
                        grid: PixelGrid(density: density),
                    )
                    .frame(height: ListDesign.bar)
                }
                if let today = row.upToToday?.text {
                    Text(verbatim: today).listText(.footnote, .semibold, .soft)
                }
                if let commute = row.hours.withCommute {
                    Text(verbatim: commute).listText(.footnote, .regular, .soft)
                }
            }
        }
        if !parts.isEmpty { PartRows(parts: parts, take: take) }
        RateLines(
            title: rateTitle,
            onSite: row.onSite,
            style: .title3,
            weight: .semibold,
            take: take,
        )
        if row.onSite?.rate.isOpen == true || row.onSite?.remaining?.isOpen == true {
            AttendanceRows(days: attendance, take: take)
        }
    }
}
