import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("What the steps through time are called")
struct TimeStepTests {
    @Test(arguments: [(Period.Unit.week, "Week"), (.month, "Month"), (.year, "Year")])
    func `a step is named after what the strip goes on by`(
        unit: Period.Unit,
        name: String,
    ) throws {
        let test = try TestSession()
        test.finish(.tap(.hours(unit)))
        let strip = test.session.strip
        let names = TimeStep.allCases.map { $0.name(on: strip) }
        #expect(names == ["Previous \(name)", "Go to Today", "Next \(name)"])
        #expect(TimeStep.back.step == strip.previous && TimeStep.forward.step == strip.next)
    }
}
