import HoursCore

extension WeekColumn: Changing {
    var ungrown: Self {
        let days = days.map { day in
            var look = day.look
            (look.block, look.dot) = (0, 0)
            return Entry(weekday: day.weekday, hours: 0, look: look)
        }
        return Self(
            target: target,
            days: days,
            targetPart: 0,
            countsDaysOnSite: countsDaysOnSite,
        )
    }

    func mixed(with now: Self, _ part: Double) -> Self {
        Self(
            // A target that comes or goes stays where it is.
            target: (target ?? now.target)
                .map { $0.mixed(with: now.target ?? $0, part) },
            days: zip(days, now.days).map { $0.mixed(with: $1, part) },
            targetPart: seenTarget.mixed(with: now.seenTarget, part),
            countsDaysOnSite: now.countsDaysOnSite,
        )
    }
}

extension WeekColumn {
    /// Returns how many hours lie below a day in the column.
    func hours(below entry: Entry) -> Double {
        days.reduce(0) { $0 + $1.hours * $1.part(below: entry) }
    }

    /// Returns how much another day lies directly or further below a day in the column, or above
    /// it.
    func neighbour(of entry: Entry, isBelow: Bool) -> Double {
        days.lazy.filter { $0.weekday != entry.weekday }
            .reduce(0) { most, other in
                let below = other.part(below: entry)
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
        )
    }

    /// Returns how much this day lies below another one in the column.
    ///
    /// A day that turns from home to on site sinks through the others, so none of them jumps.
    func part(below entry: Self) -> Double {
        let (site, other) = (look.filled, entry.look.filled)
        let alike = site * other + (1 - site) * (1 - other)
        let isLater = weekday.rawValue > entry.weekday.rawValue
        return site * (1 - other) + (isLater ? alike : 0)
    }
}
