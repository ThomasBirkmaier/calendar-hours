import Foundation
import HoursCore

/// What the app was asked for when it was started, for tests, pictures and measurements.
///
/// Only a debug build allows it.
struct StartOptions {
    /// The day around which invented calendars lie, or nil for the calendars of the device.
    let inventedDay: Day?
    /// Whether the movements of the strip are measured.
    let measures: Bool

    /// Reads the options from the arguments of the start.
    ///
    /// - Parameters:
    ///   - arguments: Returns the value of an argument: `invented` is a day such as `2027-01-13`,
    ///     and `measure` is `YES` or missing.
    ///   - isAllowed: Whether the build takes any.
    init(_ arguments: (String) -> String?, isAllowed: Bool) {
        inventedDay = isAllowed ? arguments("invented").flatMap(Self.day) : nil
        measures = isAllowed && arguments("measure") == "YES"
    }

    /// Returns the day that a text such as `2027-01-13` names.
    private static func day(_ text: String) -> Day? {
        let start = try? Date(text, strategy: .iso8601.year().month().day())
        return start.map { DayClock(timeZone: .gmt).day(of: $0) }
    }
}
