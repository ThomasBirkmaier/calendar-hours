import CoreGraphics
import HoursCore
import SwiftUI

extension EnvironmentValues {
    /// The colours of everything that the app draws itself.
    @Entry
    var palette = TonePalette(.light, .standard)
    /// How much larger than by default the device shows text.
    @Entry
    var textScale = 1.0
    /// Whether the texts stand in the list for large text, where they wrap.
    @Entry
    var isList = false
    /// The colours by which the user knows the calendars of the device.
    @Entry
    var calendarColors: [CalendarID: CGColor] = [:]
    /// Whether a panel is there, and neither comes nor goes.
    @Entry
    var isShown = true
    /// Whether nothing moves and nothing is held, neither the strip nor the rows.
    ///
    /// Only then what a finger touches is filled.
    @Entry
    var isAtRest = true
    /// Whether the digits of a figure that changes now roll.
    @Entry
    var rollsDigits = true
    /// Whether a cause, such as a missing calendar, withholds figures.
    @Entry
    var hasCause = false
}
