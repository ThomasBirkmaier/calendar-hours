import Testing

@testable import HoursScreen

/// The dot and the name in the row of a day off, with times from 100 to 300 and letters of 9.
struct DayOffPlaceTests {
    private func place(_ names: [String], _ events: [ClosedRange<Double>]) -> DayOffPlace {
        DayOffPlace(names, beside: events, in: 100...300, until: 340, .even)
    }

    @Test
    func `without an event the dot stands at the start of the times and the name behind it`() {
        let place = place(["Hiking"], [])
        #expect(place.dot == 105)
        #expect(place.note?.left == 117 && place.note?.text.text == "Hiking")
    }

    @Test
    func `beside work both stand behind the last event, or before the first one`() {
        let behind = place(["Hiking"], [120...150, 160...200])
        #expect(behind.dot == 210 && behind.note?.left == 222)
        let before = place(["Hiking"], [220...250])
        #expect(before.dot == 144 && before.note?.left == 156)
    }

    @Test
    func `the name gets shorter before it moves or goes`() {
        let short = place(["Hiking tour", "Hiking"], [120...200])
        #expect(short.note?.text.text == "Hiking" && short.note?.left == 222)
        #expect(place(["Hiking tour", "Hiking"], [120...260]).note == nil)
        #expect(place(["A tour through the hills", "Hiking"], []).note?.text.width == 216)
        #expect(place(["A tour through the mountains", "Hiking"], []).note?.text.width == 54)
    }

    @Test(arguments: [120.0...260, 105...295, 100...300])
    func `without room for its name the dot stands beside the date`(event: ClosedRange<Double>) {
        #expect(place(["Hiking tour", "Hiking"], [event]).dot == 95)
    }
}
