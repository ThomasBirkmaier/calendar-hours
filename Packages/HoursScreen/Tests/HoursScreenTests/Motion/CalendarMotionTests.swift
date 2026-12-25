import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct CalendarMotionTests {
    private let training = CalendarID("Training")
    private let study = CalendarID("Study")
    private let errands = CalendarID("Errands")

    private func parts(_ motion: CalendarMotion, after seconds: Double) -> [CalendarID: Double] {
        motion.mix(at: start + seconds).parts
    }

    @Test
    func `a calendar gives way to another one evenly`() {
        var motion = CalendarMotion(at: CalendarMix(of: training))
        #expect(motion.mix(at: start) == CalendarMix(of: training))
        motion.show(study, at: start, atOnce: false)
        // The figures tell of the new one at once.
        #expect(motion.mix(at: start).named == study)
        #expect(parts(motion, after: 0) == [training: 1])
        let ways = (0...60).map { parts(motion, after: Double($0) / 60) }
        #expect(ways.allSatisfy { abs($0.values.reduce(0, +) - 1) < 1e-3 })
        let next = ways.map { $0[study] ?? 0 }
        #expect(zip(next, next.dropFirst()).allSatisfy { $0 <= $1 && $1 - $0 < 0.08 })
        #expect(motion.restsFrom(at: start) < start + 1)
        #expect(motion.mix(at: start + 1) == CalendarMix(of: study))
    }

    @Test
    func `a third calendar takes over in the middle of the way without a jump`() {
        var motion = CalendarMotion(at: CalendarMix(of: training))
        motion.show(study, at: start, atOnce: false)
        let before = parts(motion, after: 0.15)
        motion.show(errands, at: start + 0.15, atOnce: false)
        let after = parts(motion, after: 0.15)
        #expect(after[training] == before[training] && after[study] == before[study])
        #expect((after[errands] ?? 0) == 0 && before.count == 2)
        for step in 0...60 {
            let parts = parts(motion, after: 0.15 + Double(step) / 60)
            #expect(abs(parts.values.reduce(0, +) - 1) < 1e-3)
        }
        #expect(motion.mix(at: start + 2) == CalendarMix(of: errands))
        // It can also go back to one that has not gone yet.
        motion.show(training, at: start + 0.3, atOnce: false)
        #expect(motion.mix(at: start + 2) == CalendarMix(of: training))
    }

    @Test
    func `a calendar that is there at once stands alone`() {
        var motion = CalendarMotion(at: .empty)
        #expect(motion.mix(at: start) == .empty && motion.restsFrom(at: start) == .distantPast)
        motion.show(training, at: start, atOnce: true)
        #expect(motion.mix(at: start) == CalendarMix(of: training))
        motion.show(study, at: start, atOnce: false)
        motion.show(study, at: start + 0.1, atOnce: true)
        #expect(motion.mix(at: start + 0.1) == CalendarMix(of: study))
        #expect(motion.restsFrom(at: start) == .distantPast)
    }
}
