import Foundation
import XCUIAutomation

/// Scratch: the Home Screen, and what a finger does there.
@MainActor
struct WidgetLookHome {
    /// How long something takes, in seconds.
    private enum Seconds {
        static let step = 0.5
        static let usual = 1.5
        /// Until a widget rests after a tap, and until a look at it is given up.
        static let tap = 3.0
        static let look = 10.0
        /// Until the widget is there again after the app was installed anew, as before each test.
        static let start = 20.0
    }

    /// So often the button leads from any place to the first page.
    private static let presses = 2

    /// The app and its widget are on one of so many pages.
    static let pages = 3

    /// The name of the app and of its icon.
    static let app = "Calendar Hours"

    /// The process that shows the Home Screen.
    let screen = XCUIApplication(bundleIdentifier: "com.apple.springboard")
    /// Where everything is written down.
    let notes = WidgetLookNotes()

    /// Waits as long as most things take.
    func rest() { rest(for: Seconds.usual) }

    /// Waits so many seconds.
    func rest(for seconds: Double) {
        let end = Date.now + seconds
        while Date.now < end { RunLoop.current.run(until: end) }
    }

    /// Leaves whatever is open and goes to the first page of the Home Screen.
    func goHome() {
        for _ in 1...Self.presses {
            XCUIDevice.shared.press(.home)
            rest()
        }
        closeQuestion()
    }

    /// Returns the large widget as it is now, or nil when it is not on the screen.
    func findWidget() -> WidgetLookWidget? {
        do {
            let all = try screen.snapshot()
            var open: [any XCUIElementSnapshot] = [all]
            var parts: [WidgetLookPart] = []
            while let next = open.popLast() {
                parts.append(WidgetLookPart(next))
                open += next.children
            }
            return WidgetLookWidget(parts, onScreen: all.frame.width)
        } catch {
            notes.say("the screen does not tell what is on it: \(error)")
            return nil
        }
    }

    /// Returns the widget once a week is on its glass, or as it is after some time.
    ///
    /// The week is counted back from the present one, which is 0.
    func findWidget(reading week: Int) -> WidgetLookWidget? {
        findWidget(reading: week, within: Seconds.look)
    }

    /// Returns the widget once a week is on its glass, or as it is after so many seconds.
    func findWidget(reading week: Int, within seconds: Double) -> WidgetLookWidget? {
        let name = WidgetLookWeeks.name(back: week)
        return findWidget(within: seconds) { $0.week == name }
    }

    /// Goes to the page with the widget, which is the first one unless only the icon of the app
    /// could be enlarged.
    ///
    /// - Returns: Whether the widget is there.
    @discardableResult
    func goToWidget() -> Bool {
        goHome()
        if findWidget(within: Seconds.look, until: { _ in true }) != nil { return true }
        for _ in 1..<Self.pages {
            turnPage()
            if findWidget() != nil { return true }
        }
        return false
    }

    /// Taps a place on the screen and waits until the widget rests.
    func tap(_ point: CGPoint, _ name: String) {
        touch(point, name)
        rest(for: Seconds.tap)
    }

    /// Taps a place on the screen, and writes down when.
    func touch(_ point: CGPoint, _ name: String) {
        let place = place(at: point)
        notes.say("tap on \(name)")
        place.tap()
        notes.say("tapped on \(name)")
    }

    /// Taps a place on the screen twice, as fast as a finger can.
    func touchTwice(_ point: CGPoint, _ name: String) {
        let place = place(at: point)
        notes.say("tap on \(name), twice")
        place.doubleTap()
        notes.say("tapped on \(name), twice")
        rest(for: Seconds.tap)
    }

    /// Goes to the widget, and leads it back to the present week if another one is on its glass.
    ///
    /// - Returns: The widget, or nil when it is not there.
    func startWithNow() -> WidgetLookWidget? {
        goToWidget()
        let found = findWidget(within: Seconds.start) { !$0.week.isEmpty }
        // While it says nothing, nobody knows which week the last row holds.
        guard let widget = found, !widget.week.isEmpty else { return found }
        guard widget.week != WidgetLookWeeks.name(back: 0) else { return widget }
        return goBackToNow(from: widget)
    }

    /// Taps the last row of the list, which holds the present week while another one is read.
    func goBackToNow(from widget: WidgetLookWidget) -> WidgetLookWidget? {
        tap(widget.middle(ofRow: WidgetLookWeeks.rows - 1), "Now")
        return findWidget(reading: 0)
    }

    /// Keeps a picture of the screen and one of the widget alone.
    func keepPictures(_ name: String) {
        notes.keepPicture(name, of: nil)
        if let widget = findWidget() { notes.keepPicture("\(name)-widget", of: widget.frame) }
    }

    /// Keeps a picture of the screen, and everything that is on it as a text.
    func keepAll(_ name: String) {
        notes.keepPicture(name, of: nil)
        notes.add(screen.debugDescription, to: "tree-\(name).txt")
    }

    /// Returns the widget once it is as expected, or as it is after so many seconds.
    private func findWidget(
        within seconds: Double,
        until isRight: (WidgetLookWidget) -> Bool,
    ) -> WidgetLookWidget? {
        let end = Date.now + seconds
        var found = findWidget()
        while !(found.map(isRight) ?? false), Date.now < end {
            rest(for: Seconds.step)
            found = findWidget()
        }
        notes.say("on the glass: \(found?.glass ?? "no widget")")
        return found
    }

    private func place(at point: CGPoint) -> XCUICoordinate {
        screen.coordinate(withNormalizedOffset: .zero)
            .withOffset(CGVector(dx: point.x, dy: point.y))
    }
}
