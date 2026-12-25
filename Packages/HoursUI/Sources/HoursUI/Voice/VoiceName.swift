import HoursScreen

/// What tells an element of VoiceOver from all others, whatever opens or closes before it.
///
/// By its place alone, VoiceOver would stay where it is and find another figure there.
struct VoiceName: Hashable {
    /// What a tap on it does, or on the last one before it that can be tapped.
    let tap: Tap?
    /// Its number among those that have the same tap.
    let number: Int
}
