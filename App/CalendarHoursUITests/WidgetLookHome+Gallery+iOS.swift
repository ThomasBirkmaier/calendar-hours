import XCUIAutomation

extension WidgetLookHome {
    /// A size of the widget with the hours, by its place in the gallery.
    enum Size: Int {
        case small = 1
        case medium
        case large
        case calm
    }

    /// Puts the widget onto a page of the Home Screen, through the gallery.
    ///
    /// Each step leaves a picture and a text, because every version of the system can have other
    /// names there.
    func add(_ size: Size, onPage page: Int) {
        openEditMenu(onPage: page)
        keepAll("add-\(size)-1-menu")
        choose(anyWith: "Add Widget")
        rest()
        keepAll("add-\(size)-2-gallery")
        let search = screen.searchFields.firstMatch
        if search.waitForExistence(timeout: InventedApp.patience) {
            search.tap()
            rest()
            search.typeText(Self.app)
            rest()
        } else {
            notes.say("the gallery has no search")
        }
        keepAll("add-\(size)-3-search")
        if !choose(Self.app) { choose(anyWith: Self.app) }
        rest()
        for _ in 1..<size.rawValue { turnPage() }
        keepAll("add-\(size)-4-size")
        choose(anyWith: "Add Widget")
        rest()
        keepAll("add-\(size)-5-added")
        goHome()
    }

    /// Turns the icon of the app into the large widget, which its menu offers.
    func enlargeIcon() {
        guard openIconMenu() else { return }
        keepAll("icon-1-menu")
        choose(anyWith: "Large")
        rest()
        keepAll("icon-2-large")
        goHome()
    }

    /// Gives the Home Screen another look, such as “Clear”.
    ///
    /// - Returns: Whether the system offers it.
    @discardableResult
    func change(look: String) -> Bool {
        openEditMenu(onPage: 1)
        choose(anyWith: "Customize", "Customise")
        rest()
        keepAll("look-\(look)-1-offered")
        let isOffered = choose(look)
        rest()
        keepAll("look-\(look)-2-chosen")
        goHome()
        return isOffered
    }
}
