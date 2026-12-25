extension Room {
    /// Where the cause of missing figures stands at rest, below the line of the week.
    public var note: Box {
        across(from: rest.line + Design.Note.head * text, height: Design.Note.height * text)
    }

    /// Returns where the notices stand at one moment: between the buttons at the foot of the
    /// screen, as high as these are and in the place of the way back to today.
    public func notices(_ pose: Pose) -> Box {
        typealias Bar = Design.Bar
        let side = Bar.side + Bar.button + Bar.gap
        let done = (Bar.done - Bar.button) * pose.settings.clamped(to: 0...1)
        return Box(
            left: side,
            top: size.height - Bar.foot - Bar.button,
            width: size.width - side - side - done,
            height: Bar.button,
        )
    }

    /// Returns a box from the left to the right edge of the columns.
    func across(from top: Double, height: Double) -> Box {
        let columns = columns(Pose())
        return Box(
            left: columns.left,
            top: top,
            width: columns.right - columns.left,
            height: height,
        )
    }
}
