import HoursScreen
import Testing

@testable import HoursUI

extension TestSession {
    /// Returns what the question for the weekly targets says.
    func targets() throws -> TargetsPage {
        let open: TargetsPage? =
            if case .targets(let page) = page?.question { page } else { nil }
        return try #require(open, "The question for the weekly targets is not open.")
    }

    /// Opens the targets and adds one that begins on 1 February with the same hours.
    func addTarget() async throws {
        await follow()
        _ = try ask(.targets)
        try press(targets().addition)
        rest()
    }

    /// Takes a tenth of an hour from a target, which is the second one unless a test names another,
    /// and waits for the new reading.
    func shorten(_ row: Int = 1) async throws {
        let known = session.figures(at: session.restsFrom)?.year
        try press(targets().rows[row].hours.less)
        await until { $0.figures(at: $0.restsFrom)?.year != known }
    }
}
