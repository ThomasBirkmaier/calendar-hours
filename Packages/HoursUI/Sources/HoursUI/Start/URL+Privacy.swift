import Foundation

extension URL {
    /// The page on the web that says what the app stores, or nil as long as the app names none.
    ///
    /// `PrivacyPolicy` in the `Info.plist` has its address, because no code holds one of the web.
    static var privacyPolicy: URL? {
        let address = Bundle.main.object(forInfoDictionaryKey: "PrivacyPolicy") as? String
        return address.flatMap { URL(string: $0) }
    }
}
