import HoursCore

/// The state of the picture at one moment, in numbers that change evenly.
///
/// At rest it follows from the place where the person is; on the way it lies between two of them.
public struct Pose: Hashable, Sendable {
    /// The zooms at which the strip rests: a few weeks, a quarter and a year.
    ///
    /// They lie as far from one another as the widths of a week do on a phone, as powers. So the
    /// way to a year goes evenly through the quarter.
    static let zooms = 0.0...5
    static let quarter = 1.0

    /// The week under the cursor; a whole number is the middle of a week.
    public internal(set) var week = 0.0
    /// How much of the time the strip shows: 0 for a few weeks, 1 for a quarter, 5 for a year.
    public internal(set) var zoom = 0.0
    /// How far the week is open, from 0 to 1.
    ///
    /// A push can lead a little beyond the ends.
    public internal(set) var opening = 0.0
    /// How far the hours have turned into days on site, from 0 to 1.
    public internal(set) var share = 0.0
    /// How much room days on site have beside the hours, from 0 to 1.
    ///
    /// It is 0 for somebody who does not use them, so that the hours have all of it. As long as no
    /// place says so, a pose has them.
    public internal(set) var onSite = 1.0
    /// How far the settings are open, from 0 to 1.
    public internal(set) var settings = 0.0
    /// How far the events of an other calendar are open, from 0 to 1.
    public internal(set) var events = 0.0

    /// How far a figure of the month is open and how far one of the year, each from 0 to 1.
    ///
    /// The one of the hours stays open below a list of the other calendars.
    var monthOpen = 0.0
    var yearOpen = 0.0

    /// The hours that fill the height of the strip.
    var hours = Design.Strip.leastHours
    /// The first and the last week that touch the year which the strip shows when it frames one.
    ///
    /// They are no whole numbers while the strip goes from one year to another.
    var firstWeek = 0.0
    var lastWeek = 0.0
    /// The number of the month that the strip shows when it frames one.
    var month = 0.0
    /// How far a finger has hold of the strip, from 0 to 1 and a little beyond while it swings.
    var grasp = 0.0

    /// All weeks that touch the year.
    var weeksOfYear: Stretch { Stretch(first: firstWeek, last: lastWeek) }

    /// How far a whole year has the strip for itself, from 0 to 1.
    var year: Double { zoom.part(of: Self.quarter...Self.zooms.upperBound).eased }

    /// How far a single week is read and no month and no year, from 0 to 1.
    var oneWeek: Double { 1 - zoom.part(of: Self.zooms.lowerBound...Self.quarter).eased }

    /// How far a month is read, from 0 to 1.
    var oneMonth: Double { (1 - oneWeek) * (1 - year) }

    /// The number of the week under the cursor.
    var nearestWeek: Int { Int(week.rounded()) }

    /// The length of the period that the strip frames at the nearest zoom.
    var unit: Period.Unit {
        switch zoom {
        case ..<Self.quarter.half: .week
        case ..<(Self.quarter + Self.zooms.upperBound).half: .month
        default: .year
        }
    }
}

extension Pose {
    /// Creates the pose in which the picture comes to rest at a place.
    init(at place: Place) {
        week = Double(Weeks.number(of: place.day))
        month = Double(Months.number(of: place.day.month))
        zoom =
            switch place.unit {
            case .week: Self.zooms.lowerBound
            case .month: Self.quarter
            case .year: Self.zooms.upperBound
            }
        onSite = place.countsDaysOnSite ? 1 : 0
        show(place.period(.year))
        if let open = place.open { show(open) }
    }

    /// Shows what is open with nothing else beside it.
    private mutating func show(_ open: Place.Open) {
        switch open {
        case .hours(.week): opening = 1
        case .attendance, .remaining: share = 1
        case .settings: settings = 1
        case .other: events = 1
        case .hours, .others: break
        }
        guard !open.isSettings else { return }
        monthOpen = open.unit == .month ? 1 : 0
        yearOpen = open.unit == .year ? 1 : 0
    }

    /// Lets the strip show another year when it frames one.
    mutating func show(_ year: Period) {
        let weeks = Weeks.touching(year)
        firstWeek = Double(weeks.lowerBound)
        lastWeek = Double(weeks.upperBound)
    }
}

extension Pose {
    /// The numbers of a pose by their names.
    enum Part: Int, CaseIterable {
        case week
        case zoom
        case opening
        case share
        case onSite
        case settings
        case events
        case monthOpen
        case yearOpen
        case hours
        case firstWeek
        case lastWeek
        case month
        case grasp

        /// The numbers that say which year the strip shows.
        static let year = [Self.firstWeek, .lastWeek]
        /// The numbers that say where in time the strip is.
        static let time = [.week, .month] + year

        /// Where the number lies in a pose.
        var path: WritableKeyPath<Pose, Double> {
            switch self {
            case .week: \.week
            case .zoom: \.zoom
            case .opening: \.opening
            case .share: \.share
            case .onSite: \.onSite
            case .settings: \.settings
            case .events: \.events
            case .monthOpen: \.monthOpen
            case .yearOpen: \.yearOpen
            case .hours: \.hours
            case .firstWeek: \.firstWeek
            case .lastWeek: \.lastWeek
            case .month: \.month
            case .grasp: \.grasp
            }
        }
    }

    /// One of the numbers.
    subscript(part: Part) -> Double {
        get { self[keyPath: part.path] }
        set { self[keyPath: part.path] = newValue }
    }
}
