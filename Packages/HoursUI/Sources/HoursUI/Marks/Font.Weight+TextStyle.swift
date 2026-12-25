import HoursScreen
import SwiftUI

extension Font.Weight {
    /// Creates the weight of a text of the picture.
    init(_ weight: HoursScreen.TextStyle.Weight) {
        self =
            switch weight {
            case .regular: .regular
            case .medium: .medium
            case .semibold: .semibold
            case .bold: .bold
            }
    }
}
