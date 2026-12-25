import SwiftUI

extension View {
    /// Asks the board for a box.
    func fills(_ box: CGRect) -> some View {
        layoutValue(key: BoardPlaceKey.self, value: .box(box))
    }

    /// Asks the board for a place on a line.
    func stands(_ place: TextPlace) -> some View {
        layoutValue(key: BoardPlaceKey.self, value: .text(place))
    }
}
