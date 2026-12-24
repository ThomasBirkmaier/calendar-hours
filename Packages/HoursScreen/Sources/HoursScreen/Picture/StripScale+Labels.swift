import Foundation
import HoursCore

extension StripScale {
    /// Returns the dates of the Mondays below the columns and the names of the months below them.
    ///
    /// The room of a date is its column and the room of a month its columns, as far as they are
    /// seen. So no two labels can meet, whatever the font.
    func labels(_ dates: DateFormat, today: Day) -> [Mark] {
        let months =
            Weeks.thursday(of: visible.lowerBound)
            .month...Weeks.thursday(of: visible.upperBound)
            .month
        return visible.map { date(of: $0, dates, today: today) }
            + months.compactMap(name)
    }

    /// Returns the label of a week.
    ///
    /// A Monday that lies in the month before that of its week says so, if there is room.
    private func date(of number: Int, _ dates: DateFormat, today: Day) -> Mark {
        let week = Weeks.week(number).days
        let monday = week.lowerBound
        let day = dates.number(monday.numberInMonth)
        let isInMonth = monday.month == Weeks.thursday(of: number).month
        let room = CGRect(
            x: middle(of: number) - width.half + Design.Label.side,
            y: base,
            width: width - Design.Label.side - Design.Label.side,
            height: Design.Label.height,
        )
        return Mark(
            form: .label(
                Label(texts: isInMonth ? [day] : [dates.date(monday), day], room: room, .center)
            ),
            tone: week.contains(today) ? .today : .soft,
            opacity: 1 - year,
        )
    }

    /// Returns the label of a month, or nil when nothing of it can be seen beside its edge.
    private func name(of month: Month) -> Mark? {
        let first = Weeks.first(of: month)
        let next = Weeks.first(of: month.advanced(by: 1))
        let start = max(
            middle(of: first) - width.half + Design.Label.side,
            frame.minX + Design.Label.edge,
        )
        let end = min(
            middle(of: next) - width.half - Design.Label.side,
            frame.maxX - Design.Label.edge,
        )
        guard end > start else { return nil }
        let room = CGRect(
            x: start,
            y: base + Design.Label.height,
            width: end - start,
            height: Design.Label.height,
        )
        return Mark(
            form: .label(Label(texts: [month.name, month.shortName], room: room, .leading)),
            tone: .ink,
            opacity: 1,
        )
    }
}
