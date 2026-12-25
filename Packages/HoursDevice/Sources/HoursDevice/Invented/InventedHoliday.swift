import HoursCore

/// The holidays of the invented calendars, on their true dates from 2025 to 2027.
enum InventedHoliday: String, CaseIterable {
    case newYear = "New Year"
    case epiphany = "Epiphany"
    case carnivalMonday = "Carnival Monday"
    case goodFriday = "Good Friday"
    case easterMonday = "Easter Monday"
    case labourDay = "Labour Day"
    case ascensionDay = "Ascension Day"
    case whitMonday = "Whit Monday"
    case corpusChristi = "Corpus Christi"
    case dayOfRepentance = "Day of Repentance"
    case christmasEve = "Christmas Eve"
    case christmasDay = "Christmas Day"
    case newYearsEve = "New Year’s Eve"

    /// The title of its events.
    var title: EventTitle { EventTitle(rawValue) }

    /// Whether nobody works on it.
    var isOff: Bool {
        switch self {
        case .carnivalMonday, .dayOfRepentance, .christmasEve, .newYearsEve: false
        default: true
        }
    }

    /// The dates as day, month and year, without a year for one that is the same in each year.
    private var dates: [String] {
        switch self {
        case .newYear: ["1/1"]
        case .epiphany: ["6/1"]
        case .carnivalMonday: ["3/3/2025", "16/2/2026", "8/2/2027"]
        case .goodFriday: ["18/4/2025", "3/4/2026", "26/3/2027"]
        case .easterMonday: ["21/4/2025", "6/4/2026", "29/3/2027"]
        case .labourDay: ["1/5"]
        case .ascensionDay: ["29/5/2025", "14/5/2026", "6/5/2027"]
        case .whitMonday: ["9/6/2025", "25/5/2026", "17/5/2027"]
        case .corpusChristi: ["19/6/2025", "4/6/2026", "27/5/2027"]
        case .dayOfRepentance: ["19/11/2025", "18/11/2026", "17/11/2027"]
        case .christmasEve: ["24/12"]
        case .christmasDay: ["25/12"]
        case .newYearsEve: ["31/12"]
        }
    }

    /// Creates the holiday of a day, or nil when the day has none.
    init?(on day: Day) {
        let date = "\(day.numberInMonth)/\(day.month.numberInYear)"
        let found = Self.allCases
            .first { !Set([date, "\(date)/\(day.month.year)"]).isDisjoint(with: $0.dates) }
        guard let found else { return nil }
        self = found
    }
}
