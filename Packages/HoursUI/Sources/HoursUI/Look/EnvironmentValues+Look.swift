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
    /// How much larger than by default the small signs beside the texts are.
    ///
    /// They grow only in the list for large text, because the picture has no room for that.
    @Entry
    var signScale = 1.0
    /// How large the texts and the buttons of the settings are.
    @Entry
    var settingsSizes = SettingsSizes.touch
    /// Whether the texts stand in the list for large text, where they wrap.
    @Entry
    var isList = false
    /// The colours by which the user knows the calendars of the device.
    @Entry
    var calendarColors: [CalendarID: CGColor] = [:]
    /// Whether nothing moves and nothing is held, neither the strip nor the rows.
    ///
    /// Only then what a finger touches is filled.
    @Entry
    var isAtRest = true
    /// Whether the window lies in front of those of other apps, as a phone's always does.
    ///
    /// Behind others, the runner has no shadow and no light. All that is read stays as it is.
    @Entry
    var isInFront = true
    /// Whether the digits of a figure that changes now roll.
    @Entry
    var rollsDigits = true
    /// Whether a cause, such as a missing calendar, withholds figures.
    @Entry
    var hasCause = false
}
