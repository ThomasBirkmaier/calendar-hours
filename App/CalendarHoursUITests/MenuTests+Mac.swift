import XCTest

/// What the menu bar of a Mac offers, and what its keys do.
@MainActor
final class MenuTests: XCTestCase {
    private static let daysOnSite = "Days on Site"
    private static let work = "Work is in Office"
    private static let commute = "Commutes are in Commute"
    private static let daysOff =
        "Vacation, sick days and holidays off: less target, count as on site."

    /// Opens the menu with the commands for the figures and returns one of them.
    private func command(_ name: String, in app: InventedApp) -> XCUIElement {
        let menu = app.app.menuBars.menuBarItems["View"]
        XCTAssertTrue(menu.waitForExistence(timeout: InventedApp.patience))
        menu.click()
        XCTAssertTrue(menu.menuItems["Week"].waitForExistence(timeout: InventedApp.patience))
        return menu.menuItems[name]
    }

    /// Takes its role from the calendar with a name, whose question a word of the settings opens.
    private func release(_ calendar: String, by word: String, in app: InventedApp) {
        app.openSettings()
        XCTAssertTrue(app.offers(word))
        app.press(word)
        XCTAssertTrue(app.offers(anyNamed: "\(calendar), "))
        app.app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "\(calendar), "))
            .firstMatch
            .choose()
        XCTAssertTrue(app.app.buttons[word].waitForNonExistence(timeout: InventedApp.patience))
    }

    /// There is no way back to today while today is on show, but there is one from another week.
    func testNoWayToTodayFromTodaySR93d00e07a1faAKgb6m() {
        let app = InventedApp()
        XCTAssertTrue(app.frames("This week, 11 to 17 January"))
        let way = command("Go to Today", in: app)
        XCTAssertTrue(way.exists)
        XCTAssertFalse(way.isEnabled)
        app.app.typeKey(.escape, modifierFlags: [])
        app.go(.back)
        XCTAssertTrue(app.frames("Week 1, 4 to 10 January"))
        XCTAssertTrue(command("Go to Today", in: app).isEnabled)
    }

    /// Without a calendar for commutes no command names the days on site.
    func testNoDaysOnSiteSR93d00e07a1faAKs63j() {
        let app = InventedApp()
        release("Commute", by: Self.commute, in: app)
        app.closeSettings()
        XCTAssertFalse(command(Self.daysOnSite, in: app).exists)
    }

    /// As long as a calendar is missing there is no rate to open.
    func testMissingCalendarSR93d00e07a1faAKs91c() {
        let app = InventedApp(options: ["-settings", "missing"])
        XCTAssertTrue(app.frames("This week, 11 to 17 January"))
        let way = command(Self.daysOnSite, in: app)
        XCTAssertTrue(way.exists)
        XCTAssertFalse(way.isEnabled)
    }

    /// Without a calendar for work there is no rate either.
    func testNoWorkCalendarSR93d00e07a1faAKhbb7() {
        let app = InventedApp()
        release("Office", by: Self.work, in: app)
        app.closeSettings()
        let way = command(Self.daysOnSite, in: app)
        XCTAssertTrue(way.exists)
        XCTAssertFalse(way.isEnabled)
    }

    /// Without the access nothing that needs a figure can be chosen.
    func testNoAccessSR93d00e07a1faAKnskf() {
        let app = InventedApp(options: ["-access", "denied"])
        XCTAssertTrue(app.app.buttons["access"].waitForExistence(timeout: InventedApp.patience))
        let names = ["Week", "Month", "Year", "Go to Today"]
        for name in names {
            let way = command(name, in: app)
            XCTAssertTrue(way.exists, name)
            XCTAssertFalse(way.isEnabled, name)
            app.app.typeKey(.escape, modifierFlags: [])
        }
        let rate = command(Self.daysOnSite, in: app)
        XCTAssertFalse(rate.exists && rate.isEnabled)
        app.app.typeKey(.escape, modifierFlags: [])
        // The system lets a menu open that holds nothing to choose.
        let others = command("Other Calendars", in: app)
        XCTAssertTrue(others.exists)
        others.hover()
        let choices = others.menuItems.matching(NSPredicate(format: "enabled == true"))
        XCTAssertEqual(choices.count, 0)
        app.app.typeKey(.escape, modifierFlags: [])
        for name in ["Settings…", "How It Counts"] {
            let way = app.app.menuBars.menuItems[name]
            XCTAssertTrue(way.exists, name)
            XCTAssertFalse(way.isEnabled, name)
        }
    }

    /// The comma key opens the settings.
    func testCommaSR93d00e07a1faAKgyh4() {
        let app = InventedApp()
        XCTAssertTrue(app.frames("This week, 11 to 17 January"))
        app.app.typeKey(",", modifierFlags: .command)
        XCTAssertTrue(app.offers(Self.work))
    }

    /// The key for the rules opens them, and they say what counts as on site.
    func testRulesSR93d00e07a1faAKmr5d() {
        let app = InventedApp()
        XCTAssertTrue(app.frames("This week, 11 to 17 January"))
        app.app.typeKey("i", modifierFlags: .command)
        // Each rule is a text of its own there.
        let rule = app.app.staticTexts.matching(
            NSPredicate(format: "value == %@ OR label == %@", Self.daysOff, Self.daysOff)
        )
        XCTAssertTrue(rule.firstMatch.waitForExistence(timeout: InventedApp.patience))
    }

    /// The app ends with its only window.
    func testCloseEndsTheAppSR93575d72bf4eAKrrfh() {
        let app = InventedApp()
        XCTAssertTrue(app.frames("This week, 11 to 17 January"))
        app.app.typeKey("w", modifierFlags: .command)
        XCTAssertTrue(app.app.wait(for: .notRunning, timeout: InventedApp.patience))
    }

    deinit {
        // Nothing has to be given back.
    }
}
