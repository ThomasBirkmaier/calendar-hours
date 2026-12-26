extension NotePlace.Word {
    /// Creates the place of a word whose frame ends at a spot, which lies on the foot of the word.
    init(
        _ text: String,
        endingAt end: Spot,
        _ opacity: Double,
        _ space: WeekSpace,
        _ ruler: Ruler,
    ) {
        typealias Word = Design.Word
        let style = Design.Text.word.grown(by: space.text)
        let width = ruler.measured(text, Design.Text.word).width
        let line = style.size * Design.Text.line
        let top = end.top - style.foot - line.half - Word.head
        frame = Box(
            left: end.left - width - Word.side - Word.side,
            top: top,
            width: width + Word.side + Word.side,
            height: line + Word.head + Word.foot,
        )
        box = frame.grown(by: Design.Note.wider, atEnds: Design.Note.higher)
        place = TextAnchor(
            spot: Spot(left: end.left - Word.side, top: end.top),
            side: .trailing,
            style: style,
            tone: .ink,
            opacity: opacity,
        )
    }
}
