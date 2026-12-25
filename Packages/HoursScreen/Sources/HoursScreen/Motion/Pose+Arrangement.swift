extension Pose {
    /// How far the days of the week stand below its figure, from 0 to 1, whether because the week
    /// is open or because they always do.
    ///
    /// The difference of the week comes with them.
    public var standing: Double {
        opening.clamped(to: 0...1).mixed(with: 1, page.clamped(to: 0...1))
    }

    /// How far the days on site have the place of the hours above the strip, from 0 to 1.
    ///
    /// Where the days of the week always stand, no figure moves for them.
    public var shareAbove: Double {
        share.clamped(to: 0...1) * (1 - page.clamped(to: 0...1))
    }
}
