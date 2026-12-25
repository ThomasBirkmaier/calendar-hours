import HoursScreen

extension Tap {
    /// The tap on the hours of the same period, or nil when this is none on days on site.
    var onHours: Self? {
        if case .step(.tap(.attendance(let unit))) = self { .step(.tap(.hours(unit))) } else { nil }
    }
}
