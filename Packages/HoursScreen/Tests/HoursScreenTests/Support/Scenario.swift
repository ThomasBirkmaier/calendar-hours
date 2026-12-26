import Foundation
import HoursCore

@testable import HoursScreen

/// Calendars with invented events, what the person has set and the moment at which both are read.
///
/// It is Wednesday, 14 October 2026, and each role has its calendar. A calendar has its title as
/// its identifier. Behind an “@” its account can follow, as in “Calendar@Home”, and behind another
/// one whatever tells it from a twin.
struct Scenario {
    static let work = "Office"
    static let vacation = "Vacation"
    static let holidays = "Holidays"
    static let commute = "Commute"

    var today = Day(14, 10, 2_026)
    var clock = DayClock(timeZone: .current)
    var access = CalendarAccess.granted
    /// The titles of the calendars on the device.
    var calendars = [work, vacation, holidays, commute]
    var events: [CalendarEvent] = []
    var settings = SettingsDocument()
    /// What the app remembers beside the settings.
    var memory = SettingsMemory()

    /// Noon of today.
    var time: Date { clock.start(of: today) + 43_200 }
    var moment: Moment { Moment(at: time, clock: clock, access: access) }
    /// What the app knows after a look at the calendars at this moment.
    var facts: Facts { Facts(reading, by: settings, at: moment, use: use) }
    /// What the app knows before the first look.
    var unread: Facts { Facts(nil, by: settings, at: moment) }

    /// The calendars as the device holds them.
    var store: InventedStore {
        let devices = calendars.map { title in
            DeviceCalendar(id: CalendarID(title), description: Self.description(of: title))
        }
        return InventedStore(access: access, calendars: devices, events: events)
    }

    init() {
        assign(.work, to: Self.work)
        assign(.vacation, to: Self.vacation)
        assign(.holidays, to: Self.holidays)
        assign(.commute, to: Self.commute)
        select("Sick", in: .sickness)
    }

    private static func description(of calendar: String) -> CalendarDescription {
        let parts = calendar.split(separator: "@").map(String.init)
        return CalendarDescription(
            title: parts.first ?? "",
            account: parts.dropFirst().first ?? "Cloud",
        )
    }

    /// Gives a calendar a role, or takes its role away.
    mutating func assign(_ role: CalendarRole?, to calendar: String) {
        settings.assign(role, to: Self.description(of: calendar), at: start)
    }

    /// Leaves a calendar out, or shows it again.
    mutating func leaveOut(_ calendar: String, _ isLeftOut: Bool = true) {
        let devices = store.calendars
        let assignment = CalendarAssignment(settings, calendars: devices)
        for device in devices where device.id == CalendarID(calendar) {
            settings.leaveOut(device, isLeftOut, in: assignment, at: start)
        }
    }

    /// Selects a title for a list, or clears its selection.
    mutating func select(_ title: String, in list: TitleList, isSelected: Bool = true) {
        settings.select(EventTitle(title), in: list, isSelected: isSelected, at: start)
    }

    /// Sets a weekly target in hours and minutes, by default for the whole year.
    mutating func setTarget(
        _ hours: Int,
        _ minutes: Int = 0,
        from month: Month = Month(1, of: 2_026),
    ) throws {
        try settings.setTarget(.hours(hours) + .seconds(minutes * 60), from: month, at: start)
    }
}
