/// One thing that is drawn.
///
/// The marks of a picture serve everything that has to agree with it: the drawing in the app and in
/// the widgets, the touches and the tests.
public struct Mark: Hashable, Sendable {
    /// The forms that things have.
    public enum Form: Hashable, Sendable {
        /// A day or an event: filled, or with an outline of this width that lies inside of the box.
        case block(Box, Corners, outline: Double?)
        /// A line between two points.
        case line(Spot, Spot, width: Double)
        /// A dot such as a day off, or a ring with an outline of this width, whose middle has the
        /// radius.
        case dot(Spot, radius: Double, outline: Double?)
        /// A line of this width around the box, with round corners at its foot and open at its top.
        case frame(Box, radius: Double, width: Double)
        /// A line of this width around a box, open at its top and round at its lower corners.
        /// there to another place, where it is empty.
        case fade(Box, full: Double, empty: Double)
        /// Any other form.
        case outline(Outline)
        /// A text that moves with the picture.
        case label(Label)
    }

    /// The tone that a colour has gone towards.
    public struct Blend: Hashable, Sendable {
        /// The other tone.
        public let tone: Tone
        /// The part of the way there, more than 0 and less than 1, evenly in each of the colours
        /// red, green and blue.
        public let part: Double
    }

    /// The form.
    public let form: Form
    /// What the colour stands for.
    public private(set) var tone: Tone
    /// How much of it is seen, from 0 to 1.
    public private(set) var opacity: Double
    /// The tone that the colour has gone towards, or nil when it is that of the tone alone.
    public private(set) var blend: Blend?

    /// Whether anything of it is seen.
    var isSeen: Bool { opacity > 0 }

    /// Returns the mark with only a part of it seen.
    func faded(to part: Double) -> Self {
        var mark = self
        mark.opacity *= part
        return mark
    }

    /// Returns the mark with its colour on the way to another tone, from 0 to 1.
    func turned(to tone: Tone, _ part: Double) -> Self {
        var mark = self
        if part >= 1 {
            mark.tone = tone
        } else if part > 0 {
            mark.blend = Blend(tone: tone, part: part)
        }
        return mark
    }
}
