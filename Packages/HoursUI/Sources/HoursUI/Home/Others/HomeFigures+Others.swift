import HoursScreen

extension HomeFigures {
    /// The other calendars that stand on the screen, also those that fade below something else.
    var seenOthers: OtherCalendars? { others ?? coveredOthers }
}
