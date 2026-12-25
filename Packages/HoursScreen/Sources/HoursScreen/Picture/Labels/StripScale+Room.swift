extension StripScale {
    /// Returns the room of a text whose foot stands so far below the line of the columns.
    func room(on foot: Double, from left: Double, width: Double) -> Box {
        room(at: base + foot - Design.Label.foot, from: left, width: width)
    }

    /// Returns the room of a text with its middle at a height.
    func room(at level: Double, from left: Double, width: Double) -> Box {
        let height = Design.Label.height
        return Box(left: left, top: level - height.half, width: width, height: height)
    }
}
