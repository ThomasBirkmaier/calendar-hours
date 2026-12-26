/// The numbers of the titles of a calendar and of their events that only their view needs.
///
/// The space for them, the columns and the height of the rows come from the room.
enum EventDesign {
    /// Between the name of a title, its day and its hours, in points.
    static let gap = 14.0
    /// What a name without a day keeps free before the hours, for the sign that closes the title.
    static let sign = 40.0
    /// How much of the list dissolves at its foot where it goes on.
    static let fade = 14.0
    /// How many rows the list has ready above and below what is seen.
    static let ready = 4
    /// The part of the way on which the first row comes, how much later each other one does, and
    /// the last row that waits for the one before it, counted from 0.
    static let comes = 0.3...0.62
    static let apart = 0.05
    static let lastApart = 6
    /// How long an event takes to come once its title opens, how much later each other one does,
    /// and how long the events and the day of a title take to go, in seconds.
    static let eventComes = 0.14
    static let eventsApart = 0.03
    static let goes = 0.08
}
