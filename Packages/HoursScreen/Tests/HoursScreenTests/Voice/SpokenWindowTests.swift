import HoursCore
import Testing

@testable import HoursScreen

/// What VoiceOver comes to in a window of a Mac.
struct SpokenWindowTests {
    private typealias Subject = SpokenHome.Element.Subject

    private let week = "This week, 12 to 18 October"

    private var scenario = Scenario()

    private var days: ClosedRange<Day> { Period(.week, containing: scenario.today).days }

    init() throws {
        try scenario.setTarget(36)
        scenario.select("Good Friday", in: .holidays)
    }

    /// Returns what stands in a window once the person has done some steps, with the calendars that
    /// have a place on its sheet.
    private func elements(
        in width: Double = 1_120,
        after steps: [Step?] = [],
    ) throws -> [SpokenHome.Element] {
        let figures = try #require(scenario.figures(in: width, after: steps))
        return SpokenHome(.figures(figures), showing: figures.others?.grid).elements
    }

    /// Returns the days, which are the only elements that begin with a weekday and a date.
    private func daysAmong(_ elements: [SpokenHome.Element]) -> [SpokenHome.Element] {
        elements.filter { $0.spoken.contains("day, ") && $0.spoken.contains(" October: ") }
    }

    @Test
    mutating func `in a wide window the days follow the figures of the week at all times`() throws {
        scenario.addOrdinaryDays(days)
        for step in [nil, Step.tap(.hours(.year)), .tap(.settings(nil))] {
            let elements = try elements(after: [step])
            let spoken = elements.map(\.spoken)
            let hours = "actual 37.5 hours, with the commute 39.8 hours, target 36 hours"
            #expect(spoken.first == "\(week): \(hours)")
            #expect(spoken[1] == "\(week): 1.5 hours over the target")
            #expect(spoken[2].hasPrefix("\(week): 60 percent on site"))
            #expect(Array(elements[3...7]) == daysAmong(elements))
            #expect(spoken[8].hasPrefix("October: actual"))
        }
        // They say all of their events, so there is nothing to open. A tap reads the next event.
        let monday = try #require(daysAmong(try elements()).first)
        #expect(monday.spoken.contains("Project") && monday.disclosure == nil)
        let last = DayEvent(day: days.lowerBound, position: 1)
        #expect(monday.tap == .step(.nextEvent(last: last)))
        let next = Step.visit(week: Weeks.number(of: scenario.today) + 1)
        #expect(daysAmong(try elements(after: [next])).allSatisfy { $0.tap == nil })
        #expect(daysAmong(try elements(in: 440)).isEmpty)
        #expect(daysAmong(try elements(in: 440, after: [.tap(.hours(.week))])).count == 5)
    }

    @Test
    mutating func `the hours of the week are only a text until a click does something`() throws {
        scenario.addOrdinaryDays(days)
        #expect(try elements().first?.tap == nil && elements().first?.disclosure == nil)
        let hours = try elements(after: [.tap(.hours(.month))]).first
        #expect(hours?.tap == .step(.tap(.hours(.week))) && hours?.disclosure == .closed)
        #expect(try elements(in: 440).first?.tap == .step(.tap(.hours(.week))))
    }

    @Test
    mutating func `every figure says what it tells of, also without anything to tap`() throws {
        scenario.addOrdinaryDays(days)
        let ofWeek = [Subject.hours(.week), .onSite(.week)] + days.prefix(5).map(Subject.day)
        let ofRest = [Subject.hours(.month), .onSite(.month), .hours(.year), .onSite(.year)]
        #expect(try elements().compactMap(\.subject) == ofWeek + ofRest)
        let column = try elements(in: 440, after: [.tap(.hours(.week))])
        #expect(column.compactMap(\.subject) == ofWeek + ofRest)
        let open = try elements(after: [.tap(.attendance(.month))])
        #expect(open.filter { $0.subject == .dayKey }.map(\.tap) == [nil])
    }

    @Test(arguments: [440.0, 756, 1_120])
    mutating func `each figure stays the same while the settings are open`(width: Double) throws {
        scenario.addOrdinaryDays(days)
        let subjects = Set(try elements(in: width).compactMap(\.subject))
        let settings = try elements(in: width, after: [.tap(.settings(nil))])
        let named = settings.filter { $0.subject != nil }
        #expect(Set(named.compactMap(\.subject)).isSubset(of: subjects))
        #expect(Set(named.map(\.subject)).count == named.count && named.count >= 6)
        // All hours lead to the same sentence.
        let hours = named.filter { if case .hours = $0.subject { true } else { false } }
        #expect(hours.count == 3 && Set(hours.map(\.tap)).count == 1)
    }

