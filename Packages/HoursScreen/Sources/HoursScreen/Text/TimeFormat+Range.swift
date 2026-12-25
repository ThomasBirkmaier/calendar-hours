import HoursCore

extension TimeFormat {
    /// Returns two times in the same half of a day, such as “08:00 – 12:00” or “6:00 – 8:15 PM”.
    ///
    /// With twice twelve hours, a device names the half with each time, before or behind it. The
    /// title of an event needs the room, so the half is named only once here.
    ///
    /// - Parameters:
    ///   - start: The first time as the format writes it.
    ///   - end: The second one.
    /// - Returns: Both times, with the half of the day once.
    static func range(_ start: String, _ end: String) -> String {
        let before = start.prefix { !$0.isNumber }
        let behind = start.suffix(start.reversed().prefix { !$0.isNumber }.count)
        return Wording.Dates.range(
            String(end.hasSuffix(behind) ? start.dropLast(behind.count) : start[...]),
            String(end.hasPrefix(before) ? end.dropFirst(before.count) : end[...]),
        )
    }
}
