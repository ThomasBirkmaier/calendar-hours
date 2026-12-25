/// Where the time with the commute stands below opened hours at one moment.
///
/// It begins at `Columns.left` below its hours in a week, a month and a year alike, so it is always
/// found in the same place.
public struct CommutePlace: Hashable, Sendable {
    /// The foot of its text.
    public let foot: Double
    /// How much of it is seen, from 0 to 1.
    public let opacity: Double
}
