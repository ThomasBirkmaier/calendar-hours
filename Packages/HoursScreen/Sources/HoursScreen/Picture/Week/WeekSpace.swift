/// Where the week stands above the strip at one moment, whatever its days are.
struct WeekSpace {
    let room: Room
    /// The columns as they stand now, and where the hours end while the days on site are closed.
    let columns: Columns
    let end: Double
    /// Everything as it stands now and with the week open.
    let heights: Heights
    let open: Heights
    /// How wide an hour is in the line of the week.
    ///
    /// All weeks have the same scale, that of the strip.
    let hour: Double
    /// How far the week is open, from 0 to 1, without a push beyond the ends.
    let opening: Double
    /// How far the days on site are open, from 0 to 1.
    let share: Double
    /// How much of the week is seen, because it goes when the settings open.
    let seen: Double
    /// How far down the days go with their line when the settings open.
    let way: Double

    /// How much larger than by default the device shows text.
    var text: Double { room.text }
    /// Where the times of day begin and end.
    var times: ClosedRange<Double> {
        let start = columns.left + Design.DayTime.head * text
        // While the picture fits, there is always far more space than this.
        return start...max(columns.right - Design.DayTime.foot * text, start + 1)
    }
    /// The height of a day in the line of the week.
    var line: Double {
        Design.DayLine.block.mixed(with: Design.DayLine.blockOfDays, share) * text
    }
    /// How much is seen of what stands beside the days as long as the week is closed.
    var beside: Double { seen * closed }
    /// How much is seen of what stands below them as long as the week is closed.
    var rest: Double { below * closed }
    /// How much is seen of what stands below the line, whether the week is open or not.
    var below: Double { seen * (1 - share.part(of: Design.WeekChange.lineGoesForDays)) }

    /// How far the week is closed, for what is gone long before it is open.
    private var closed: Double { 1 - opening.part(of: Design.WeekChange.lineGoes) }

    /// Creates the space for a pose.
    init(_ pose: Pose, in room: Room) {
        self.room = room
        columns = room.columns(pose)
        end = Columns(width: room.size.width, open: 0).hours
        heights = room.heights(pose)
        open = room.open
        hour = (columns.hours - columns.left) / (pose.hours + Design.Strip.spareHours)
        opening = pose.opening.clamped(to: 0...1)
        share = pose.share.clamped(to: 0...1)
        way = heights.line - open.line
        seen = 1 - pose.settings.part(of: Design.WeekChange.goesForSettings)
    }

    /// Returns the height of a block on its way from the line to a height in its row.
    func block(to height: Double) -> Double {
        line.mixed(with: height, opening.part(of: Design.WeekChange.blockGrows))
    }
}
