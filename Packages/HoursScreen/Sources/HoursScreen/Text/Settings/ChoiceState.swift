/// How a calendar or a title stands to the question that it can answer.
public enum ChoiceState: Hashable, Sendable {
    /// It is chosen.
    case chosen
    /// The app suggests it, but nobody has confirmed it, so it has no effect.
    case suggested
    /// It can be chosen.
    case open
}
