import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("What fades after something has opened or closed")
struct HomeMemoryTests {
    @Test
    func `the list keeps its length of time until everything rests without it`() {
        var memory = HomeMemory()
        #expect(memory.list(with: .others(.month)) == .month)
        memory.keep(.others(.month))
        memory.rest(with: .others(.month))
        #expect(memory.list(with: .hours(.month)) == .month)
        memory.keep(.hours(.month))
        #expect(memory.list(with: .hours(.month)) == .month)
        memory.rest(with: .hours(.month))
        #expect(memory.list(with: .hours(.month)) == nil)
    }

    @Test
    func `the last days on site keep their sign until others open`() {
        var memory = HomeMemory()
        #expect(memory.rate(with: nil) == nil)
        memory.keep(.attendance(.week))
        #expect(memory.rate(with: nil) == .tap(.attendance(.week)))
        memory.keep(nil)
        memory.keep(.hours(.year))
        #expect(memory.rate(with: .hours(.year)) == .tap(.attendance(.week)))
        // It counts in the same frame, before the view has noted it.
        #expect(memory.rate(with: .attendance(.year)) == .tap(.attendance(.year)))
        #expect(memory.rate(with: .remaining) == .tap(.attendance(.month)))
    }

    @Test
    func `only what stands in their place hides the other calendars`() {
        #expect(Place.Open.hours(.week).hidesOthers && Place.Open.attendance(.year).hidesOthers)
        #expect(Place.Open.settings(nil).hidesOthers)
        #expect(!Place.Open.hours(.year).hidesOthers && !Place.Open.others(.week).hidesOthers)
    }

    @Test
    func `only one calendar in a week leaves the figures as they are`() {
        let garden = CalendarID("garden")
        #expect(Place.Open.other(garden, .week).leavesFigures)
        #expect(!Place.Open.others(.week).leavesFigures)
        #expect(!Place.Open.other(garden, .year).leavesFigures)
        #expect(!Place.Open.hours(.week).leavesFigures && !Place.Open.remaining.leavesFigures)
    }
}
