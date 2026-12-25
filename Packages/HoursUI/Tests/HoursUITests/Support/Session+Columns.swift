import Foundation
import HoursCore

@testable import HoursScreen
@testable import HoursUI

extension Session {
    /// Whether the picture shows a day of the week under the cursor.
    var hasColumns: Bool { !days(at: .distantFuture).isEmpty }

    /// Returns the blocks of the days that the strip shows at a moment.
    func days(at moment: Date) -> [Box] {
        picture.marks(on: screen.scale(at: moment))
            .compactMap { mark in
                // The sheet below the glass is a block as well.
                if case .block(let block) = mark.form, mark.tone != .pane { block.box } else { nil }
            }
    }
}
