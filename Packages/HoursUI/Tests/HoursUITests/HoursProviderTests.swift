import Foundation
import Testing
import WidgetKit

@testable import HoursUI

@Suite("The pages of the widget")
struct HoursProviderTests {
    @Test
    func `there is one page from the start`() {
        let start = Date(timeIntervalSince1970: 0)
        #expect(HoursProvider.timeline(from: start).entries.map(\.date) == [start])
    }
}
