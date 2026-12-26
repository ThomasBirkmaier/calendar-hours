/// How a calendar stands to the question that it can answer.
public enum ChoiceState: Hashable, Sendable {
    /// It is chosen.
    case chosen
    /// It can be chosen.
    case open
    /// The person has left it out, so it stands back behind those that are chosen.
    case leftOut
}
