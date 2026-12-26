import HoursCore

extension CalendarUse {
    /// Returns those of some calendars that the settings offer to leave out or to show again: each
    /// one without a role that holds a timed event in one of its three years, and each one that is
    /// left out.
    ///
    /// A calendar with nothing but all-day events never shows hours, so there is nothing to leave
    /// out.
    func offered(
        among calendars: [DeviceCalendar],
        in assignment: CalendarAssignment,
    ) -> [DeviceCalendar] {
        calendars.filter { calendar in
            assignment.leftOut.contains(calendar.id)
                || self.calendars.contains(calendar.id) && assignment.roles[calendar.id] == nil
        }
    }

    /// Returns what speaks for a calendar among the other ones, such as “373.8 h” or “none this
    /// year”.
    ///
    /// They are its hours in this year, which the opened year shows. Only VoiceOver says of which
    /// time they are.
    func words(for calendar: CalendarID, _ formats: Formats) -> SpokenText {
        guard let hours = hours[calendar] else { return SpokenText(Wording.noneThisYear) }
        let number = formats.hours.hours(hours)
        return SpokenText(
            text: Wording.Targets.hours(number),
            spoken: Wording.thisYear(formats.spoken(hours: number)),
        )
    }
}
