import HoursScreen

extension Tap {
    /// Whether it opens or closes an other calendar, or the list of them.
    var isOfOthers: Bool {
        if case .step(.tap(let open)) = self { open.isOfOthers } else { false }
    }
}