    @Test
    mutating func `a cause comes before the days, because it stands beside the figures`() throws {
        scenario.removeCalendar(Scenario.vacation)
        let spoken = try elements().map(\.spoken)
        #expect(spoken.prefix(3).suffix(2) == ["Vacation calendar missing: Vacation", "Choose"])
        #expect(spoken[3].hasPrefix("Monday, 12 October"))
    }

    @Test
    mutating func `an event that is read is spoken behind its day`() throws {
        scenario.add("Focus", on: scenario.today, at(9)..<at(12))
        scenario.add("Workshop", on: scenario.today, at(13)..<at(15))
        let read = Step.event(DayEvent(day: scenario.today, position: 1))
        let spoken = try elements(after: [read]).map(\.spoken)
        let index = try #require(spoken.firstIndex(of: "Workshop from 13:00 to 15:00"))
        #expect(spoken[index - 1].hasPrefix("Wednesday, 14 October: 5 hours"))
        #expect(spoken[index + 1].hasPrefix("Thursday, 15 October"))
        #expect(!(try elements(after: [read, read])).contains { $0.spoken.hasPrefix("Workshop") })

        // In place of the work the days show the events of a calendar.
        scenario.addOther("Training", 18..<20, on: scenario.today)
        let training = Step.tap(.other(CalendarID("Training"), .week))
        let first = Step.event(DayEvent(day: scenario.today, position: 0))
        let other = try elements(after: [training, first]).map(\.spoken)
        #expect(other.contains("Event from 18:00 to 20:00"))
        let none = Step.event(DayEvent(day: scenario.today, position: 1))
        #expect(!(try elements(after: [training, none])).contains { $0.spoken.hasPrefix("Event") })
    }

    @Test
    mutating func `only the calendars of the page are spoken and then what leads to more`() throws {
        for number in 1...7 {
            scenario.addOther("Calendar \(number)", 8..<(20 - number), on: scenario.today)
        }
        let calendars = { (elements: [SpokenHome.Element]) in
            // The two buttons of the toolbar come last.
            elements.dropLast(2).map(\.spoken).filter { $0.contains("alendar") }
        }
        let first = calendars(try elements())
        #expect(first.count == 5 && first[0].hasPrefix("Calendar 1, \(week): 11 hours"))
        #expect(first.last == "More calendars")
        let next = calendars(try elements(after: [.tap(.others(.week))]))
        #expect(next.count == 4 && next[0].hasPrefix("Calendar 5") && next[3] == "More calendars")
        // Until a view knows which of them stand there, all of them are spoken.
        let figures = try #require(scenario.figures())
        let all = SpokenHome(.figures(figures)).elements
        #expect(all.count { $0.spoken.hasPrefix("Calendar ") } == 7)
    }

    @Test
    mutating func `while days on site are open the meaning of their signs is spoken once`() throws {
        scenario.record(Month(10, of: 2_026), onSite: 12, atHome: 9)
        let spoken = try elements(after: [.tap(.attendance(.month))]).map(\.spoken)
        let index = try #require(spoken.firstIndex(of: "October: 12 on site, 9 home, 0 off"))
        #expect(spoken[index - 1].hasPrefix("2026: "))
        #expect(spoken[index + 1] == "Thursday, 1 October: on site")
        #expect(spoken.count { $0.contains(" on site, ") && $0.contains(" home") } == 1)
        // The narrow window has it beside each rate, as the iPhone does.
        let narrow = try elements(in: 440, after: [.tap(.attendance(.month))]).map(\.spoken)
        #expect(narrow.contains("October: 12 on site, 9 home"))
        #expect(!(try elements()).contains { $0.spoken.contains("0 off") })
        // Without the calendar for days off nobody knows how many there are.
        scenario.removeCalendar(Scenario.vacation)
        let unknown = try elements(after: [.tap(.attendance(.month))]).map(\.spoken)
        #expect(!unknown.contains { $0.hasSuffix(" off") })
    }

    @Test(arguments: [440.0, 1_120])
    mutating func `the toolbar comes last, with the settings before the rules`(
        width: Double
    ) throws {
        let buttons = ["Calendars and rules", "How it counts"]
        #expect(try elements(in: width).suffix(2).map(\.spoken) == buttons)
        let later = try elements(in: width, after: [.move(1)]).suffix(3)
        #expect(later.map(\.spoken) == ["Go to Today"] + buttons)
        scenario.memory.isStored = false
        let said = try elements(in: width, after: [.tap(.settings(nil))]).suffix(3)
        #expect(said.map(\.spoken) == ["Last change not saved"] + buttons)
    }
}
