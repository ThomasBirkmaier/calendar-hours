/// How the parts of the picture stand together.
public enum Arrangement: Hashable, Sendable {
    /// One below the other, as on a phone. The week is a line of its days, which opens.
    case column
    /// The days of the week always stand, with month and year side by side below them.
    case page
    /// Two leaves with the index line between them: the week with its days on the left one, all
    /// else on the right one.
    case sheet

    /// Whether the days of the week always stand.
    public var isWide: Bool { self != .column }

    /// Creates the arrangement of a window with a width.
    ///
    /// The last one stays until the window is a little narrower than its limit. So nothing flutters
    /// while somebody holds an edge near one.
    init(width: Double, after last: Self?) {
        typealias Limits = Design.Arrangement
        let isSheet = width >= Limits.sheet - (last == .sheet ? Limits.stays : 0)
        let isPage = width >= Limits.page - (last == .page ? Limits.stays : 0)
        self = isSheet ? .sheet : isPage ? .page : .column
    }
}
