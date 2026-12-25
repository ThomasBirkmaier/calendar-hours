extension Room {
    /// Where the cause of missing figures stands at rest, below the line of the week.
    public var note: Box {
        across(from: rest.line + Design.Note.head * text, height: Design.Note.height * text)
    }

    /// Where the sentences of the settings scroll, above the three lines with the figures.
    public var sentences: Box {
        let top = Design.Settings.textHead
        let foot = settings.month - settings.row - Design.Settings.rowsHead
        return across(from: top, height: foot - top)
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

    private func across(from top: Double, height: Double) -> Box {
        let columns = columns(Pose())
        return Box(
            left: columns.left,
            top: top,
            width: columns.right - columns.left,
            height: height,
        )
    }
}
