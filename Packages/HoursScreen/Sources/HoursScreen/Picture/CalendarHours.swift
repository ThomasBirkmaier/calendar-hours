import HoursCore

/// The hours of the calendars without a role in one week, as decimal numbers.
struct CalendarHours: Changing {
    /// Those of each calendar with an event.
    let hours: [CalendarID: Double]

    var ungrown: Self { Self(hours: [:]) }

    func mixed(with now: Self, _ part: Double) -> Self {
        let calendars = Set(hours.keys).union(now.hours.keys)
        let mixed = calendars.map { calendar in
            (
                calendar,
                hours[calendar, default: 0].mixed(with: now.hours[calendar, default: 0], part),
            )
        }
        return Self(hours: Dictionary(uniqueKeysWithValues: mixed))
    }

    /// Returns the hours while one calendar is seen or gives way to another.
    ///
    /// They are those of the first one from the start, however far it has come.
    func sum(in mix: CalendarMix) -> Double {
        guard mix.whole > 0 else { return 0 }
        return mix.parts.reduce(0) { $0 + $1.value * hours[$1.key, default: 0] } / mix.whole
    }
}
