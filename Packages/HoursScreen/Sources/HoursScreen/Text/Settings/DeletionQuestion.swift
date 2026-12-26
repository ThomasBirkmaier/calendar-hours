/// What the app asks before it deletes all settings.
public enum DeletionQuestion {
    /// The question.
    public static let title = Wording.Settings.deletionTitle
    /// What the deletion reaches, and what it leaves alone.
    public static let text = Wording.Settings.deletionText
    /// The button after which nothing has changed.
    public static let cancel = Wording.Settings.cancelDeletion
    /// The button that deletes everything.
    public static let confirm = Wording.Settings.confirmDeletion
}
