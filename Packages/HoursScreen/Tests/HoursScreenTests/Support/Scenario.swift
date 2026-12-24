import Foundation
import HoursCore

@testable import HoursScreen

/// Calendars with invented events, what the person has set and the moment at which both are read.
///
/// It is Wednesday, 14 October 2026, and each role has its calendar. A calendar has its title as
/// its identifier.
struct Scenario {
    /// The calendars as the device holds them.
    private struct Store: CalendarStore {
        let access: CalendarAccess
        let calendars: [DeviceCalendar]
        let events: [CalendarEvent]

        func events(in interval: DateInterval, clock: DayClock) -> [CalendarEvent] {
            events.filter { event in
                switch event.time {
                case .timed(let time): time.intersects(interval)
                case .allDay(let days): clock.interval(of: days).intersects(interval)
                }
            }
        }
    }

    static let work = "Office"
    static let vacation = "Vacation"
    static let holidays = "Holidays"

    var today = Day(14, 10, 2_026)
    var clock = DayClock(timeZone: .current)
    var access = CalendarAccess.granted
    /// The titles of the calendars on the device.
    var calendars = [work, vacation, holidays]
    var events: [CalendarEvent] = []
    var settings = SettingsDocument()
    /// Whether the device has kept the last change of a setting.
    var isStored = true
    /// What the person has answered at the first start before the confirmation.
    var answers: [SettingsChange] = []

    /// Noon of today.
    var time: Date { clock.start(of: today) + 43_200 }
    var moment: Moment { Moment(at: time, clock: clock, access: access) }
    /// What the app knows after a look at the calendars at this moment.
    var facts: Facts { Facts(reading, at: moment) }

    /// The reading of a look at the calendars, which covers at least the year of today.
    var reading: Reading {
        let devices = calendars.map { title in
            DeviceCalendar(id: CalendarID(title), description: Self.description(of: title))
        }
        let snapshot = Snapshot(
            of: Period(.week, containing: today).daysToRead(today: today),
            clock: clock,
            at: time,
            in: Store(access: access, calendars: devices, events: events),
        )
        return Reading(snapshot, settings: settings)
    }

    init() {
        assign(.work, to: Self.work)
        assign(.vacation, to: Self.vacation)
        assign(.holidays, to: Self.holidays)
        select("Commute", in: .commute)
        select("Sick", in: .sickness)
    }

    private static func description(of calendar: String) -> CalendarDescription {
        CalendarDescription(title: calendar, account: "Cloud")
    }

    /// Gives a calendar a role, or takes its role away.
    mutating func assign(_ role: CalendarRole?, to calendar: String) {
        settings.assign(role, to: Self.description(of: calendar), at: .now)
    }

    /// Selects a title for a list, or clears its selection.
    mutating func select(_ title: String, in list: TitleList, isSelected: Bool = true) {
        settings.select(EventTitle(title), in: list, isSelected: isSelected, at: .now)
    }

    /// Sets a weekly target in hours and minutes, by default for the whole year.
    mutating func setTarget(
        _ hours: Int,
        _ minutes: Int = 0,
        from month: Month = Month(1, of: 2_026),
    ) throws {
        try settings.setTarget(.hours(hours) + .seconds(minutes * 60), from: month, at: .now)
    }
}
