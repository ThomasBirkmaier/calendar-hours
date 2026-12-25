import Foundation
import HoursCore

/// What the app was asked for when it was started, for tests, pictures and measurements.
struct StartOptions {
    /// The day around which invented calendars lie, or nil for the calendars of the device.
    ///
    /// Whoever asks for invented calendars never sees the real ones: without a day that can be read
    /// it is today.
    let inventedDay: Day?
    /// The access to the invented calendars.
    let access: CalendarAccess
    /// What is set for the invented calendars.
    let settings: InventedSettings
    /// Whether the movements of the strip are measured.
    let measures: Bool

    /// Reads the options from the arguments of the start.
    ///
    /// - Parameters:
    ///   - arguments: `-invented` with a day such as `2027-01-13`, `-access` with `undecided` or
    ///     `denied`, `-settings` with `empty` or `missing`, and `-measure YES`.
    ///   - permit: What `TakesStartOptions` in the `Info.plist` says. Only a debug build has `YES`
    ///     there, and every other one ignores all arguments.
    ///   - today: The day that it is.
    init(_ arguments: [String], permit: String?, today: Day) {
        let options = permit == "YES" ? arguments : []
        inventedDay =
            options.contains("-invented")
            ? Self.value(of: "-invented", in: options).flatMap(Self.day) ?? today : nil
        access =
            switch Self.value(of: "-access", in: options) {
            case "undecided": .undecided
            case "denied": .denied
            default: .granted
            }
        settings =
            Self.value(of: "-settings", in: options).flatMap(InventedSettings.init) ?? .complete
        measures = Self.value(of: "-measure", in: options) == "YES"
    }

    /// Returns the argument that follows a name.
    private static func value(of name: String, in arguments: [String]) -> String? {
        zip(arguments, arguments.dropFirst()).first { $0.0 == name }?.1
    }

    /// Returns the day that a text such as `2027-01-13` names.
    private static func day(_ text: String) -> Day? {
        let style = Date.ISO8601FormatStyle.iso8601.year().month().day()
        // It takes the 30th of February for a day of March.
        guard let start = try? Date(text, strategy: style), start.formatted(style) == text
        else { return nil }
        return DayClock(timeZone: .gmt).day(of: start)
    }
}
