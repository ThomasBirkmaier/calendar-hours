import HoursCore
import Testing

@testable import HoursScreen

/// The sentences of the settings in two columns side by side.
struct SettingsColumnsTests {
    private var scenario = Scenario()

    init() { scenario.addOther("Training", 18..<20, on: scenario.today) }

    /// Returns both columns while a question is open.
    private func columns(_ question: Place.Question? = nil) -> [SettingsPage] {
        scenario.settingsPage(asking: question).columns(2)
    }

    @Test
    func `one column is the page itself`() {
        let page = scenario.settingsPage(asking: .goal)
        #expect(page.columns(1) == [page])
        #expect(page.links.count == 2 && page.closing == .step(.tap(.settings(.goal))))
    }

    @Test
    func `the second column goes on where the first ends, and the links stand below it`() {
        let columns = columns()
        #expect(columns.count == 2 && columns[0].sentences.count == 4)
        #expect(columns.flatMap(\.sentences) == scenario.settingsPage.sentences)
        #expect(columns[0].links.isEmpty && columns[1].links == scenario.settingsPage.links)
        #expect(columns.allSatisfy { $0.closing == nil && $0.question == nil })
        #expect(columns.allSatisfy { $0.introduction == nil })
    }

    @Test
    func `a question stands in the column of its sentence, and a tap in both closes it`() {
        for (question, place) in [(Place.Question.titles(.holidays), 0), (.targets, 1)] {
            let columns = columns(question)
            #expect(columns.map { $0.question != nil } == [place == 0, place == 1])
            #expect(columns.allSatisfy { $0.closing == .step(.tap(.settings(question))) })
        }
    }

    @Test
    mutating func `at the first start the introduction stands above the first one`() {
        scenario.settings = SettingsDocument()
        let screen = scenario.window(756, after: [.tap(.settings(nil))])
        let page = SettingsPage(
            scenario.shown(on: screen, at: start),
            nil,
            scenario.facts,
            .british,
        )
        let columns = page.columns(2)
        #expect(columns[0].introduction != nil && columns[0].introduction == page.introduction)
        #expect(columns[1].introduction?.isEmpty == true)
    }
}
