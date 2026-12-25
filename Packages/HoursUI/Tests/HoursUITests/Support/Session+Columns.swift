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

    /// Returns the hours that the strip writes below the months of a year at a moment.
    func hoursOfMonths(at moment: Date) -> [String] {
        picture.runner(on: screen.scale(at: moment)).months
            .compactMap { month in
                guard let figure = month.figure, figure.isSeen, case .label(let label) = figure.form
                else { return nil }
                return label.texts.first
            }
    }
}
