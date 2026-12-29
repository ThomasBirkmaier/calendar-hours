import XCTest

/// Scratch: what the taps do, which the script films.
extension WidgetLookTests {
    /// How long something takes, in seconds.
    private enum Seconds {
        /// Before the first tap.
        static let rest = 3.0
        /// A change of the widget in slow motion.
        static let slowly = 9.0
        /// How long the system may take to start the app or to end it.
        static let app = 30.0
        /// How long a chosen week stays on the glass, and how much later it may go.
        static let choice = 300.0
        static let late = 60.0
        /// Shortly before that.
        static let nearlyAll = 280.0
    }

    private static let slowWeeks = [1, 0, WidgetLookWeeks.rows, 0]

    /// Each week of the list comes onto the glass and goes again, and four taps go further back.
    func testTaps() {
        let home = startFilm()
        for week in 1...WidgetLookWeeks.rows {
            read(week, from: 0, in: home)
            read(0, from: week, in: home)
        }
        for week in 1...WidgetLookWeeks.rows { read(week, from: week - 1, in: home) }
        read(0, from: WidgetLookWeeks.rows, in: home)
        XCTAssertEqual(home.findWidget()?.list, WidgetLookWeeks.list(below: 0))
    }

    /// Some weeks come onto the glass while the system moves everything slowly.
    func testSlow() { XCTAssertTrue(tapSlowly()) }

    /// The same on a Home Screen that is clear.
    func testSlowClear() { XCTAssertTrue(tapSlowly()) }

    private func tapSlowly() -> Bool {
        let home = startFilm()
        var last = 0
        for week in Self.slowWeeks {
            let row = week == 0 ? WidgetLookWeeks.rows - 1 : week - last - 1
            guard let before = home.findWidget() else { return false }
            home.touch(before.middle(ofRow: row), "row \(row), from week \(last) to week \(week)")
            home.rest(for: Seconds.slowly)
            last = week
        }
        return true
    }

    /// Two taps, one soon after the other, lead to an earlier week and leave the widget whole.
    func testQuickTaps() throws {
        let home = startFilm()
        let widget = try XCTUnwrap(home.findWidget(reading: 0))
        let (first, second) = (widget.middle(ofRow: 0), widget.middle(ofRow: 1))
        home.touch(first, "row 0, quick")
        home.tap(second, "row 1, quick")
        expectEarlierWeek(in: home)
        home.touchTwice(first, "row 0")
        expectEarlierWeek(in: home)
    }

    /// The taps need no app, and one on the glass opens it.
    func testWithoutApp() throws {
        let home = WidgetLookHome()
        WidgetLookFlash.run(home.notes)
        let app = InventedApp(on: "2026-10-14").app
        app.terminate()
        XCTAssertTrue(app.wait(for: .notRunning, timeout: Seconds.app))
        goToWidget(home)
        read(1, from: 0, in: home)
        home.notes.say("state of the app after the tap: \(app.state.rawValue)")
        XCTAssertNotEqual(app.state, .runningForeground)
        read(0, from: 1, in: home)
        let widget = try XCTUnwrap(home.findWidget(reading: 0))
        home.tap(widget.middleOfGlass, "the glass")
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: Seconds.app))
        home.rest()
        home.notes.keepPicture("opened", of: nil)
        home.goHome()
    }

    /// After five minutes, the present week stands on the glass again by itself.
    func testChoiceEnds() {
        let home = startFilm()
        let start = Date.now
        read(1, from: 0, in: home)
        home.rest(for: max(0, Seconds.nearlyAll + start.timeIntervalSinceNow))
        XCTAssertEqual(home.findWidget(reading: 1)?.week, WidgetLookWeeks.name(back: 1))
        let patience = Seconds.choice + Seconds.late + start.timeIntervalSinceNow
        let widget = home.findWidget(reading: 0, within: patience)
        home.notes.say("the choice has ended after at most \(-start.timeIntervalSinceNow) s")
        home.keepPictures("choice-ended")
        XCTAssertEqual(widget?.list, WidgetLookWeeks.list(below: 0))
    }

    /// Brings a week onto the glass with a tap, and expects it and the list below it.
    ///
    /// - Parameters:
    ///   - week: The week, counted back from the present one, which is 0.
    ///   - last: The week that is on the glass so far.
    ///   - home: The Home Screen.
    func read(_ week: Int, from last: Int, in home: WidgetLookHome) {
        let row = week == 0 ? WidgetLookWeeks.rows - 1 : week - last - 1
        guard let before = home.findWidget() else {
            XCTFail("the widget is not there")
            return
        }
        home.tap(before.middle(ofRow: row), "row \(row), from week \(last) back to week \(week)")
        let after = home.findWidget(reading: week)
        XCTAssertEqual(after?.week, WidgetLookWeeks.name(back: week))
        XCTAssertEqual(after?.list, WidgetLookWeeks.list(below: week))
    }

    /// Expects an earlier week on the glass with a whole list below it, and goes back to now.
    private func expectEarlierWeek(in home: WidgetLookHome) {
        let read = home.findWidget()
        home.notes.say("on the glass: \(read?.glass ?? "no widget")")
        XCTAssertNotNil(read)
        XCTAssertNotEqual(read?.week, WidgetLookWeeks.name(back: 0))
        XCTAssertEqual(read?.list.count, WidgetLookWeeks.rows)
        XCTAssertEqual(read?.list.last, WidgetLookWeeks.now)
        guard let read else { return }
        XCTAssertEqual(home.goBackToNow(from: read)?.list, WidgetLookWeeks.list(below: 0))
    }

    /// Gives the film its marks and goes to the widget with the present week.
    private func startFilm() -> WidgetLookHome {
        let home = WidgetLookHome()
        WidgetLookFlash.run(home.notes)
        goToWidget(home)
        return home
    }

    /// Goes to the widget with the present week, and lets it rest before the first tap.
    private func goToWidget(_ home: WidgetLookHome) {
        let widget = home.startWithNow()
        XCTAssertNotNil(widget)
        home.notes.keepPlace(of: widget)
        home.rest(for: Seconds.rest)
    }
}
