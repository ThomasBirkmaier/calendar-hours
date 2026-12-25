/// How long the springs take that only the views know, in seconds.
///
/// None of them swings.
enum Springs {
    /// Bars, rails, notches and marks of now go to a new value.
    static let bar = 0.41
    /// Chevrons and what belongs to an open figure come and go.
    static let sign = 0.42
    /// The title of the days on site makes room for its chevron.
    static let frame = 0.39
    /// The target comes back when the hours of the week get shorter.
    static let target = 0.31
    /// The old picture gives way to the new one evenly for who wants less motion.
    static let crossing = 0.22
    /// The other calendars close up when their figures get shorter.
    static let others = 0.36
}
