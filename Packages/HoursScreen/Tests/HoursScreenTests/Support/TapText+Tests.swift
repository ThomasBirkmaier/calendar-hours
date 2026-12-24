@testable import HoursScreen

extension TapText {
    /// The step that a tap does, or nil when it does none.
    var step: Step? {
        if case .step(let step) = tap { step } else { nil }
    }

    /// The change that a tap makes, or nil when it makes none.
    var change: SettingsChange? {
        switch tap {
        case .change(let change), .start(let change): change
        default: nil
        }
    }
}
