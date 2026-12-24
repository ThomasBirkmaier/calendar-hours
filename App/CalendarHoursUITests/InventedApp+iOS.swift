import XCUIAutomation

extension InventedApp {
    /// How far two fingers spread until the strip frames another period.
    enum Pinch: Double {
        case fromWeekToYear = 0.15
        case fromWeekToMonth = 0.65
        case fromYearToWeek = 9
    }

    /// Lets two fingers zoom the strip.
    func pinch(_ way: Pinch) {
        // XCTest asks for a speed below 0 when the fingers come together.
        strip.pinch(withScale: way.rawValue, velocity: way.rawValue < 1 ? -1 : 1)
    }

    /// Goes to the home screen and comes back.
    func leaveAndComeBack() {
        XCUIDevice.shared.press(.home)
        _ = app.wait(for: .runningBackground, timeout: Self.patience)
        app.activate()
    }
}
