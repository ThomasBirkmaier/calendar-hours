/// The order in which VoiceOver goes over the parts of the screen, the highest number first.
///
/// The figures above the strip have 0, up to the calendar whose events are open.
enum VoiceOrder {
    static let sentences = 1.0
    static let events = -0.25
    static let behindEvents = -0.5
    static let strip = -1.0
    static let today = -2.0
    static let rules = -3.0
    static let settings = -4.0
}
