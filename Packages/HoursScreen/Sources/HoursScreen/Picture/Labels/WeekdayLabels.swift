import HoursCore

/// Writes the letters of the weekdays beside the grid of days.
struct WeekdayLabels {
    private typealias Grid = Design.Grid

    let scale: StripScale

    /// The first letters of the weekdays on the middles of their rows.
    ///
    /// The strip fades away before it reaches them.
    var marks: [Mark] {
        let seen = (1 - scale.pose.calendar) * scale.share.part(of: Grid.lettersCome)
        guard seen > 0 else { return [] }
        let width = Grid.letter
        return Weekday.allCases.filter(\.isWorkingDay)
            .map { weekday in
                let level = scale.level(of: weekday)
                let room = scale.room(at: level, from: scale.letters - width.half, width: width)
                let label = Label(texts: [weekday.letter], Design.Label.plain, room: room, .center)
                return Mark(form: .label(label), tone: .soft, opacity: seen)
            }
    }
}

extension StripScale {
    /// The middle of the letters of the weekdays.
    ///
    /// They stand at the left edge of the screen. A year ends there, and in a wide window it begins
    /// further right. So on the way to a year its first week takes them along.
    var letters: Double {
        typealias Grid = Design.Grid
        let first = place(of: pose.firstWeek) - width.half
        let beside = Grid.lettersBesideYear.value(at: space.wide)
        let inYear = max(first - beside, frame.left + Grid.leastLetters)
        return (frame.left + Grid.letters.value(at: space.wide)).mixed(with: inYear, year)
    }
}
