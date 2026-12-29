/// Where the week stands above the strip at one moment, whatever its days are.
struct WeekSpace {
    private typealias Curtain = Design.Curtain

    let room: Room
    /// The columns as they stand now.
    let columns: Columns
    /// Everything as it stands now in the column, from whose line the days come loose.
    let heights: Heights
    /// The hours of the longest week, for which the strip has room now.
    let mostHours: Double
    /// How far the days stand below the figure, from 0 to 1, without a push beyond the ends.
    let opening: Double
    /// How far the days on site have the place of the hours, from 0 to 1.
    let share: Double
    /// How much of the line of the week is there, because it fills at the start.
    let filling: Double
    /// How much of the week is seen, because it goes when the settings open.
    let seen: Double
    /// How much is seen of the days, of their texts, and of the hours above and behind them, while
    /// the settings press the days of a page together.
    let days: Double
    let words: Double
    let hours: Double
    /// How far down the days go with their line when the settings open in the column.
    let way: Double
    let pose: Pose
    /// Whose events are seen in the rows of the days, if any are.
    let source: RowSource

    /// The columns of the line of the week without the days on site open, whether they are or not.
    ///
    /// The line stands in the column alone, so the days that come loose from it for another
    /// arrangement leave everything in it as it is.
    var columnsAtRest: Columns { Columns(in: room.leaf, open: 0, onSite: pose.onSite) }
    /// Where the times of day begin and end in the rows of the days.
    var times: ClosedRange<Double> { room.times(from: columns.left, to: columns.right) }
    /// The foot of the times of day above the first of them.
    var timesFoot: Double { room.rows(of: 1, pose).top - Design.DayScale.foot * text }
    /// How much larger than by default the device shows text.
    var text: Double { room.text }
    /// The height of a day in the line of the week.
    var line: Double {
        Design.DayLine.block.mixed(with: Design.DayLine.blockOfDays, share) * text
    }
    /// How much is seen of what stands beside the days as long as the week is closed.
    var beside: Double { seen * closed }
    /// How much is seen of what stands below them as long as the week is closed.
    var rest: Double { below * closed }
    /// The same for the reasons for days off, which are gone before a day passes them.
    var reasons: Double { below * (1 - opening.part(of: Design.WeekChange.reasonsGo)) }
    /// How much is seen of what stands below the line, whether the week is open or not.
    var below: Double { seen * (1 - share.part(of: Design.WeekChange.lineGoesForDays)) }

    /// How far the week is closed, for what is gone long before it is open.
    private var closed: Double { 1 - opening.part(of: Design.WeekChange.lineGoes) }

    /// How much is seen of the ways to work, which come with days on site.
    ///
    /// When these go out of use each way counts as work and has a block at once.
    var commutes: Double { columns.onSite }

    /// Creates the space for a pose.
    init(_ pose: Pose, in room: Room) {
        (self.room, self.pose) = (room, pose)
        columns = room.columns(pose)
        heights = room.column(pose)
        mostHours = pose.hours
        opening = pose.standing
        share = pose.shareAbove
        way = (heights.line - room.rest.line) * (1 - room.arrangementWay(pose).rows)
        filling = pose.filling
        let settings = room.settingsWay(pose)
        seen = settings.besideLine
        days = 1 - settings.days.part(of: Curtain.daysGo)
        words = 1 - settings.days.part(of: Curtain.wordsGo)
        hours = 1 - settings.days.part(of: Curtain.scaleGoes)
        source = pose.rowSource
    }

    /// Returns the columns of a step of the week at rest.
    ///
    /// They are there with days on site and without them only while one gives way to the other.
    func columns(of step: WeekSteps.Step, among steps: WeekSteps) -> Columns {
        guard steps.changesDaysOnSite else { return columnsAtRest }
        return Columns(in: room.leaf, open: 0, onSite: step.column.countsDaysOnSite ? 1 : 0)
    }

    /// Returns the ways of the days, each with a part of a row from 0 to 1.
    func ways(of days: [Double]) -> WeekOpening { room.opening(days, pose) }

    /// Returns the height of a block on its way from the line to a height in its row.
    func block(to height: Double) -> Double {
        line.mixed(with: height, opening.part(of: Design.WeekChange.blockGrows))
    }
}
