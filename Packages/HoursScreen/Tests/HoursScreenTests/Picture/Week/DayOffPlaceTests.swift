import Testing

@testable import HoursScreen

/// The dot and the name in the row of a day off, with times from 100 to 300 and letters of 9.
struct DayOffPlaceTests {
    private func place(_ names: [String], _ events: [ClosedRange<Double>]) -> DayOffPlace {
        DayOffPlace(names, beside: events, in: 100...300, .even)
    }

    @Test
    func `without an event the dot stands at the start of the times and the name behind it`() {
        let place = place(["Hiking"], [])
        #expect(place.dot(line: 250) == DayOffDot(line: 250, row: 105, inRow: 1))
        #expect(place.note?.left == 117 && place.note?.text.text == "Hiking")
    }

    @Test
    func `beside work both stand behind the last event, or before the first one`() {
        let behind = place(["Hiking"], [120...150, 160...200])
        #expect(behind.dot(line: 0).row == 210 && behind.note?.left == 222)
        let before = place(["Hiking"], [220...250])
        #expect(before.dot(line: 0).row == 144 && before.note?.left == 156)
    }

    @Test
    func `the name gets shorter before it moves, and goes before the dot does`() {
        let short = place(["Hiking tour", "Hiking"], [120...200])
        #expect(short.note?.text.text == "Hiking" && short.note?.left == 222)
        let alone = place(["Hiking tour", "Hiking"], [120...260])
        #expect(alone.note == nil && alone.dot(line: 0) == DayOffDot(line: 0, row: 270, inRow: 1))
        let none = place(["Hiking"], [120...290])
        #expect(none.note == nil && none.dot(line: 70) == DayOffDot(line: 70, row: 70, inRow: 0))
    }
}
