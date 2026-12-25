import HoursScreen

/// What tells an element of VoiceOver from all others, whatever opens or closes before it.
///
/// By its place alone, VoiceOver would stay where it is and find another figure there.
struct VoiceName: Hashable {
    /// What a tap on it does, or on the last one before it that can be tapped.
    let tap: Tap?
    /// Its number among those that have the same tap.
    let number: Int

    /// Returns where VoiceOver goes on when nothing has this name any more.
    ///
    /// From days on site that are gone, it goes to the hours of the same period.
    ///
    /// - Parameter names: All names that there are now.
    /// - Returns: One of them, or nil as long as this one is there and when VoiceOver itself
    ///   finds the next place.
    func next(in names: [Self]) -> Self? {
        guard !names.contains(self), let hours = tap?.onHours else { return nil }
        return names.first { $0.tap == hours }
    }
}
