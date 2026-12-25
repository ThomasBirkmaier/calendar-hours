import CoreGraphics
import HoursCore

/// The calendars of the invented source.
enum InventedCalendar: String, CaseIterable {
    case work = "Work"
    case vacation = "Vacation"
    case holidays = "Holidays"
    case commute = "Commute"
    case training = "Training"
    case study = "Study"
    case choir = "Choir"
    case garden = "Garden"

    /// How much red, green or blue the colours have.
    private static let (dark, half, bright) = (0.1, 0.55, 0.95)

    /// The name of the calendar and of its account.
    var description: CalendarDescription {
        CalendarDescription(title: rawValue, account: "Calendar")
    }

    /// The calendar as the device lists it.
    var onDevice: DeviceCalendar {
        DeviceCalendar(id: CalendarID(rawValue), description: description)
    }

    /// The colour of the calendar.
    var color: CGColor {
        let (red, green, blue) =
            switch self {
            case .work: (Self.dark, Self.half, Self.bright)
            case .vacation: (Self.half, Self.bright, Self.dark)
            case .holidays: (Self.bright, Self.half, Self.bright)
            case .commute: (Self.dark, Self.half, Self.half)
            case .training: (Self.bright, Self.half, Self.dark)
            case .study: (Self.half, Self.dark, Self.bright)
            case .choir: (Self.bright, Self.dark, Self.half)
            case .garden: (Self.dark, Self.bright, Self.half)
            }
        return CGColor(srgbRed: red, green: green, blue: blue, alpha: 1)
    }
}
