extension StripScale {
    /// Returns the room of a text in a style whose foot stands so far below the line of the
    /// columns.
    func room(on foot: Double, _ style: TextStyle, from left: Double, width: Double) -> Box {
        room(at: base + foot - style.foot, from: left, width: width)
    }

    /// Returns the room of a text with its middle at a height.
    func room(at level: Double, from left: Double, width: Double) -> Box {
        let height = Design.Label.height
        return Box(left: left, top: level - height.half, width: width, height: height)
    }
}
