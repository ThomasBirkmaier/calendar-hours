import HoursCore

extension WeekColumn {
    /// The week before anything has grown in it.
    var ungrown: Self {
        let days = days.map { day in
            Entry(weekday: day.weekday, hours: 0, kind: day.kind, isOff: day.isOff)
        }
        return Self(target: target, days: days, targetPart: 0)
    }

    /// Returns the week a part of the way to what is known of it now.
    ///
    /// Its days are those of now, with the hours and the target on their way.
    func mixed(with now: Self, _ part: Double) -> Self {
        Self(
            // A target that comes or goes stays where it is.
            target: (target ?? now.target)
                .map { $0.mixed(with: now.target ?? $0, part) },
            days: zip(days, now.days).map { $0.mixed(with: $1, part) },
            targetPart: seenTarget.mixed(with: now.seenTarget, part),
        )
    }

    /// Returns how many hours lie below a day in the column.
    ///
    /// A day that turns from home to on site sinks through the others, so none of them jumps.
    func hours(below entry: Entry) -> Double {
        days.reduce(0) { sum, other in
            let isLater = other.weekday.rawValue > entry.weekday.rawValue
            let alike = other.onSite * entry.onSite + (1 - other.onSite) * (1 - entry.onSite)
            let below = other.onSite * (1 - entry.onSite) + (isLater ? alike : 0)
            return sum + other.hours * below
        }
    }
}

extension WeekColumn.Entry {
    /// Returns the day a part of the way to what is known of it now.
    func mixed(with now: Self, _ part: Double) -> Self {
        // A block that comes or goes does so in one form.
        let before = hours > 0 ? onSite : now.onSite
        let after = now.hours > 0 ? now.onSite : onSite
        return Self(
            weekday: weekday,
            hours: hours.mixed(with: now.hours, part),
            kind: now.kind,
            isOff: now.isOff,
            onSite: before.mixed(with: after, part),
        )
    }
}
