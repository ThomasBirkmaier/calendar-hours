extension Room {
    private typealias Upright = Design.Upright

    /// Returns from where to where the upright hairline goes that parts the hours of the week from
    /// its days on site.
    ///
    /// In the column it reaches down beside the words that stand below the line while these days
    /// are open, and with the week open it ends beside the figures. Where the days always stand, it
    /// ends below the bar. In a window it begins at the top of the figure.
    public func besideWeek(_ pose: Pose) -> ClosedRange<Double> {
        let heights = heights(pose)
        let head = hasTitleBar ? -Design.Standing.words : Upright.head
        let top = heights.headline + head * text
        let below = Upright.foot.mixed(with: Upright.footOfPage, arrangementWay(pose).rows)
        let foot = (heights.line + below * text)
            .mixed(with: heights.figure, heights.opened.clamped(to: 0...1))
        return top...max(foot, top)
    }
}
