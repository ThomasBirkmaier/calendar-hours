/// One thing that is drawn.
///
/// The marks of a picture serve everything that has to agree with it: the drawing in the app and in
/// the widgets, the touches and the tests.
public struct Mark: Hashable, Sendable {
    /// The forms that things have.
    public enum Form: Hashable, Sendable {
        case block(Block)
        case line(Line)
        case dot(Dot)
        case frame(Frame)
        case fade(Fade)
        /// Any other form.
        case outline(Outline)
        /// A text that moves with the picture.
        case label(Label)

        /// The same form in straight pieces, or nil for one that the glass never bends.
        ///
        /// Those of a block are its edge, also when only a line inside of it is seen.
        var inPieces: Outline? {
            switch self {
            case .block(let block): block.inPieces
            case .line(let line): line.inPieces
            case .dot(let dot): dot.inPieces
            case .frame, .fade, .outline, .label: nil
            }
        }

        /// Returns how far the line that is seen lies inside of a point of these pieces.
        func inset(at edge: Spot) -> (across: Double, down: Double) {
            if case .block(let block) = self { block.inset(at: edge) } else { (0, 0) }
        }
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
    public private(set) var form: Form
    /// What the colour stands for.
    public private(set) var tone: Tone
    /// How much of it is seen, from 0 to 1.
    public private(set) var opacity: Double
    /// The tone that the colour has gone towards, or nil when it is that of the tone alone.
    public private(set) var blend: Blend?

    /// Whether anything of it is seen.
    var isSeen: Bool { opacity > 0 }

    /// Returns the mark with another form.
    func formed(_ form: Form) -> Self {
        var mark = self
        mark.form = form
        return mark
    }

    /// Returns the mark with its straight edges between the pixels of a screen.
    ///
    /// A text stays where it is, and so does a form of many pieces.
    func sharp(on pixels: Pixels) -> Self {
        switch form {
        case .block(let block): formed(.block(block.sharp(on: pixels)))
        case .line(let line): formed(.line(line.sharp(on: pixels)))
        case .dot(let dot): formed(.dot(dot.sharp(on: pixels)))
        case .frame(let frame): formed(.frame(frame.sharp(on: pixels)))
        case .fade(let fade): formed(.fade(fade.sharp(on: pixels)))
        case .outline, .label: self
        }
    }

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
            (mark.tone, mark.blend) = (tone, nil)
        } else if part > 0 {
            mark.blend = Blend(tone: tone, part: part)
        }
        return mark
    }
}
