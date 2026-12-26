/// Where the time with the commute stands below opened hours at one moment.
///
/// It begins at `Columns.left` below its hours in a week, a month and a year alike, so it is always
/// found in the same place. Only the year of a low sheet has no room for one more line. There it
/// ends at `Columns.hours` on the foot of the name, where else the target up to today stands.
public struct CommutePlace: Hashable, Sendable {
    /// The foot of its text below the hours.
    public let foot: Double
    /// How much of it is seen there, from 0 to 1.
    public let opacity: Double
    /// How much of it is seen on the line of the name, from 0 to 1.
    public let besideName: Double
    /// How much is left for the target up to today beside this text, from 0 to 1.
    ///
    /// A period without a commute has no such text, and then the target always stands there.
    public let note: Double
}

extension CommutePlace {
    /// Creates the place of a text of which some is seen.
    ///
    /// - Parameters:
    ///   - foot: The foot of the text below the hours.
    ///   - seen: How much of it is seen, from 0 to 1.
    ///   - air: How much of the space that it needs below itself it has there, from 0 to 1.
    ///   - lack: How much of the height of its line is missing there, from 0 to 1. In the middle
    ///     between room and none the text is below the hours and the target has gone, so these two
    ///     never share a place.
    init(foot: Double, seen: Double, above air: Double, lacking lack: Double) {
        let away = lack.part(of: 1.0.half...1)
        self.init(
            foot: foot,
            opacity: seen * air * (1 - away),
            besideName: seen * away,
            note: 1 - lack.part(of: 0...1.0.half),
        )
    }
}
