@testable import HoursScreen

extension Mark {
    /// Creates a mark that is seen completely.
    init(_ form: Form, _ tone: Tone) {
        self.init(form: form, tone: tone, opacity: 1)
    }
}
