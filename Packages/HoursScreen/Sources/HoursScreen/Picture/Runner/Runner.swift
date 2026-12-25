/// The glass over the week that is read, with everything that is seen in it.
///
/// The system gives the glass its light and lets it answer a finger, but on a plain ground it shows
/// neither its edge nor a shadow. The view draws both. The rims and what is seen in the glass are
/// drawn above it, because the glass of the system tears figures and fine lines below its edges.
public struct Runner: Hashable, Sendable {
    /// Where the glass is seen, which is larger while a finger holds the strip.
    public let box: Box
    /// Where the glass of the system lies, which by itself grows from there to the box under a
    /// finger.
    public let rest: Box
    /// How round its corners are.
    public let radius: Double
    /// How wide the rims at its left and at its right edge are, on which a soft shade lies.
    public let rim: Double
    /// How far it has grown under a finger, from 0 to 1, and with it the light around it.
    public let growth: Double
    /// The weeks in the glass in their full tones, what lies behind first.
    ///
    /// They are drawn in a layer of their own, within the box and its round corners.
    public let marks: [Mark]
    /// The dates and hours that the glass meets, in the weeks and below them.
    ///
    /// They lie in front of it and go on beyond its edge, so that it cuts none of them.
    public let labels: [Mark]
    /// The names of the months and the figures above them in a year, all of the strip.
    ///
    /// They lie in front of the glass as well. At rest they are clear of it, but under a finger it
    /// grows over them.
    public let months: [MonthLabel]
    /// The cursor, which lies in front of everything and also reaches above the glass.
    public let cursor: [Mark]
}
