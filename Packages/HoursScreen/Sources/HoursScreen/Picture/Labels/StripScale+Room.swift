extension StripScale {
    /// Returns the room of a text whose foot stands so far below the line of the columns.
    func room(on foot: Double, from left: Double, width: Double) -> Box {
        Box(
            left: left,
            top: base + foot - Design.Label.foot - Design.Label.height.half,
            width: width,
            height: Design.Label.height,
        )
    }
}
