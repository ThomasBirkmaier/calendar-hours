import HoursCore

extension Place {
    /// Returns what is open as it is read in an arrangement, or nil at rest in the column.
    ///
    /// Where the days of the week always stand, the hours of the week are read as long as nothing
    /// else is open. The list of the calendars and the titles of the work have no place there, so
    /// the calendar that the list marks or the hours behind them are read. All of them open again
    /// in the column.
    public func open(in arrangement: Arrangement) -> Open? {
        read(open, in: arrangement)
    }

    /// Returns what was open before the settings and is open again after them, as it is read in an
    /// arrangement, or nil.
    func below(in arrangement: Arrangement) -> Open? {
        isInSettings ? read(below, in: arrangement) : nil
    }

    private func read(_ open: Open?, in arrangement: Arrangement) -> Open? {
        guard arrangement.isWide else { return open }
        return switch open {
        case nil: .hours(.week)
        case .others(let unit): marked?.calendar.map { .other($0, unit) } ?? .hours(unit)
        case .work(let unit): .hours(unit)
        default: open
        }
    }

    /// Opens something in an arrangement, or closes it when it is open.
    ///
    /// Where the days of the week always stand, their hours have nothing to open. They only close
    /// what else is open, but a calendar stays open while the week takes the place of a month or a
    /// year.
    mutating func tap(_ target: Open, home: Day, in arrangement: Arrangement) {
        if !arrangement.isWide || target.isSettings {
            tap(target, home: home)
        } else if target == open(in: arrangement) {
            closeWhereDaysStand()
        } else if target == .hours(.week), open(in: arrangement)?.calendar == nil {
            closeSettings(home)
            opened = nil
        } else {
            tap(target, home: home)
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
    /// Where the days of the week always stand, the event that is read goes before all else but the
    /// settings.
    mutating func goBack(home: Day, in arrangement: Arrangement) {
        if !arrangement.isWide || showsRules || isInSettings {
            goBack(home: home)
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
