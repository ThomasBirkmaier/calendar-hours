import Foundation
import XCUIAutomation

extension WidgetLookHome {
    /// Parts of the width and of the height of the screen or of a thing on it.
    private enum Part {
        static let middle = (0.5, 0.5)
        static let right = (0.85, 0.5)
        static let left = (0.15, 0.5)
        /// Below a large widget and above the dock.
        static let low = (0.5, 0.72)
    }

    /// How long a finger stays down, and how long a name is looked for, in seconds.
    private enum Touch {
        static let icon = 1.5
        static let page = 2.0
        static let search = 8.0
        static let step = 0.5
    }

    /// The buttons that say no to a question of the system.
    private static let refusals = ["Not Now", "Cancel", "Close", "Later"]

    /// Says no to a question of the system that lies over the Home Screen, such as the one for an
    /// account, which a simulator asks now and then.
    func closeQuestion() {
        let question = screen.alerts.firstMatch
        guard question.exists else { return }
        notes.say("a question: \(question.label)")
        keepAll("question")
        let refusal = Self.refusals.first { question.buttons[$0].exists }
        (refusal.map { question.buttons[$0] } ?? question.buttons.firstMatch).tap()
        rest()
    }

    /// Taps the thing with one of these names.
    ///
    /// - Returns: Whether there is such a thing.
    @discardableResult
    func choose(_ names: String...) -> Bool { choose(names, by: "==[c]") }

    /// Taps the first thing that has one of these texts somewhere in its name.
    ///
    /// - Returns: Whether there is such a thing.
    @discardableResult
    func choose(anyWith texts: String...) -> Bool { choose(texts, by: "CONTAINS[c]") }

    /// Turns to the page on the right.
    func turnPage() {
        place(Part.right, in: screen).flick(to: place(Part.left, in: screen))
        rest()
    }

    /// Lets the icons of a page be moved, as a long touch does, and opens the menu for that.
    ///
    /// The first page has the number 1.
    func openEditMenu(onPage page: Int) {
        goHome()
        for _ in 1..<page { turnPage() }
        place(Part.low, in: screen).press(forDuration: Touch.page)
        rest()
        if find("Edit", by: "==[c]") == nil {
            // The finger came down on an icon, which has a menu of its own.
            keepAll("edit")
            choose("Edit Home Screen")
        }
        choose("Edit")
    }

    /// Opens the menu of the icon of the app.
    ///
    /// - Returns: Whether the icon is there.
    func openIconMenu() -> Bool {
        goHome()
        let icon = screen.icons[Self.app].firstMatch
        guard icon.waitForExistence(timeout: InventedApp.patience) else {
            notes.say("the app has no icon")
            return false
        }
        for _ in 1..<Self.pages where !icon.isHittable { turnPage() }
        icon.press(forDuration: Touch.icon)
        rest()
        return true
    }

    private func choose(_ names: [String], by test: String) -> Bool {
        let end = Date.now + Touch.search
        repeat {
            for name in names {
                guard let found = find(name, by: test) else { continue }
                notes.say("choose \(name): “\(found.label)” at \(found.frame)")
                place(Part.middle, in: found).tap()
                rest()
                return true
            }
            rest(for: Touch.step)
        } while Date.now < end
        notes.say("nothing has the name \(names)")
        return false
    }

    /// Finds something by its name: what a finger can touch, or else what is at least in sight.
    private func find(_ name: String, by test: String) -> XCUIElement? {
        let isCalled = NSPredicate(format: "label \(test) %@ OR identifier \(test) %@", name, name)
        let every = screen.descendants(matching: .any).matching(isCalled)
        guard every.firstMatch.exists else { return nil }
        let kinds: [XCUIElement.ElementType] = [.button, .cell, .staticText, .icon, .any]
        for kind in kinds {
            let all = screen.descendants(matching: kind).matching(isCalled)
            let found = all.allElementsBoundByIndex.first(where: \.isHittable)
            if let found { return found }
        }
        // Another page can have something of the same name, which no finger reaches.
        return every.allElementsBoundByIndex.first { isInSight($0) }
    }

    private func isInSight(_ thing: XCUIElement) -> Bool {
        let box = thing.frame
        return !box.isEmpty && screen.frame.contains(CGPoint(x: box.midX, y: box.midY))
    }

    private func place(_ part: (Double, Double), in thing: XCUIElement) -> XCUICoordinate {
        thing.coordinate(withNormalizedOffset: CGVector(dx: part.0, dy: part.1))
    }
}
