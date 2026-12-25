/// Where the text of the settings scrolls, and the room that it needs once it is there.
struct ScrollGoal: Equatable {
    /// How far the text scrolls, in points.
    let offset: Double
    /// The least height of the text from then on.
    let room: Double
}
