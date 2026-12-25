/// What stands below a month on the strip.
///
/// While the strip runs, the name gets shorter and at last goes. A view finds it again by its
/// number and can let one form fade into the other.
public struct MonthLabel: Hashable, Sendable, Identifiable {
    /// The number of the month.
    public let id: Int
    /// The name.
    public let name: Mark
    /// The hours or the attendance rate above the name in a year, or nil in every other case.
    public let figure: Mark?
}
