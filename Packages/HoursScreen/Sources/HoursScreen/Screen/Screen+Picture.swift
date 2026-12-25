public import Foundation

extension Screen {
    private typealias Ways = Design.Journey

    /// Takes over a picture of the strip that a reading has brought.
    ///
    /// The longest of all weeks fills the height. A reading knows only the years around the period
    /// on show, so another one can bring a longer week or miss the longest one. All columns then go
    /// to their new heights evenly, and so does each week that has changed.
    ///
    /// The first picture stands there at once, and the strip glides into the present week. Only
    /// behind the settings, which are open at the first start, the columns grow from their line.
    public mutating func fit(_ picture: StripPicture, at moment: Date) {
        let isFirst = hours == nil
        hours = picture.mostHours
        calendars = picture.calendars.sizes
        if isFirst { motion.hold(.hours, at: picture.mostHours) }
        if !picture.past.isEmpty, !isFirst || place.isInSettings { setOut(at: moment) }
        if isFirst { glideIn(at: moment) }
        if let arrival = arrival(after: moment) {
            renew(at: arrival, after: moment)
        } else {
            settle(at: moment)
        }
    }

    /// Puts the columns at the beginning of a new way.
    ///
    /// What the figures already tell of goes on to its end, also when the newest change waits.
    private mutating func setOut(at moment: Date) {
        if motion.pose(at: moment).renewal > 0 { motion.pass(.renewal, to: .lastRenewal) }
        motion.hold(.renewal, at: 0)
    }

    /// Lets the strip come from the week before, while all figures already tell of the present one.
    private mutating func glideIn(at moment: Date) {
        let isAtRest = place == Place(today: today, countsDaysOnSite: place.countsDaysOnSite)
        guard isAtRest, held.isEmpty, !reducesMotion else { return }
        let week = motion.goal(of: .week)
        motion.hold(.week, at: week - Ways.startWeeks)
        motion.send(.week, to: week, by: Spring(duration: Ways.start, bounce: 0), at: moment)
        motion.hold(.filling, at: 0)
        motion.release(.filling, to: 1, speed: Ways.fillingSpeed, at: moment)
        journey = .home
    }
}
