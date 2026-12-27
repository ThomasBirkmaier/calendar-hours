#if os(macOS)
    import HoursScreen

    /// A notice in the bar of the window.
    struct NoticeRow: Equatable, Identifiable {
        /// Which one it is.
        let id: Notice
        /// What it says, in few letters in a narrow window.
        let words: TapText
        /// How high its row is, which is the line around it for a question.
        let height: Double

        /// Gives each notice the height that it has among the others.
        ///
        /// - Parameters:
        ///   - notices: What has to be said.
        ///   - room: The room of the window.
        /// - Returns: The rows from the top to the bottom.
        static func rows(of notices: [Notice], in room: Room) -> [Self] {
            zip(notices, room.rows(of: notices))
                .map { notice, box in
                    Self(id: notice, words: room.wordsInToolbar(of: notice), height: box.height)
                }
        }
    }
#endif
