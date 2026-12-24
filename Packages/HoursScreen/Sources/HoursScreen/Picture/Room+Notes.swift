extension Room {
    /// Where a cause or a notice stands at rest, below the line of the week.
    public var note: Box { note(from: rest.line + Design.Note.head * text) }

    /// Where a notice stands while the settings are open: fixed above the three lines, so that it
    /// is in sight wherever the sentences have scrolled to.
    public var settingsNotice: Box { note(from: settingsFoot - Design.Note.height * text) }

    /// The foot of the text of the settings.
    private var settingsFoot: Double {
        settings.month - settings.row - Design.Settings.rowsHead
    }

    /// Returns where the sentences of the settings scroll, with a notice below them or without one.
    ///
    /// At rest the notice takes nothing but the space that stays free below the last sentence.
    public func sentences(aboveNotice isNoticed: Bool) -> Box {
        let top = Design.Settings.textHead
        let foot = isNoticed ? settingsNotice.top : settingsFoot
        return Box(left: note.left, top: top, width: note.width, height: foot - top)
    }

    private func note(from top: Double) -> Box {
        let columns = columns(Pose())
        return Box(
            left: columns.left,
            top: top,
            width: columns.right - columns.left,
            height: Design.Note.height * text,
        )
    }
}
