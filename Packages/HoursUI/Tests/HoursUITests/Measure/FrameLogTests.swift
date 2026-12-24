import Testing

@testable import HoursUI

@Suite("The frames of a movement")
struct FrameLogTests {
    @Test
    func `a refresh that is missing and one without a drawing are counted`() {
        var log = FrameLog()
        #expect(log.refresh(at: 0.99) == nil)
        for (step, cost) in [(0, 0.001), (1, 0.001), (2, 0.004), (5, nil), (6, 0.002)] {
            if let cost { log.draw(for: cost) }
            #expect(log.refresh(at: 1 + Double(step) / 100) == nil)
        }
        let reports = (7...30).compactMap { log.refresh(at: 1 + Double($0) / 100) }
        #expect(
            reports == [
                "5 refreshes, one every 10.0 ms, 2 missing, longest step 30.0 ms, "
                    + "1 without a drawing, drawn in 2.0 ms, at most 4.0 ms"
            ]
        )
    }

    @Test
    func `a single drawing is no movement`() {
        var log = FrameLog()
        log.draw(for: 1)
        #expect((1...30).compactMap { log.refresh(at: Double($0)) }.isEmpty)
    }
}
