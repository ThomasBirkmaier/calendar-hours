import SwiftUI

/// What a view tells the board: its place, or nil as long as it asks for none.
enum BoardPlaceKey: LayoutValueKey {
    static let defaultValue: BoardPlace? = nil
}
