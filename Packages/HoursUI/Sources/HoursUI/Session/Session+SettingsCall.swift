import HoursScreen

extension Session {
    /// Opens the settings beside the figures, or lets their window come to the front.
    ///
    /// A question that is already open stays so.
    ///
    /// - Parameter question: What the settings ask then, or nil to leave them as they are.
    func callSettings(_ question: Place.Question?) {
        let beside = screen.place.beside
        if beside != nil { settingsCalls += 1 }
        if beside == nil || (question != nil && beside != .settings(question)) {
            take(.tap(.settings(question)))
        }
    }
}
