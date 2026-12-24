/// Describes a calendar so that another device of the user finds the same one.
///
/// The identifier of a calendar is not the same on each device, its title and its account are.
public struct CalendarDescription: Codable, Hashable, Sendable {
    /// The title of the calendar.
    public let title: String
    /// The title of the account that holds the calendar.
    public let account: String

    /// Creates a description.
    public init(title: String, account: String) {
        self.title = title
        self.account = account
    }
}
