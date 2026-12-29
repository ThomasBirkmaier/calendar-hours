import HoursScreen
import SwiftUI

extension EnvironmentValues {
    /// What the figure below the pointer tells of, or nil beside all figures.
    @Entry
    var figureBelowPointer: SpokenHome.Element.Subject?
    /// Takes the sentence of the settings below the pointer by its question, or nil where no
    /// picture stands beside the settings.
    @Entry
    var sentenceBelowPointer: Binding<Place.Question?>?
    /// The question that a click on the figure below the pointer opens, or nil.
    @Entry
    var questionOfFigure: Place.Question?
    /// The light in which the picture beside the settings is seen.
    @Entry
    var light = Light.full
}
