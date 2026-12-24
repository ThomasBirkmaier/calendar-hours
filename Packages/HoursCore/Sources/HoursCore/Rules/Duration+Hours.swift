extension Duration {
    private static let secondsInHour = 3_600

    /// Returns a duration of whole hours.
    public static func hours(_ hours: Int) -> Self {
        .seconds(hours * secondsInHour)
    }
}
