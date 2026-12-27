import HoursScreen
import Testing

@testable import HoursUI

@Suite("The arrangements of a widget")
struct WidgetShapeTests {
    @Test(arguments: [
        (WidgetShape.small, WidgetPage.Form.small, WidgetPage.Form.month),
        (.circle, .lockScreen, .roundMonth),
    ])
    func `the widget of the month asks for pages of its own`(
        shape: WidgetShape,
        week: WidgetPage.Form,
        month: WidgetPage.Form,
    ) {
        #expect(shape.form(isOfMonth: false) == week && shape.form(isOfMonth: true) == month)
    }

    @Test
    func `the system colours all widgets of the Lock Screen and no other one`() {
        let shapes = [WidgetShape.small, .medium, .large, .rectangle, .circle, .line]
        #expect(shapes.map(\.isOnWallpaper) == [false, false, false, true, true, true])
        #expect(
            shapes.map { $0.form(isOfMonth: false) == .lockScreen } == shapes.map(\.isOnWallpaper)
        )
    }
}
