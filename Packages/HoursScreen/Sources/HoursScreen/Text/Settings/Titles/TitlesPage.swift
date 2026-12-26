import HoursCore

/// The titles that can be selected for a list.
public struct TitlesPage: Hashable, Sendable {
    /// The titles in the order in which they are offered.
    public let choices: Slot<[TitleChoice]>
    /// Selects all holidays, or clears them when all are selected.
    ///
    /// It is nil for the sick titles and without a holiday.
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
        let missing = facts.missingCalendars(for: list.role, by: settings)
        choices = titles.map { titles in
            titles.map { evidence in
                let (title, isSelected) = (evidence.option.title, evidence.option.isSelected)
                return TitleChoice(
                    id: title,
                    title: title.name,
                    evidence: missing.isEmpty ? evidence.words(formats) : nil,
                    isChosen: isSelected,
                    change: .title(TitleChange(title: title, list: list, isSelected: !isSelected)),
                )
            }
        }
        all = list == .holidays ? Self.all(titles.content?.map(\.option) ?? []) : nil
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
        if settings.assignedCalendars.values.contains(list.role) { return Words.noAllDayEvents }
        return switch list {
        case .sickness: Words.workFirst
        case .holidays: Words.holidaysFirst
        }
    }
}
