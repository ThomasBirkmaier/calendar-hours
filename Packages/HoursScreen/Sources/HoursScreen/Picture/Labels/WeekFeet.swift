import HoursCore

/// How much is seen of what stands below each week: its date or the hours of a calendar, or in
/// their place its hours in the month that is read.
///
/// Two of them never stand there at once. Each one has gone before another one comes.
struct WeekFeet {
    private typealias Label = Design.Label

    private let scale: StripScale
    /// The weeks of the month that is read.
    private let month: Stretch

    private var pose: Pose { scale.pose }
    private var wide: Double { scale.space.wide }
    /// How far what stands below the weeks in a wide window has come, for which the names of the
    /// months first make room.
    private var comes: Double { wide.part(of: Design.WideLabel.feetCome) }
    /// How much is seen of all texts that belong to weeks in a wide window, because a year has
    /// other ones, and on the way there the weeks get too narrow for hours.
    private var beforeYear: Double {
        (1 - scale.year.part(of: Label.namesGo)) * scale.width.part(of: Label.hoursFit)
    }

    /// Creates it for the moment of a scale.
    init(on scale: StripScale) {
        self.scale = scale
        month = Framed(scale.pose).month
    }

    /// Returns how much is seen of the date of a week, or of the hours of a calendar in its place,
    /// from 0 to 1.
    ///
    /// They are there while a few weeks are read. In a wide window a month does not change the
    /// weeks beside it, so these keep them.
    func inWeek(_ week: Int) -> Double {
        let alone = pose.oneWeek.part(of: Label.datesCome)
        let beside = (1 - wayToHours(week)).part(of: Label.datesCome) * beforeYear
        return alone.mixed(with: beside, comes) * pose.calendar.turning
    }

    /// Returns how much is seen of the hours of a week while its month is read, from 0 to 1.
    ///
    /// They are there only as long as those of two weeks have room beside each other.
    func inMonth(_ week: Int) -> Double {
        let framed =
            (1 - pose.passing) * (1 - pose.oneWeek).part(of: Label.hoursCome)
            * scale.width.part(of: Label.hoursFit) * (1 - scale.share.part(of: Label.hoursGo))
            * month.share(of: Double(week))
        let instead = wayToHours(week).part(of: Label.hoursCome) * beforeYear
        return framed.mixed(with: instead, comes) * pose.calendar.turning
    }

    /// Returns how far a week belongs to the month that is read in a wide window, where its date
    /// can stand below it, from 0 to 1.
    func isRead(_ week: Int) -> Double { month.share(of: Double(week)) * pose.oneMonth * wide }

    /// Returns whether a date stands below a week, or stood there last.
    func hasDate(_ week: Int) -> Bool {
        guard wide > 1.0.half else { return pose.hasDates }
        return pose.shownCalendar == nil && pose.unit != .year && wayToHours(week) < 1.0.half
    }

    /// Returns how far the hours of a week have taken the place of its date in a wide window, from
    /// 0 to 1.
    private func wayToHours(_ week: Int) -> Double {
        month.share(of: Double(week)) * pose.framesMonth * (1 - scale.share)
    }
}
