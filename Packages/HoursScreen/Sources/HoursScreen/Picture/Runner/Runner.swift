/// The glass over the week that is read, with everything that is seen in it.
///
/// The system gives the glass its body: its edge, its light and its shadow. What is seen in it is
/// drawn above it, because the glass of the system tears figures and fine lines.
public struct Runner: Hashable, Sendable {
    /// Where the glass is seen, which is larger while a finger holds the strip.
    public let box: Box
    /// Where the glass of the system lies, which by itself grows from there to the box under a
    /// finger.
    public let rest: Box
    /// How round its corners are.
    public let radius: Double
    /// The weeks in the glass in their full tones, what lies behind first.
    ///
    /// They are drawn in a layer of their own, within the box and its round corners.
    public let marks: [Mark]
    /// What is written in these weeks and below them: dates or hours.
    public let labels: [Mark]
    /// The part of the glass in which these texts are seen.
    public let labelBox: Box
    /// The names of the months, which lie in front of the glass.
    ///
    /// At rest they are clear of it, but under a finger it grows over them.
    public let months: [MonthLabel]
    /// The cursor, which lies in front of everything and also reaches above the glass.
    public let cursor: [Mark]
}
