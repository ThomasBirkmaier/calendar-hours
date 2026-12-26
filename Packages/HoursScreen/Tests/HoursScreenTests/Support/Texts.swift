@testable import HoursScreen

/// Returns all texts in a value, such as a page.
func texts(in value: Any) -> [String] {
    if let text = value as? String { return [text] }
    // How the device writes numbers is no text of the page.
    if value is Formats { return [] }
    // These make their texts only when somebody asks for them.
    if let line = value as? OtherCalendars.Line {
        return line.figures.flatMap(texts) + texts(in: line.rest as Any)
    }
    if let row = value as? TitleRow {
        return [row.name, row.hours, row.spoken] + texts(in: row.day as Any)
            + row.days.flatMap(texts)
    }
    if let day = value as? CalendarDay {
        return [day.name, day.weekday, day.date, day.spoken] + day.events.flatMap(texts)
    }
    return Mirror(reflecting: value).children.flatMap { texts(in: $0.value) }
}
