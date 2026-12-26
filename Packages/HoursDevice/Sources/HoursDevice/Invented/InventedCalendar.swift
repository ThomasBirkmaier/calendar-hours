import CoreGraphics
import HoursCore

/// The calendars of the invented source.
enum InventedCalendar: String, CaseIterable {
    case office = "Office"
    case vacation = "Vacation"
    case holidays = "Holidays"
    case commute = "Commute"
    case training = "Training"
    case study = "Study"
    case family = "Family"
    case errands = "Errands"
    case choir = "Choir"

    /// How much red, green or blue the colours have.
    private static let (dark, half, bright) = (0.1, 0.55, 0.95)

    /// The name of the calendar and of its account.
    var description: CalendarDescription {
        CalendarDescription(title: rawValue, account: "Calendar")
    }

    /// The calendar as the device lists it.
    var onDevice: DeviceCalendar { onDevice(called: rawValue) }

    /// The colour of the calendar.
    var color: CGColor {
        let (red, green, blue) =
            switch self {
            case .office: (Self.dark, Self.half, Self.bright)
            case .vacation: (Self.half, Self.bright, Self.dark)
            case .holidays: (Self.dark, Self.bright, Self.half)
            case .commute: (Self.dark, Self.half, Self.half)
            case .training: (Self.bright, Self.half, Self.dark)
            case .study: (Self.half, Self.dark, Self.bright)
            case .family: (Self.half, Self.half, Self.dark)
            case .errands: (Self.half, Self.half, Self.half)
            case .choir: (Self.bright, Self.dark, Self.half)
            }
        return CGColor(srgbRed: red, green: green, blue: blue, alpha: 1)
    }

    /// Returns the calendar as a device lists it on which it has another name.
    func onDevice(called title: String) -> DeviceCalendar {
        DeviceCalendar(
            id: CalendarID(rawValue),
            description: CalendarDescription(title: title, account: description.account),
        )
    }
}
