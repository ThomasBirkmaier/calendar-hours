/// Where the week stands above the strip at one moment, whatever its days are.
struct WeekSpace {
    let room: Room
    /// The columns as they stand now.
    let columns: Columns
    /// The same without the days on site open, whether they are or not.
    let columnsAtRest: Columns
    /// Everything as it stands now.
    let heights: Heights
    /// The foot of the times of day above the opened week.
    let times: Double
    /// The hours of the longest week, for which the strip has room now.
    let mostHours: Double
    /// How far the week is open, from 0 to 1, without a push beyond the ends.
    let opening: Double
    /// How far the days on site are open, from 0 to 1.
    let share: Double
    /// How much of the line of the week is there, because it fills at the start.
    let filling: Double
    /// How much of the week is seen, because it goes when the settings open.
    let seen: Double
    /// How far down the days go with their line when the settings open.
    let way: Double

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
        self.room = room
        columns = room.columns(pose)
        columnsAtRest = room.columns(pose, open: 0)
        heights = room.heights(pose)
        times = room.footOfTimes(onSite: pose.onSite)
        mostHours = pose.hours
        opening = pose.opening.clamped(to: 0...1)
        share = pose.share.clamped(to: 0...1)
        way = heights.line - room.rest.line
        filling = pose.filling
        seen = 1 - pose.settings.part(of: Design.WeekChange.goesForSettings)
    }

    /// Returns the columns of a step of the week at rest.
    ///
    /// They are there with days on site and without them only while one gives way to the other.
    func columns(of step: WeekSteps.Step, among steps: WeekSteps) -> Columns {
        guard steps.changesDaysOnSite else { return columnsAtRest }
        let onSite = step.column.countsDaysOnSite ? 1.0 : 0
        return Columns(width: room.size.width, open: 0, onSite: onSite)
    }

    /// Returns the height of a block on its way from the line to a height in its row.
    func block(to height: Double) -> Double {
        line.mixed(with: height, opening.part(of: Design.WeekChange.blockGrows))
    }
}
