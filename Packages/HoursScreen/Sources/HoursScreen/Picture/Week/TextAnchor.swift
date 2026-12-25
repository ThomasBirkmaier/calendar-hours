/// Where a text stands that is a view of its own, because a person can tap it or have it read.
public struct TextAnchor: Hashable, Sendable {
    /// The place of its first or its last letter, or of its middle, on the line that it stands on.
    public let spot: Spot
    /// Which of these stands there.
    public let side: Label.Side
    /// How the text is written.
    public let style: TextStyle
    /// What its colour stands for.
    public let tone: Tone
    /// How much of it is seen, from 0 to 1.
    public let opacity: Double
}
