import HoursCore
import Testing

@testable import HoursScreen

struct SlotTests {
    private let absent: [Slot<Int>] = [.nothing, .waiting, .withheld(.noWorkCalendar)]

    @Test
    func `what follows from an absent figure is absent for the same reason`() {
        #expect(absent.map { $0.map { $0 + 1 } } == absent)
        #expect(absent.map { $0.flatMap { .known($0) } } == absent)
        #expect(absent.allSatisfy { $0.content == nil })
        #expect(Slot.known(1).map { $0 + 1 } == .known(2))
    }

    @Test
    func `a sum is settled whether there is one or not, but not before it is known`() {
        let settled = ([.known(1)] + absent).map { $0.settled { "parts" } }
        let parts = Slot.known("parts")
        #expect(settled == [parts, parts, .waiting, .withheld(.noWorkCalendar)])
    }

    @Test
    func `only a figure that is not there is withheld by a cause`() {
        #expect(Slot(1, withheldBy: .noWorkCalendar) == .known(1))
        #expect(Slot<Int>(nil, withheldBy: .noWorkCalendar) == .withheld(.noWorkCalendar))
        #expect(Slot<Int>(nil, withheldBy: nil) == .nothing)
    }

    @Test
    func `a dash stands where there is no figure`() {
        #expect(Slot.known("8").text == "8" && Slot<String>.nothing.text == "–")
        #expect(Slot<String>.waiting.text == nil)
        #expect(Slot<String>.withheld(.noWorkCalendar).text == nil)
    }

    @Test
    func `the figure is spoken or why it is absent, but not that it is on its way`() {
        #expect(Slot.known(1).spoken({ "\($0) hour" }, nothing: nil) == "1 hour")
        let words = absent.map { $0.spoken({ "\($0) hours" }, nothing: "no target") }
        #expect(words == ["no target", nil, "Which calendar holds your work?"])
    }
}
