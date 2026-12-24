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

    static func week(_ number: String) -> String { "Week \(number)" }
}

extension Month {
    private static let shortLength = 3

    /// The name, such as “October”.
    var name: String { Wording.months[numberInYear - 1] }
    /// The name in three letters, such as “Oct”.
    var shortName: String { String(name.prefix(Self.shortLength)) }
}
