import Foundation

@testable import HoursScreen
@testable import HoursUI

extension Session {
    /// Whether the picture shows a day of the week under the cursor.
    var hasColumns: Bool {
        picture.marks(on: screen.scale(at: .distantFuture))
            .contains { mark in
                // The sheet below the glass is a block as well.
                if case .block = mark.form { mark.tone != .pane } else { false }
            }
    }
}
