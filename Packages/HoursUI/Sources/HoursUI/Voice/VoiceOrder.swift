/// The order in which VoiceOver goes over the parts of the screen, the highest number first.
///
/// The stops above the strip lie around 0: up to the calendar or the work whose titles are open
/// above it, and behind these titles below it.
enum VoiceOrder {
    static let sentences = 1.0
    static let events = 0.0
    static let strip = -1.0
    static let today = -2.0
    static let rules = -3.0
    static let settings = -4.0

    /// Returns the place of a stop among all others: between the sentences and the events, or
    /// between the events and the strip.
    static func priority(
        of stop: HomeMeasures.VoiceStop,
        in stops: [HomeMeasures.VoiceStop],
    ) -> Double {
        let last = stops.last?.order ?? stop.order
        // Neither 0 nor 1, where the neighbours stand.
        let part = Double(stop.order + 1) / Double(last + 1 + 1)
        return stop.isBehindEvents ? -part : 1 - part
    }
}
