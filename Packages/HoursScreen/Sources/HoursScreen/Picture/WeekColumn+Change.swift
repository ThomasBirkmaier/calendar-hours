import HoursCore

extension WeekColumn: Changing {
    var ungrown: Self {
        let days = days.map { day in
            var look = day.look
            (look.block, look.dot) = (0, 0)
            return Entry(weekday: day.weekday, hours: 0, look: look, reason: day.reason)
        }
        return Self(
            target: target,
            days: days,
            targetPart: 0,
            room: room,
            fullTarget: fullTarget,
            countsDaysOnSite: countsDaysOnSite,
            isInOrder: isInOrder,
        )
    }

    func mixed(with now: Self, _ part: Double) -> Self {
        // A target that comes or goes stays where it is.
        let (first, last) = (target ?? now.target, now.target ?? target)
        var column = Self(
            target: first.flatMap { start in last.map { start.mixed(with: $0, part) } },
            days: zip(days, now.days).map { $0.mixed(with: $1, part) },
            targetPart: seenTarget.mixed(with: now.seenTarget, part),
            room: room.mixed(with: now.room, part),
            fullTarget: now.fullTarget ?? fullTarget,
            countsDaysOnSite: now.countsDaysOnSite,
            isInOrder: now.isInOrder,
        )
        // The tenths of what is on its way would say again and again that the week reaches its
        // target and that it does not.
        let share = reached(first).mixed(with: now.reached(last), part)
        if column.reached != share { column.reaching = share }
        return column
    }
}

extension WeekColumn {
    /// The same column with the days in their order.
    var inOrder: Self {
        var column = self
        column.isInOrder = true
        return column
    }

    /// Returns how many hours lie below a day in the column.
    func hours(below entry: Entry) -> Double {
        days.reduce(0) { $0 + $1.hours * part(of: $1, below: entry) }
    }

    /// Returns how much one day lies below another one.
    ///
    /// A day that turns from home to on site sinks through the others, so none of them jumps.
    private func part(of other: Entry, below entry: Entry) -> Double {
        let isLater = other.weekday.rawValue > entry.weekday.rawValue
        guard !isInOrder else { return isLater ? 1 : 0 }
        let (site, own) = (other.look.filled, entry.look.filled)
        let alike = site * own + (1 - site) * (1 - own)
        return site * (1 - own) + (isLater ? alike : 0)
    }

    /// Returns how much another day lies directly or further below a day in the column, or above
    /// it.
    func neighbour(of entry: Entry, isBelow: Bool) -> Double {
        days.lazy.filter { $0.weekday != entry.weekday }
            .reduce(0) { most, other in
                let below = part(of: other, below: entry)
                return max(most, other.look.inColumn * (isBelow ? below : 1 - below))
            }
    }
}

extension WeekColumn.Entry {
    /// Returns the day a part of the way to what is known of it now.
    func mixed(with now: Self, _ part: Double) -> Self {
        Self(
            weekday: weekday,
            hours: hours.mixed(with: now.hours, part),
            look: look.mixed(with: now.look, part),
            reason: now.reason ?? reason,
        )
    }
}
