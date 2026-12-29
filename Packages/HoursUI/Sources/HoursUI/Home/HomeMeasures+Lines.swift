import HoursScreen

/// The way of the figures into plain lines while the settings open.
///
/// In a column all three of them become such lines. In a sheet only month and year do, which keep
/// their bars. In a page none does.
extension HomeMeasures {
    /// The parts of the way on which dates, chevrons and notes go, all bars, and the title of the
    /// days on site.
    private static let wordsGo = 0.0...0.12
    private static let barsGo = 0.0...0.3
    private static let titleGoes = 0.0...0.4
    /// The one on which the hairline above the week comes.
    private static let hairlineComes = 0.5...1.0
    /// The one on which the name of the week comes in a window, whose title bar has it before.
    private static let nameComes = 0.6...1.0
    /// The one on which the figure of the week gets small and everything goes to its line.
    private static let linesUp = 0.12...0.72

    /// How much is seen of the dates, the chevrons and the notes of the week, from 0 to 1.
    var strengthOfNotes: Double { settings.week.rest(of: Self.wordsGo) }
    /// How much is seen of the chevrons and the notes of a month and a year.
    var strengthOfPeriodNotes: Double { settings.periods.rest(of: Self.wordsGo) }
    /// How much is seen of the bars and of the upright hairline beside the week.
    var strengthOfBars: Double { settings.week.rest(of: Self.barsGo) }
    /// How much is seen of the upright hairlines in the rows of a month and a year.
    var strengthOfPeriodUprights: Double { settings.periods.rest(of: Self.barsGo) }
    /// How much is seen of the title above the days on site of the week.
    var strengthOfTitle: Double { settings.week.rest(of: Self.titleGoes) }
    /// How much is seen of the hairline above the line of the week.
    var strengthOfHead: Double { settings.week.part(of: Self.hairlineComes) }

    /// How much is seen of the name of the week, which in a window only the plain line has.
    var strengthOfName: Double { hasTitleBar ? settings.week.part(of: Self.nameComes) : 1 }
    /// The foot of this name, which in a window comes on the line of the hours.
    var footOfName: Double { hasTitleBar ? heights.figure : heights.headline }

    /// How far the figures have gone to their places in the plain lines, from 0 to 1.
    var lining: Double { settings.week.part(of: Self.linesUp) }
    /// The upper edge of the line of the week, which is only seen with the settings open.
    var headOfLines: Double { heights.month.top - heights.month.closedHeight }
}
