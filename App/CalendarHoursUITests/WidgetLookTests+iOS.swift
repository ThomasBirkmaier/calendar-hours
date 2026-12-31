import XCTest

/// Scratch: puts the widget of seven weeks onto the Home Screen and looks at it there.
///
/// The script `tools/widget-home.sh` runs one test after the other on the same iPhone.
@MainActor
final class WidgetLookTests: XCTestCase {
    /// How long a new widget may take until it shows its figures, in seconds.
    private static let firstLook = 60.0

    /// The widget can be put onto the Home Screen, where it shows the present week.
    ///
    /// Without the place that it writes down, the script leaves out all other tests.
    func testAdd() {
        let home = WidgetLookHome()
        let app = InventedApp(on: "2026-10-14")
        XCTAssertTrue(app.frames("This week, 12 to 18 October"))
        home.goHome()
        // Before the first try, a silent box of its size is something else.
        if !home.notes.hasPlace, home.findWidget()?.columns.isEmpty ?? true {
            home.add(.calm, onPage: 1)
        }
        home.goToWidget()
        let widget = home.findWidget(reading: 0, within: Self.firstLook)
        home.keepAll("added")
        home.notes.keepPlace(of: widget)
        XCTAssertNotNil(widget)
        XCTAssertEqual(widget?.columns, WidgetLookWeeks.columns(reading: 0))
    }

    /// VoiceOver finds the figures, a button for each other week, the month and the year.
    func testLight() {
        let home = WidgetLookHome()
        let widget = home.startWithNow()
        home.keepAll("light")
        home.notes.say("the widget lies at \(String(describing: widget?.frame))")
        XCTAssertEqual(widget?.glass.hasPrefix(WidgetLookWeeks.nowOnGlass), true)
        XCTAssertEqual(widget?.columns, WidgetLookWeeks.columns(reading: 0))
        XCTAssertEqual(widget?.hasButtons, true)
        XCTAssertEqual(widget?.periods, WidgetLookWeeks.periods)
        compare("light", home)
    }

    /// Both weeks in the dark, which the script turns on before.
    func testDark() {
        let home = WidgetLookHome()
        XCTAssertNotNil(home.startWithNow())
        compare("dark", home)
    }

    /// Both weeks on a Home Screen that is clear.
    func testClear() {
        let home = WidgetLookHome()
        XCTAssertTrue(home.change(look: "Clear"))
        XCTAssertNotNil(home.startWithNow())
        compare("clear", home)
    }

    /// Both weeks on a Home Screen that is tinted.
    func testTinted() {
        let home = WidgetLookHome()
        XCTAssertTrue(home.change(look: "Tinted"))
        XCTAssertNotNil(home.startWithNow())
        compare("tinted", home)
    }

    /// The other large widget reads the week that is chosen here.
    ///
    /// It gets a page of its own, so that this one stays where it is for the last test.
    func testNeighbours() {
        let home = WidgetLookHome()
        let page = 2
        home.change(look: "Default")
        home.add(.large, onPage: page)
        XCTAssertNotNil(home.startWithNow())
        read(1, from: 0, in: home)
        home.turnPage()
        home.rest()
        home.keepAll("neighbours")
        home.goToWidget()
        read(0, from: 1, in: home)
    }

    /// Takes pictures of the present week and of the third one before it, which has a day off.
    private func compare(_ look: String, _ home: WidgetLookHome) {
        let back = 3
        home.keepPictures("\(look)-now")
        read(back, from: 0, in: home)
        home.keepPictures("\(look)-back")
        read(0, from: back, in: home)
    }

    deinit {
        // Nothing has to be given back.
    }
}
