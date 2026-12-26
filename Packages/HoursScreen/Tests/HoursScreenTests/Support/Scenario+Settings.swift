import Foundation
import HoursCore
import Testing

@testable import HoursScreen

extension Scenario {
    /// What is set, without a proposal.
    var shown: ShownSettings { shown(on: .on(today), at: start) }
    /// What the settings say about what is set.
    var settingsPage: SettingsPage { settingsPage(asking: nil) }
    /// The sentences of the settings as one reads them, with the words to tap in brackets.
    var sentences: [String] { settingsPage.sentences.map(\.written) }
    var targets: TargetsPage { TargetsPage(shown, facts, .british) }
    var goal: GoalPage {
        let daysOnSite = DaysOnSite(goal: settings.onSiteGoal)
        return GoalPage(daysOnSite, lastGoal: shown.lastGoal, .british)
    }

    /// Returns what the settings say while a question is open.
    func settingsPage(asking question: Place.Question?) -> SettingsPage {
        SettingsPage(shown, question, facts, .british)
    }

    func calendars(for role: CalendarRole) -> CalendarsPage {
        CalendarsPage(for: role, settings, facts, .british)
    }

    func titles(for list: TitleList) -> TitlesPage {
        TitlesPage(for: list, settings, facts, .british)
    }

    /// Returns the calendars with a role on the page that asks for it, missing ones as well.
    func chosen(for role: CalendarRole) -> [String] {
        calendars(for: role).choices.content?.filter { $0.state == .chosen }.map(\.name) ?? []
    }

    /// Returns the titles that are offered for a list in a state.
    func titles(for list: TitleList, _ state: ChoiceState) -> [String] {
        titles(for: list).choices.content?.filter { $0.state == state }.map(\.title) ?? []
    }

    /// Returns the target hours that a month shows.
    func targetHours(of month: Month) -> Slot<String> {
        let period = Period(.month, containing: month.first)
        let name = facts.name(of: period, .british)
        return HoursFigure(of: name, .nothing, facts, .british, saying: nil).target
    }

    /// Does what a tap at the start does.
    mutating func apply(_ change: SettingsChange?) throws {
        let wanted = try #require(change)
        memory.keep(wanted, in: shown, at: start)
        try wanted.apply(to: &settings, at: start)
    }

    /// Taps a calendar on the page that asks for a role.
    mutating func tap(_ calendar: String, for role: CalendarRole) throws {
        try apply(calendars(for: role).choices.content?.first { $0.name == calendar }?.change)
    }

    /// Taps a title on the page that asks for a list.
    mutating func tap(_ title: String, for list: TitleList) throws {
        try apply(titles(for: list).choices.content?.first { $0.title == title }?.change)
    }
}

extension SettingsSentence {
    /// The words that can be tapped.
    var words: [Word] {
        parts.compactMap { if case .word(let word) = $0 { word } else { nil } }
    }

    /// The sentence as one reads it, with the words to tap in brackets.
    var written: String {
        parts.map { part in
            switch part {
            case .text(let text): text
            case .word(let word): "[\(word.text)]"
            }
        }
        .joined(separator: " ")
    }
}
