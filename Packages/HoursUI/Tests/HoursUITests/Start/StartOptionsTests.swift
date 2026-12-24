import HoursCore
import HoursDevice
import HoursScreen
import Testing

@testable import HoursUI

@Suite("The options of a start")
struct StartOptionsTests {
    @Test
    func `a build that takes options reads them`() {
        let options = StartOptions(["invented": "2027-01-13", "measure": "YES"], isAllowed: true)
        #expect(options.inventedDay == .wednesday)
        #expect(options.measures)
    }

    @Test
    func `every other build ignores them`() {
        let options = StartOptions(["invented": "2027-01-13", "measure": "YES"], isAllowed: false)
        #expect(options.inventedDay == nil)
        #expect(!options.measures)
    }

    @Test(arguments: ["", "today", "2027-13-01", "2027-01"])
    func `a text that is no day invents nothing`(text: String) {
        #expect(StartOptions(["invented": text], isAllowed: true).inventedDay == nil)
    }

    @MainActor
    @Test
    func `an invented start stands on its day`() throws {
        let session = try Session.invented(on: .wednesday, meter: nil)
        #expect(session.screen.today == .wednesday)
        #expect(session.model.moment.access == .granted)
    }
}
