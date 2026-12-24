/// A number on its way: where it is and how fast it goes.
struct Moving: Hashable {
    var value: Double
    /// How much the number changes in a second.
    var speed = 0.0
}
