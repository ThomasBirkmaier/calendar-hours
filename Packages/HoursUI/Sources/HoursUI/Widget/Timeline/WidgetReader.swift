import Foundation
import HoursCore
import HoursDevice
import HoursScreen
import WidgetKit

/// Looks at the calendars for a widget, because the app may not have run for days.
struct WidgetReader: Sendable {
    /// The calendars.
    let source: any CalendarSource
    /// Returns the settings as they are now.
    let settings: @Sendable () -> SettingsDocument
    /// Returns the week that somebody has chosen last in the large widget, or nil without one.
    let choice: @Sendable () -> WeekChoice?
    /// Returns the time and the clock of the device.
    let now: @Sendable () -> (time: Date, clock: DayClock)
    /// How the device writes numbers, dates and times.
    let formats: Formats

    /// Returns what a widget shows until somebody has looked at the calendars: names and no figure.
    func placeholder(_ form: WidgetPage.Form) -> HoursEntry {
        let (time, clock) = now()
        let moment = Moment(at: time, clock: clock, access: source.access)
        let facts = Facts(nil, by: settings(), at: moment)
        return entries(form, of: schedule(form, at: time, clock), facts)[0]
    }

    /// Looks at the calendars and returns what a widget shows from now on.
    ///
    /// The entries reach into the next month, so the widget moves on to a new week even when the
    /// system does not let it look again.
    @concurrent
    func timeline(_ form: WidgetPage.Form) async -> Timeline<HoursEntry> {
        LookLog.note("reading start \(form)")
        defer { LookLog.note("reading end \(form)") }
        let (time, clock) = now()
        let schedule = schedule(form, at: time, clock)
        let choices = settings()
        let snapshot = await source.snapshot(of: [schedule.days], clock: clock)
        let facts = Facts(
            Reading(snapshot, settings: choices),
            by: choices,
            at: Moment(at: time, clock: clock, access: source.access),
        )
        return Timeline(
            entries: entries(form, of: schedule, facts),
            policy: .after(schedule.nextReading - InventedAfternoon.ahead),
        )
    }

    private func schedule(
        _ form: WidgetPage.Form,
        at time: Date,
        _ clock: DayClock,
    ) -> WidgetSchedule {
        let weeks = form.listedWeeks
        return WidgetSchedule(
            readingAt: time,
            clock: clock,
            listing: weeks,
            choice: weeks > 0 ? choice() : nil,
        )
    }

    /// Scratch: the system has to show the entries in the real time, not in the invented one.
    private func entries(
        _ form: WidgetPage.Form,
        of schedule: WidgetSchedule,
        _ facts: Facts,
    ) -> [HoursEntry] {
        schedule.entries.map { entry in
            HoursEntry(
                date: entry.date - InventedAfternoon.ahead,
                page: WidgetPage(form, at: entry, facts, formats),
            )
        }
    }
}
