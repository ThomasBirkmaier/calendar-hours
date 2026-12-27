extension Room {
    /// The end of the toolbar beside its button, in the place of the way back to today.
    ///
    /// It lies above the heights of the room. The title of the window stands at its other end.
    var noticesInToolbar: Box {
        typealias Notices = Design.ToolbarNotices
        return Box(
            left: 0,
            top: -Notices.toolbar,
            width: size.width - Notices.side - Notices.button - Notices.gap,
            height: Notices.toolbar,
        )
    }

    /// Returns what a notice says in the toolbar.
    ///
    /// Without room for its words, the system would hide it and the button beside it in a menu.
    public func wordsInToolbar(of notice: Notice) -> TapText {
        size.width < Design.ToolbarNotices.narrow ? notice.shortWords : notice.words
    }

    /// Returns the rows of the notices in the toolbar of a window, one below the other around its
    /// middle.
    ///
    /// The text of each ends at the right on the middle of its row. The row of a question is as
    /// high as the line around it. A question that stands alone takes a click as high as the button
    /// beside it.
    public func rows(of notices: [Notice]) -> [Box] {
        typealias Notices = Design.ToolbarNotices
        let place = noticesInToolbar
        let line = notices.count < Notices.many ? Notices.line : Notices.closeLine
        let question = notices.count > 1 ? Notices.lowQuestion : Notices.question
        let heights = notices.map { $0.words.tap == nil ? line : question }
        var top = place.top + (place.height - heights.reduce(0, +)).half
        return heights.map { height in
            defer { top += height }
            return Box(left: place.left, top: top, width: place.width, height: height)
        }
    }
}
