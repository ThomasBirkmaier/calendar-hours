#if os(macOS)
    import HoursScreen
    import SwiftUI

    /// The buttons at the right end of the bar of the window.
    struct WindowToolbar: ToolbarContent {
        /// What the buttons say and do, or nil while there are no figures.
        let figures: HomeFigures?
        /// What the app has to say, which has the place of “Today” in the present week.
        let notices: [NoticeRow]
        /// Does what a click asks for.
        let take: (Tap) -> Void
        /// Hides the rules, unless something else has hidden them already.
        let closeRules: () -> Void

        @ToolbarContentBuilder
        var body: some ToolbarContent {
            // The first item of a bar stands at its left end, unless something fills it.
            ToolbarSpacer(.flexible)
            ToolbarItem {
                if let today = figures?.today {
                    TodayItem(way: today, take: take)
                }
            }
            .hidden(figures?.today == nil)
            ToolbarItem {
                // The bar measures an item only once, so there is none before it has its words.
                if !notices.isEmpty {
                    NoticeItem(rows: notices, take: take).id(notices.map(\.words))
                }
            }
            .sharedBackgroundVisibility(.hidden)
            .hidden(figures?.today != nil || notices.isEmpty)
            ToolbarSpacer(.fixed)
            ToolbarItem {
                if let start = figures?.start {
                    StartItem(text: start, take: take)
                }
            }
            .hidden(figures?.start == nil)
            // The two buttons that belong to no week share one glass.
            ToolbarItem {
                if let figures {
                    SettingsGear(
                        text: figures.settings,
                        isOpen: figures.settingsPage != nil,
                        take: take,
                    )
                }
            }
            .hidden(figures == nil || figures?.start != nil)
            ToolbarItem {
                if let figures {
                    RulesItem(figures: figures, take: take, close: closeRules)
                }
            }
            .hidden(figures == nil)
        }
    }
#endif
