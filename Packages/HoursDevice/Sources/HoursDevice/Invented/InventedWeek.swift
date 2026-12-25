import HoursCore

/// What the days of an invented week are like, which depends only on how far it is from this week.
///
/// The weeks tell of a year with days on site and at home, vacation and some sick days. This week
/// is the 42nd of them, and the next three are planned. Before the first one the year starts anew.
struct InventedWeek {
    /// What a working day is like.
    enum Kind: Character {
        case home = "h"
        case site = "s"
        case vacation = "v"
        case sick = "i"
    }

    /// The year, with a letter for each week and a dot where nothing is planned.
    private static let year: [Weekday: [Character]] = [
        .monday: Array("hhhhhhhhvhhhhshhhhhhshvshshhshshvvvsshhhhhhhh.......v"),
        .tuesday: Array("ssssshssvssisssshsssssvssssshsssvvvsssissssss.......v"),
        .wednesday: Array("ssssssssvssissssssssssvsssssssssvvvssssssssss.......v"),
        .thursday: Array("shhsssssvsssssshshsshsvhhhshhsshvvvhshsshssss.......v"),
        .friday: Array("hhhhhhhhvhhhhhhhhhhhhhvhhhhhhhhhvvvhhhhhhhhvh.......v"),
    ]
    /// How many weeks of it lie before this one, and how many have work in them.
    private static let (past, worked) = (41, 45)
    private static let weeksBetweenEvenings = 2

    /// How many weeks it lies after this one, less than 0 for one that is over.
    let number: Int

    /// Whether somebody works in the evening now and then.
    var hasEvenings: Bool { number <= 0 && number.isMultiple(of: Self.weeksBetweenEvenings) }

    /// Whether something is planned in the week already.
    var isPlanned: Bool { number + Self.past < Self.worked }

    /// Returns what a day of the week is like, or nil when it is free or still open.
    func kind(of weekday: Weekday) -> Kind? {
        guard let kinds = Self.year[weekday] else { return nil }
        let place = number + Self.past
        let isBefore = place < 0
        // The rest of a division is negative for a place before the year.
        let index = isBefore ? (place % Self.worked + Self.worked) % Self.worked : place
        return kinds.indices.contains(index) ? Kind(rawValue: kinds[index]) : nil
    }
}
