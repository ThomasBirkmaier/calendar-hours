import HoursCore

extension Place {
    /// Returns what is open as it is read in an arrangement, or nil at rest in the column.
    ///
    /// Where the days of the week always stand, the hours of the week are read as long as nothing
    /// else is open. The list of all calendars and the titles of the work have no place there, so
    /// the hours behind them are read. All of them open again in the column.
    public func open(in arrangement: Arrangement) -> Open? {
        guard arrangement.isWide else { return open }
        return switch open {
        case nil: .hours(.week)
        case .others(let unit), .work(let unit): .hours(unit)
        default: open
        }
    }

    /// Opens something in an arrangement, or closes it when it is open.
    ///
    /// Where the days of the week always stand, their hours have nothing to open. They only close
    /// what else is open.
    mutating func tap(_ target: Open, today: Day, in arrangement: Arrangement) {
        if !arrangement.isWide {
            tap(target, today: today)
        } else if target == open(in: arrangement) {
            closeWhereDaysStand()
        } else if target == .hours(.week) {
            opened = nil
        } else {
            tap(target, today: today)
        }
    }

    /// Opens the hours of the week that holds a day, which where the days of the week always stand
    /// are open as soon as nothing else is.
    mutating func openHours(of day: Day, in arrangement: Arrangement) {
        openHours(of: day)
        if arrangement.isWide { opened = nil }
    }

    /// Reads an event in its day, or lets go of the one that is read.
    mutating func toggle(_ event: DayEvent) { self.event = self.event == event ? nil : event }

    /// Reads the event that follows the one which is read in the day of a last event, or the first
    /// one when none follows.
    mutating func readNextEvent(upTo last: DayEvent) {
        guard last.position >= 0 else { return }
        let next = event.map { $0.day == last.day ? $0.position + 1 : 0 } ?? 0
        event = DayEvent(day: last.day, position: next > last.position ? 0 : next)
    }

    /// Goes back one step in an arrangement.
    ///
    /// Where the days of the week always stand, the event that is read goes before all else.
    mutating func goBack(today: Day, in arrangement: Arrangement) {
        if !arrangement.isWide || showsRules {
            goBack(today: today)
        } else if event != nil {
            event = nil
        } else {
            closeWhereDaysStand()
        }
    }

    /// Closes what is open and passes over what is read alike, such as the list of all calendars.
    private mutating func closeWhereDaysStand() {
        let read = open(in: .page)
        guard read != .hours(.week) else { return }
        repeat { opened = opened?.behind } while open(in: .page) == read
    }
}
