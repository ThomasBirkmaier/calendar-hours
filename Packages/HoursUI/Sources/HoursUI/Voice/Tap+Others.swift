import HoursScreen

extension Tap {
    /// Whether it opens or closes an other calendar, or the list of them.
    var isOfOthers: Bool {
        switch self {
        case .step(.tap(.other)), .step(.tap(.others)): true
        default: false
        }
    }
}
