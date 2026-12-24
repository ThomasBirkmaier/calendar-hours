import SwiftUI

/// Where a view stands on a board.
enum BoardPlace: Equatable {
    /// The view gets exactly this box.
    case box(CGRect)
    /// The view is a text, or a row of texts, that stands on a line.
    case text(TextPlace)
}
