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
    /// How far the week of which the figures tell is away from the one under the cursor, in weeks.
    ///
    /// It is 0 but on a way that no hand has begun, and soon after its end.
    var lead = 0.0
    /// How much of the time the strip shows: 0 for a few weeks, 1 for a quarter, 5 for a year.
    public internal(set) var zoom = 0.0
    /// How far the week is open, from 0 to 1.
    ///
    /// A push can lead a little beyond the ends.
    public internal(set) var opening = 0.0
    /// How far the days of the week stand below its figure whether it is open or not, with month
    /// and year side by side, from 0 for the column to 1 for a page or a sheet.
    public internal(set) var page = 0.0
    /// How far month, year and other calendars stand beside the week on a leaf of their own, from 0
    /// to 1.
    public internal(set) var sheet = 0.0
    /// How far the hours have turned into days on site, from 0 to 1.
    public internal(set) var share = 0.0
    /// How much room days on site have beside the hours, from 0 to 1.
    ///
    /// It is 0 for somebody who does not use them, so that the hours have all of it. As long as no
    /// place says so, a pose has them.
    public internal(set) var onSite = 1.0
    /// How far the days on site are known and no cause withholds them, from 0 to 1.
    ///
    /// Without them, no frame stands around the place that they leave.
    var daysKnown = 1.0
    /// How far the settings are open, from 0 to 1.
    public internal(set) var settings = 0.0
    /// How far the events of an other calendar are open, from 0 to 1.
    public internal(set) var events = 0.0

    /// How far a figure of the month is open and how far one of the year, each from 0 to 1.
    ///
    /// The one of the hours stays open below a list of the other calendars and below one of them.
    var monthOpen = 0.0
    var yearOpen = 0.0
    /// How much of `share` belongs to the days on site of the month, and how much to those of the
    /// year.
    ///
    /// The rest belongs to those of the week.
    var monthShare = 0.0
    var yearShare = 0.0

    /// How far one calendar has the strip in place of the work, from 0 to 1.
    var calendar = 0.0
    /// Which one that is, or several while one gives way to another.
    ///
    /// There is none while none is seen.
    var calendars = CalendarMix.empty
    /// The hours of the longest week of this calendar.
    var calendarHours = Design.Calendar.leastHours

    /// How far the list of all calendars without a role is open, from 0 to 1.
    var list = 0.0
    /// How many lines these calendars need in the list.
    var lines = 1.0

    /// The hours that fill the height of the strip.
    var hours = Design.Strip.leastHours
    /// The first and the last week that touch the year which the strip shows when it frames one.
    ///
    /// They are no whole numbers while the strip goes from one year to another.
    var firstWeek = 0.0
    var lastWeek = 0.0
    /// The number of the month that the strip shows when it frames one.
    var month = 0.0
    /// How far the strip passes the month on its way between a few weeks and a year, from 0 to 1.
    ///
    /// Then it shows nothing that belongs to a month, because that would only flash.
    var passing = 0.0
    /// How far a week narrows evenly on this way, whatever width it has in a quarter, from 0 to 1.
    ///
    /// It goes with `passing`, but not below two fingers, which bring the month back: a week keeps
    /// the width that they give it.
    var evenness = 0.0
    /// How far a finger has hold of the strip, from 0 to 1 and a little beyond while it swings.
    var grasp = 0.0
    /// How fast its momentum has moved the strip lately, in weeks per second.
    var pace = 0.0
    /// How much of the line of the week is there, from 0 to 1, because it fills at the start.
    var filling = 1.0
    /// How far the columns have gone from what was known before to what is known now, from 0 to 1.
    var renewal = 1.0
    /// The same for the change before, which may still be on its way when the next one waits.
    var lastRenewal = 1.0

    /// The week of which the figures tell, as a place on the strip.
    var toldWeek: Double { week + lead }

    /// Whether all figures still tell of what was known before a changed setting has led the strip
    /// away.
    var tellsOfLastFacts = false

    /// All weeks that touch the year.
    var weeksOfYear: Stretch { Stretch(first: firstWeek, last: lastWeek) }

    /// How far a whole year has the strip for itself, from 0 to 1.
    var year: Double { zoom.part(of: Self.quarter...Self.zooms.upperBound).eased }

    /// How far a single week is read and no month and no year, from 0 to 1.
    var oneWeek: Double { 1 - zoom.part(of: Self.zooms.lowerBound...Self.quarter).eased }

    /// How far a month is framed or was so before its year, from 0 to 1.
    var framesMonth: Double { (1 - oneWeek) * (1 - passing) }

    /// How far a month is read, from 0 to 1.
    var oneMonth: Double { framesMonth * (1 - year) }

    /// How far what is framed is a year and no month, from 0 to 1.
    ///
    /// A year is so much longer that a trace of it would still be seen, so it goes gently.
    var framesYear: Double { year.mixed(with: 1, passing.eased) }

    /// How far a month or a year is framed and no longer a single week, from 0 to 1.
    ///
    /// A year that is framed right after a single week takes the whole way for it.
    var framing: Double { (1 - oneWeek).mixed(with: zoom.part(of: Self.zooms), passing) }

    /// Whether only a few weeks or a whole year are seen, so that nothing tells of a month.
    var hasNoMonth: Bool { oneWeek == 1 || year == 1 }

    /// Whether the zoom is at one of its ends, where a week has the same width on every way.
    var isAtEndOfZooms: Bool { Self.zooms.lowerBound == zoom || Self.zooms.upperBound == zoom }

    /// Whether the figures below the strip tell of days on site and no longer of hours.
    var showsDays: Bool { share > 1.0.half }

    /// The calendar of which the figures below the strip tell, or nil while they tell of the work.
    var shownCalendar: CalendarID? { calendar > 1.0.half ? calendars.named : nil }

    /// Whether dates stand below the weeks and no hours.
    var hasDates: Bool { unit == .week && shownCalendar == nil }

    /// The number of the week under the cursor.
    var nearestWeek: Int { Int(week.rounded()) }

    /// The number of the month that is framed, or of the nearer one on the way between two.
    var nearestMonth: Int { Int(month.rounded()) }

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
    /// Creates the pose in which the picture comes to rest at a place in an arrangement.
    init(at place: Place, in arrangement: Arrangement) {
        page = arrangement.isWide ? 1 : 0
        sheet = arrangement == .sheet ? 1 : 0
        week = Double(Weeks.number(of: place.day))
        month = Double(Months.number(of: place.day.month))
        onSite = place.countsDaysOnSite ? 1 : 0
        zoom =
            switch place.unit {
            case .week: Self.zooms.lowerBound
            case .month: Self.quarter
            case .year: Self.zooms.upperBound
            }
        show(place.open)
        show(place.period(.year))
        // Where the days of the week stand, they show the events of a calendar, and all calendars
        // have a place of their own.
        if arrangement.isWide { (events, list) = (0, 0) }
    }

    /// Lets the picture show what is open.
    private mutating func show(_ open: Place.Open?) {
        if let open, !open.isSettings {
            monthOpen = open.unit == .month ? 1 : 0
            yearOpen = open.unit == .year ? 1 : 0
        }
        switch open {
        case .hours(.week): opening = 1
        case .attendance, .remaining: (share, monthShare, yearShare) = (1, monthOpen, yearOpen)
        case .settings: settings = 1
        case .others: list = 1
        case .other(let shown, _):
            events = 1
            calendar = 1
            calendars = CalendarMix(of: shown)
        case .hours, nil: break
        }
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
        case lead
        case zoom
        case opening
        case page
        case sheet
        case share
        case onSite
        case daysKnown
        case settings
        case events
        case monthOpen
        case yearOpen
        case monthShare
        case yearShare
        case calendar
        case calendarHours
        case list
        case lines
        case hours
        case firstWeek
        case lastWeek
        case month
        case passing
        case evenness
        case grasp
        case pace
        case filling
        case renewal
        case lastRenewal

        /// The numbers that say which year the strip shows.
        static let year = [Self.firstWeek, .lastWeek]
        /// The numbers that say where in time the strip is.
        static let time = [.week, .month] + year
        /// The numbers that say how wide a week is, which two fingers hold.
        static let pinched = [Self.zoom, .evenness]

        /// The numbers for which a journey plans a way that begins later.
        static let journey = time + [.zoom, .hours, .renewal]

        /// Where the number lies in a pose.
        var path: WritableKeyPath<Pose, Double> {
            switch self {
            case .week: \.week
            case .lead: \.lead
            case .zoom: \.zoom
            case .opening: \.opening
            case .page: \.page
            case .sheet: \.sheet
            case .share: \.share
            case .onSite: \.onSite
            case .daysKnown: \.daysKnown
            case .settings: \.settings
            case .events: \.events
            case .monthOpen: \.monthOpen
            case .yearOpen: \.yearOpen
            case .monthShare: \.monthShare
            case .yearShare: \.yearShare
            case .calendar: \.calendar
            case .calendarHours: \.calendarHours
            case .list: \.list
            case .lines: \.lines
            case .hours: \.hours
            case .firstWeek: \.firstWeek
            case .lastWeek: \.lastWeek
            case .month: \.month
            case .passing: \.passing
            case .evenness: \.evenness
            case .grasp: \.grasp
            case .pace: \.pace
            case .filling: \.filling
            case .renewal: \.renewal
            case .lastRenewal: \.lastRenewal
            }
        }
    }

    /// One of the numbers.
    subscript(part: Part) -> Double {
        get { self[keyPath: part.path] }
        set { self[keyPath: part.path] = newValue }
    }
}
