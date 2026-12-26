import HoursScreen

/// The way of the figures into three plain lines while the settings open.
extension HomeMeasures {
    /// The parts of the way on which dates, chevrons and notes go, all bars, and the title of the
    /// days on site.
    private static let wordsGo = 0.0...0.12
    private static let barsGo = 0.0...0.3
    private static let titleGoes = 0.0...0.4
    /// The one on which the hairline above the week comes.
    private static let hairlineComes = 0.5...1.0
    /// The one on which the figure of the week gets small and everything goes to its line.
    private static let linesUp = 0.12...0.72

    /// How much is seen of the dates, the chevrons and the notes, from 0 to 1.
    var strengthOfNotes: Double { settings.rest(of: Self.wordsGo) }
    /// How much is seen of the bars and of the upright hairlines.
    var strengthOfBars: Double { settings.rest(of: Self.barsGo) }
    /// How much is seen of the title above the days on site of the week.
    var strengthOfTitle: Double { settings.rest(of: Self.titleGoes) }
    /// How much is seen of the hairline above the line of the week.
    var strengthOfHead: Double { settings.part(of: Self.hairlineComes) }

    /// How far the figures have gone to their places in the plain lines, from 0 to 1.
    var lining: Double { settings.part(of: Self.linesUp) }
    /// The size of the names and figures of month and year, for text of the default size.
    var rowSize: Double { heights.month.figureSize / text }
    /// The upper edge of the line of the week, which is only seen with the settings open.
    var headOfLines: Double { heights.month.top - heights.month.closedHeight }
}
