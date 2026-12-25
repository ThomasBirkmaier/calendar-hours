/// Draws a day in the line of the week or an event in its row: filled on site, outlined at home.
///
/// Nothing else above the strip says how the two differ.
struct BlockPicture {
    /// How a block ends on one side, from 0 where the next one touches it to 1 where it stands
    /// free.
    struct End: Hashable {
        static let free = Self(round: 1, wall: 1)

        /// How round its corners are.
        let round: Double
        /// How much there is of its outline.
        let wall: Double
    }

    /// The space, with its edges between the pixels of the screen.
    let box: Box
    let left: End
    let right: End
    /// The radius of the corners of a side that stands free.
    let radius: Double
    /// The width of the outline.
    let outline: Double
    /// The tone of a full block.
    let tone: Tone

    /// Whether both sides stand free, so that it is a plain block.
    private var isFree: Bool { left == .free && right == .free }

    /// Draws the block.
    ///
    /// - Parameters:
    ///   - filled: How far it is filled, from 0 for work at home to 1 for work on site.
    ///   - seen: How much of it is seen, from 0 to 1.
    /// - Returns: Its marks, what lies behind first.
    func marks(filled: Double, seen: Double) -> [Mark] {
        // Neither a line of the hours nor another day is seen through a block.
        let ground = seen.part(of: Design.WeekChange.covers)
        let fill = Mark(form: area, tone: tone, opacity: filled * seen)
        guard filled < 1 else {
            return (seen < 1 ? [Mark(form: area, tone: .open, opacity: ground)] : []) + [fill]
        }
        let line =
            isFree
            ? [Mark(form: .block(block(outline: outline)), tone: .home, opacity: seen)]
            : [Mark(form: area, tone: .home, opacity: seen)]
        let hollow = isFree ? nil : inside.map { Mark(form: $0, tone: .open, opacity: ground) }
        return [Mark(form: area, tone: .open, opacity: ground)]
            + line.map { $0.turned(to: tone, filled) } + [hollow].compactMap(\.self) + [fill]
    }
}

extension BlockPicture {
    /// The whole space with its corners.
    private var area: Mark.Form {
        isFree ? .block(block(outline: nil)) : form(box, less: 0)
    }

    /// What the outline leaves free, or nil when the block is too small for that.
    private var inside: Mark.Form? {
        let walls = (left: outline * left.wall, right: outline * right.wall)
        let box = Box(
            left: box.left + walls.left,
            top: box.top + outline,
            width: box.width - walls.left - walls.right,
            height: box.height - outline - outline,
        )
        return box.width > 0 && box.height > 0 ? form(box, less: outline) : nil
    }

    private func block(outline: Double?) -> Mark.Block {
        Mark.Block(
            box: box,
            corners: Corners(upper: radius, lower: radius),
            outline: outline,
        )
    }

    /// Returns a form with round corners, each with the same middle as that of the whole space.
    ///
    /// Where both sides together have too little room, they share it by their size. So a side that
    /// stands free takes all that the other one leaves.
    private func form(_ box: Box, less line: Double) -> Mark.Form {
        let radii = [left, right]
            .map { (radius * $0.round - line).clamped(to: 0...box.height.half) }
        let part = box.width / max(radii[0] + radii[1], box.width)
        return .outline(Mark.Outline(filling: box, left: radii[0] * part, right: radii[1] * part))
    }
}
