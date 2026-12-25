import HoursCore

extension StripScale {
    /// Returns where the line of a month stands.
    func line(of month: Period) -> Double {
        middle(of: Weeks.first(in: month)) - width.half
    }

    /// Returns a text of a month, which stands out when the person reads this month.
    func mark(
        of month: Month,
        _ texts: [String],
        _ room: Box,
        _ side: Label.Side,
        isSmall: Bool,
    ) -> Mark {
        typealias Styles = Design.Label
        let isRead = month == day.month
        let (plain, read) =
            isSmall ? (Styles.small, Styles.smallRead) : (Styles.plain, Styles.read)
        let label = Label(texts: texts, isRead ? read : plain, room: room, side)
        return Mark(form: .label(label), tone: isRead ? .ink : .soft, opacity: 1)
    }
}
