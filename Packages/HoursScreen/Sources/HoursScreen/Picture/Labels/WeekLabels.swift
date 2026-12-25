import HoursCore

/// Writes what stands below the weeks: the dates of their Mondays, or their hours in an open month
/// and with one calendar on the strip.
struct WeekLabels {
    let scale: StripScale
    let texts: StripTexts
    /// The number of the present week.
    let present: Int
    /// How far a pointer reads weeks and days.
    var pointed: [Pointed: Double] = [:]

    private var pose: Pose { scale.pose }

    /// Returns the labels of some weeks that are seen.
    func marks(of weeks: ClosedRange<Int>) -> [Mark] {
        let feet = WeekFeet(on: scale)
        return weeks.flatMap { [inWeek($0, feet), inMonth($0, feet)].compactMap(\.self) }
            .filter(\.isSeen)
    }

    /// Returns the date of a week or the hours of a calendar in it, or nil when neither is there.
    ///
    /// Only the week that is read has its date where it has no hours, so it always says which it
    /// is. This date goes on the way to the next week.
    private func inWeek(_ week: Int, _ feet: WeekFeet) -> Mark? {
        let seen = feet.inWeek(week)
        guard seen > 0 else { return nil }
        guard let calendar = pose.shownCalendar else {
            return date(of: week, read: feet.isRead(week)).faded(to: seen)
        }
        let hours = texts.hours(of: calendar, in: week, of: Weeks.week(week))
        guard hours.isEmpty else {
            let room = room(below: week, width: scale.width(at: Pose.zooms.lowerBound))
            return mark(hours, below: week, in: room, read: 0)
                .faded(to: seen * opacity(of: room, half: Design.WideLabel.hours))
        }
        guard week == pose.nearestWeek else { return nil }
        let way = abs(Double(week) - pose.week)
        return date(of: week, read: 0).faded(to: seen * way.turning)
    }

    /// Returns the date of a week.
    ///
    /// The date of the present week has the colour of now as soon as the cursor has left the week.
    /// Where hours take the place of the dates, a tick says the same.
    private func date(of week: Int, read: Double) -> Mark {
        let width = scale.width(at: Pose.zooms.lowerBound)
        let wide = scale.space.wide
        let way = Double(week) - pose.week
        let date = WeekDate(texts.date(of: week), at: way, in: width, wide: wide)
        let isShort = date.half == Design.WideLabel.date
        let own = isShort ? width.mixed(with: Design.WideLabel.dateRoom, wide) : width
        let room = room(below: week, width: own, aside: date.aside)
        let fits = isShort ? 1 : scale.width.part(of: Design.WideLabel.longDateComes)
        let isNow = pose.shownCalendar == nil && week == present && week != pose.nearestWeek
        return mark(date.texts, below: week, in: room, read: isNow ? 1 : read)
            .turned(to: .now, isNow ? 1 : 0)
            .faded(
                to: date.seen * 1.0.mixed(with: fits, wide) * opacity(of: room, half: date.half)
            )
    }

    /// Returns the hours of a week in the frame of the month that is read, or nil when it has none
    /// or they are not seen.
    private func inMonth(_ week: Int, _ feet: WeekFeet) -> Mark? {
        let seen = feet.inMonth(week)
        guard seen > 0 else { return nil }
        let (month, part) = month(of: week)
        let hours = texts.hours(of: pose.shownCalendar, in: week, of: month)
        guard !hours.isEmpty else { return nil }
        let room = room(below: week, width: scale.width(at: Pose.quarter))
        let label = Label(texts: hours, Design.Label.read, room: room, .center)
        let opacity = seen * part * opacity(of: room, half: Design.WideLabel.hours)
        return Mark(form: .label(label), tone: .ink, opacity: opacity)
    }

    /// Returns the month whose days count in the hours of a week, and how much of these hours is
    /// seen, from 0 to 1.
    ///
    /// A week that lies in two months has other hours in each of them. While the frame goes from
    /// one to the other, those of the first have gone before those of the second come.
    private func month(of week: Int) -> (month: Period, part: Double) {
        let framed = Months.month(pose.nearestMonth)
        guard Weeks.touching(framed).contains(week) else {
            return (Period(.month, containing: Weeks.thursday(of: week)), 1)
        }
        let isShared =
            Weeks.week(week).days.lowerBound.month != Weeks.week(week).days.upperBound.month
        let way = abs(pose.month - Double(pose.nearestMonth))
        return (framed, isShared ? way.turning : 1)
    }

    /// Returns a text below a week while a few weeks are seen.
    ///
    /// It stands out more and more as it goes into the glass or as its month or a pointer reads it,
    /// and is bold when its week is the one at the cursor or when most of it stands out.
    private func mark(
        _ texts: [String],
        below week: Int,
        in room: Box,
        read: Double,
    ) -> Mark {
        let part = max(read, pointed[.week(week)] ?? 0)
        let near = (1 - abs(Double(week) - pose.week)).part(of: Design.Label.turns)
        let isBold = week == pose.nearestWeek || part > 1.0.half
        let style = isBold ? Design.Label.read : Design.Label.plain
        let label = Label(texts: texts, style, room: room, .center)
        return Mark(form: .label(label), tone: .soft, opacity: 1)
            .turned(to: .ink, max(near, part))
    }

    /// Returns the room of a text below a week, or so far right of its middle.
    ///
    /// It is as wide as a week where the strip comes to rest. So the form of a text never changes
    /// on the way, and at rest no two texts can meet, whatever the font.
    private func room(below week: Int, width: Double, aside: Double = 0) -> Box {
        let left = scale.middle(of: week) + aside - width.half
        return scale.room(on: Design.Label.first, Design.Label.plain, from: left, width: width)
    }

    /// Returns how much is seen of a text in the middle of its room, because the edge of the screen
    /// would cut it.
    ///
    /// In a wide window its own edge decides, which half of its width tells.
    private func opacity(of room: Box, half: Double) -> Double {
        let way = min(room.middle - scale.frame.left, scale.frame.right - room.middle)
        return way.part(of: Design.Label.edgeFades)
            .mixed(with: (way - half).part(of: Design.WideLabel.edgeFades), scale.space.wide)
    }
}
