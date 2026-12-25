/// What stands in the row of the other calendars, and with what it has changed places.
enum OthersStage: Equatable {
    /// Their line, alone or above the events of one of them.
    case line
    /// The list of all of them.
    case list
    /// Their line above the events of one of them, which have taken the place of the list.
    case eventsAfterList
}
