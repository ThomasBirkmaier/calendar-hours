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
        case weekFramed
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
            case .weekFramed: \.weekFramed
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
