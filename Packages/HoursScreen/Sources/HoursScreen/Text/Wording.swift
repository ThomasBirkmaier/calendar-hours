import HoursCore

/// The words of the app.
///
/// It speaks English whatever the language of the device.
enum Wording {
    static let thisWeek = "This week"
    static let months = [
        "January", "February", "March", "April", "May", "June", "July", "August", "September",
        "October", "November", "December",
    ]

    private static let shortLength = 3

    static func week(_ number: String) -> String { "Week \(number)" }
    static func short(_ month: String) -> String { String(month.prefix(shortLength)) }
}

extension Month {
    /// The name, such as “October”.
    var name: String { Wording.months[numberInYear - 1] }
    /// The name in three letters, such as “Oct”.
    var shortName: String { Wording.short(name) }
}
