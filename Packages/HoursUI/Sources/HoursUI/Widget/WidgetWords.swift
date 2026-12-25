/// The words of the widgets that the pages of the package do not have yet.
enum WidgetWords {
    /// Behind the name of a month, and below its attendance rate in a round widget.
    static let onSite = "on site"
    /// Behind hours whose target stands elsewhere.
    static let hours = "h"

    /// How many letters the short name of a month has.
    private static let letters = 3

    /// Returns the target hours as a text of their own.
    static func target(_ hours: String) -> String { "Target \(hours)" }

    /// Returns the short name of a month, such as “Oct”.
    static func short(_ month: String) -> String { String(month.prefix(letters)) }
}
