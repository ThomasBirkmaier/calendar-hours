extension Columns {
    /// How far outside of the leaf the frame of a figure stands.
    static let outside = Design.Columns.margin - Design.OpenFigure.side

    /// Where the frame of the hours ends: at the hairline beside the days on site or, without
    /// them, as far outside of the leaf as it begins.
    ///
    /// On a leaf whose hairline fades where it stands, it sets out from there when the hours get
    /// the room.
    var hoursEnd: Double {
        let end = right + Self.outside
        let freed = fades * (1 - onSite.part(of: Design.Columns.taken))
        return min(line, end).mixed(with: end, freed)
    }
}
