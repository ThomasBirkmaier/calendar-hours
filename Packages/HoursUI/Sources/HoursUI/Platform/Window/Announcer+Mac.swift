#if os(macOS)
    /// Knows what VoiceOver has already said by itself, so that it says nothing twice.
    struct Announcer {
        private var said: Set<String> = []

        /// Returns the texts that have not been said yet, and takes them as said.
        ///
        /// - Parameters:
        ///   - texts: What there is to say now.
        ///   - isAll: Whether every reason to say something can be seen now. One whose text is
        ///     absent then has gone, and it is news when it comes again.
        /// - Returns: The new texts, in the same order.
        mutating func news(in texts: [String], isAll: Bool) -> [String] {
            let news = texts.filter { !said.contains($0) }
            said = isAll ? Set(texts) : said.union(texts)
            return news
        }
    }
#endif
