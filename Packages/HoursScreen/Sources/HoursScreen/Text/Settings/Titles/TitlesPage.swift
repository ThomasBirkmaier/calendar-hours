import HoursCore

/// The titles that can be selected for a list.
public struct TitlesPage: Hashable, Sendable {
    /// What a choice does, or nil for the other lists, without a title to choose and once a commute
    /// title is chosen.
    ///
    /// It stands above the titles, because the first commute title takes its time out of the hours
    /// and begins the use of days on site, which nothing else tells of until then.
    public let explanation: String?
    /// The titles in the order in which they are offered.
    public let choices: Slot<[TitleChoice]>
    /// Selects all holidays, or clears them when all are selected.
    ///
    /// It is nil for the other lists and without a holiday.
    public let all: TapText?
    /// Why there are no titles or not all of them, or nil when there is nothing to say.
    public let note: String?

    /// Creates the page.
    ///
    /// - Parameters:
    ///   - list: The list that is asked for.
    ///   - settings: What is set.
    ///   - facts: What is known.
    ///   - formats: How the device writes numbers, dates and times.
    init(
        for list: TitleList,
        _ settings: SettingsDocument,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        let titles = facts.titles(for: list, by: settings)
        let options = titles.content?.map(\.option) ?? []
        let suggested =
            list == .commute ? settings.suggestedCommutes(among: options).map(\.title) : []
        let missing = facts.missingCalendars(for: list.role, by: settings)
        choices = titles.map { titles in
            titles.map { evidence in
                let (title, isSelected) = (evidence.option.title, evidence.option.isSelected)
                return TitleChoice(
                    id: title,
                    title: title.name,
                    evidence: missing.isEmpty
                        ? evidence.words(for: list, facts.moment.clock, formats) : nil,
                    state: isSelected ? .chosen : suggested.contains(title) ? .suggested : .open,
                    change: .title(TitleChange(title: title, list: list, isSelected: !isSelected)),
                )
            }
        }
        let isFirst = list == .commute && settings.daysOnSite == nil && !options.isEmpty
        explanation = isFirst ? Wording.Titles.commutes : nil
        all = list == .holidays ? Self.all(options) : nil
        note =
            if !missing.isEmpty {
                Wording.Causes.missing(missing.count, missing.names)
            } else if titles.content?.isEmpty == true {
                Self.noTitles(for: list, settings)
            } else {
                nil
            }
    }

    /// Returns the button for all holidays, or nil without one.
    private static func all(_ holidays: [TitleOption]) -> TapText? {
        guard !holidays.isEmpty else { return nil }
        let isFull = holidays.allSatisfy(\.isSelected)
        let changes = holidays.filter { $0.isSelected == isFull }
            .map { holiday in
                TitleChange(title: holiday.title, list: .holidays, isSelected: !isFull)
            }
        return TapText(
            isFull ? Wording.Titles.clearAll : Wording.Titles.tickAll,
            .change(.all(changes.map(SettingsChange.title))),
        )
    }

    /// Returns why there are no titles.
    private static func noTitles(for list: TitleList, _ settings: SettingsDocument) -> String {
        typealias Words = Wording.Titles
        let isChosen = settings.assignedCalendars.values.contains(list.role)
        return switch list {
        case .commute: isChosen ? Words.noTimedEvents : Words.workFirst
        case .sickness: isChosen ? Words.noAllDayEvents : Words.workFirst
        case .holidays: isChosen ? Words.noAllDayEvents : Words.holidaysFirst
        }
    }
}
