/// How long the springs take that only the views know, in seconds.
///
/// None of them swings.
enum Springs {
    /// Bars, rails, notches and marks of now go to a new value.
    static let bar = 0.41
    /// Chevrons and what belongs to an open figure come and go.
    static let sign = 0.42
    /// The gear turns with the figures that uncover the settings.
    static let gear = 0.51
    /// The sheet with the events of a day comes, goes over to another day, and goes.
    static let sheet = 0.28
    /// The target comes back when the hours of the week get shorter.
    static let target = 0.31
    /// The old picture gives way to the new one evenly for who wants less motion.
    static let crossing = 0.22
    /// The other calendars close up when their figures get shorter.
    static let others = 0.36
}
