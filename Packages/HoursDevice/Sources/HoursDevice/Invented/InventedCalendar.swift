import HoursCore

/// The calendars of the invented source.
enum InventedCalendar: String, CaseIterable {
    case work = "Work"
    case vacation = "Vacation"
    case holidays = "Holidays"
    case training = "Training"
    case study = "Study"
    case choir = "Choir"
    case garden = "Garden"

    /// The name of the calendar and of its account.
    var description: CalendarDescription {
        CalendarDescription(title: rawValue, account: "Calendar")
    }

    /// The calendar as the device lists it.
    var onDevice: DeviceCalendar {
        DeviceCalendar(id: CalendarID(rawValue), description: description)
    }
}
