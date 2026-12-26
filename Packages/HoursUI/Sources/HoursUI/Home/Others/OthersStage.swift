/// What stands in the row of the other calendars, and with what it has changed places.
enum OthersStage: Equatable {
    /// Their line, alone or above the titles of one of them.
    case line
    /// The list of all of them.
    case list
    /// Their line above the titles of one of them, which have taken the place of the list.
    case eventsAfterList
    /// The list again, which has taken the place of these titles.
    case listAfterEvents

    /// Whether the list of all of them is open.
    var isList: Bool { self == .list || self == .listAfterEvents }
    /// Whether the line comes and goes with the titles, because the list stands in its place when
    /// they are not there.
    var tiesLineToEvents: Bool { self == .eventsAfterList || self == .listAfterEvents }
}
