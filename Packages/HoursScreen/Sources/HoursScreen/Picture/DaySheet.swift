/// Where all events of a day of the opened week stand, on a sheet around the row of this day.
public struct DaySheet: Hashable, Sendable {
    /// The sheet, with the row of the day at its upper or its lower end.
    public let frame: Box
    /// Where the events are seen and scroll, from the left edge of their titles to the end of
    /// their times.
    ///
    /// When not all of them have room, the box ends with the foot of a line, which fades out there.
    public let events: Box
    /// The height of an event with a title of one line.
    public let event: Double
    /// From one line of a title to the next one, by which each of them makes the event higher.
    public let line: Double
}
