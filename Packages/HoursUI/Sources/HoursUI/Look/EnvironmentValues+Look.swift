import SwiftUI

extension EnvironmentValues {
    /// The colours of everything that the app draws itself.
    @Entry
    var palette = TonePalette(.light, .standard)
    /// How much larger than by default the device shows text.
    @Entry
    var textScale = 1.0
    /// Whether nothing moves, neither the strip nor the rows.
    ///
    /// Only then the digits of a figure roll, and what a finger touches is filled.
    @Entry
    var isAtRest = true
}
