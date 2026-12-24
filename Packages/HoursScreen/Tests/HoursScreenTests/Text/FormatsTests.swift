import Foundation
import Testing

@testable import HoursScreen

struct FormatsTests {
    @Test
    func `a single hour is spoken as one`() {
        let texts = ["0", "0.1", "1", "1.5", "37.5"]
        #expect(
            texts.map(Formats.british.spoken) == [
                "0 hours", "0.1 hours", "1 hour", "1.5 hours", "37.5 hours",
            ]
        )
        #expect(Formats(locale: Locale(identifier: "ar_EG")).spoken(hours: "١") == "١ hour")
    }
}
