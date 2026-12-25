/// Something that goes evenly to what is known of it now, because another reading can change it.
protocol Changing: Hashable, Sendable {
    /// The same before anything has grown in it.
    var ungrown: Self { get }

    /// Returns the same a part of the way to what is known of it now.
    func mixed(with now: Self, _ part: Double) -> Self
}
