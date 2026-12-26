public import Foundation
import HoursCore

/// What the home screen says.
public enum HomePage: Hashable, Sendable {
    /// Without calendar access, nothing stands there but why and the way to it.
    case noAccess(NoAccessPage)
    /// With calendar access, everything stands there, each figure or the reason why it is absent.
    case figures(HomeFigures)

    /// Creates the home screen.
    ///
    /// - Parameters:
    ///   - screen: Where the person is.
    ///   - time: When the page is seen. While the strip runs, the figures tell of the week that is
    ///     then under the cursor.
    ///   - settings: What is set, or what the app proposes.
    ///   - facts: What is known by these settings.
    ///   - formats: How the device writes numbers and dates.
    public init(
        _ screen: Screen,
        at time: Date,
        _ settings: ShownSettings,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        self =
            if let missingAccess = facts.moment.missingAccess {
                .noAccess(
                    NoAccessPage(
                        missingAccess,
                        settings,
                        facts,
                        isInWindow: screen.room.hasTitleBar,
                    )
                )
            } else {
                .figures(HomeFigures(screen, at: time, settings, facts, formats))
            }
    }
}
