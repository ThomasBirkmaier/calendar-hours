import HoursCore
import HoursScreen

/// Keeps the picture of the weeks around the cursor.
///
/// All weeks of a reading together take as long as a frame. So only those are made that can be seen
/// soon, and each of them once.
@MainActor
final class WeekStore {
    /// How many weeks are made ahead on both sides.
    private static let reach = 6

    private let formats: Formats
    private var facts: Facts
    private var strip: StripPicture
    private var times: [Int: WeekTimes] = [:]
    /// The newest picture and the weeks that it has.
    private var newest: (picture: WeekPicture, weeks: ClosedRange<Int>)?

    /// Creates the store for a reading.
    ///
    /// - Parameters:
    ///   - facts: What is known of the calendars.
    ///   - strip: The strip with the same weeks.
    ///   - formats: How the device writes times of day.
    init(_ facts: Facts, above strip: StripPicture, formats: Formats) {
        self.facts = facts
        self.strip = strip
        self.formats = formats
    }

    /// Takes over a new reading and the strip that is made of it.
    func renew(_ facts: Facts, above strip: StripPicture) {
        self.facts = facts
        self.strip = strip
        times = [:]
        newest = nil
    }

    /// Returns a picture that has the week under the cursor and the one after it.
    func picture(at week: Double) -> WeekPicture {
        let number = Int(week.rounded(.down))
        let seen = number...(number + 1)
        if let newest, newest.weeks.contains(seen) { return newest.picture }
        let weeks = (seen.lowerBound - Self.reach)...(seen.upperBound + Self.reach)
        for missing in weeks where times[missing] == nil {
            times[missing] = WeekTimes(Weeks.week(missing), facts, formats)
        }
        let picture = WeekPicture(times, above: strip, formats: formats)
        newest = (picture, weeks)
        return picture
    }

    deinit {
        // Nothing has to be given back.
    }
}
