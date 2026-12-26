/// How a calendar or a title stands to the question that it can answer.
public enum ChoiceState: Hashable, Sendable {
    /// It is chosen.
    case chosen
    /// The app suggests it, but nobody has confirmed it, so it has no effect.
    case suggested
    /// It can be chosen.
    case open
    /// The person has left it out, so it stands back behind those that are chosen.
    case leftOut

    /// The word that stands beside a suggestion, or nil for the others.
    ///
    /// A tick shows what is chosen, and VoiceOver speaks it as such.
    public var mark: String? { self == .suggested ? Wording.Settings.suggested : nil }
}
