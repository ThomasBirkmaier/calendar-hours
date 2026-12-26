import HoursCore

extension OpenState {
    /// The length of the period whose hours the other calendars show, or nil while something else
    /// has their place.
    ///
    /// This is a rate or the settings, and where the days of the week do not always stand also
    /// the open week.
    var unitOfOthers: Period.Unit? {
        guard daysStand, let open else { return Self.unitOfOthers(inColumnWith: open) }
        return switch open {
        case .attendance, .remaining, .settings: nil
        case .hours(let unit), .work(let unit), .others(let unit), .other(_, let unit): unit
        }
    }

    /// What is open while something else covers the calendars, so that nothing about them changes
    /// as they fade.
    ///
    /// Where the days of the week always stand, only a rate covers them, and it tells of the same
    /// period. In the column it is what lies below the settings.
    var covered: Place.Open? { daysStand ? open : below }

    /// The length of the period whose hours the covered calendars show, or nil for none.
    var unitOfCoveredOthers: Period.Unit? {
        daysStand ? covered?.unit : Self.unitOfOthers(inColumnWith: covered)
    }

    /// The length of the period of the days behind an open rate, or nil while none is open.
    var unitOfRate: Period.Unit? {
        switch open {
        case .attendance(let unit): unit
        case .remaining: .month
        default: nil
        }
    }

    /// The length of the period in which a menu opens one of them.
    var unitOfMenu: Period.Unit { open?.unit ?? .week }

    /// What is open on a page of its own or on the strip, or nil.
    var openOnPage: Place.Open? { daysStand && open?.calendar != nil ? nil : open }

    private static func unitOfOthers(inColumnWith open: Place.Open?) -> Period.Unit? {
        switch open {
        case .hours(.week), .attendance, .settings: nil
        case .hours(let unit), .work(let unit), .others(let unit), .other(_, let unit): unit
        case .remaining, nil: .week
        }
    }
}
