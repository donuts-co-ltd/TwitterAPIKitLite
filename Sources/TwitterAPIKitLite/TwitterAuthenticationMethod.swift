import Foundation

public enum TwitterAuthenticationMethod {
    case none

    @available(*, deprecated, renamed: "oauth10a")
    case oauth(
        consumerKey: String,
        consumerSecret: String,
        oauthToken: String?,
        oauthTokenSecret: String?
    )
    /// Use the token created by "3-legged OAuth flow".
    case oauth10a(OAuth10a)

    case basic(apiKey: String, apiSecretKey: String)
}

extension TwitterAuthenticationMethod {
    public struct OAuth10a: Codable {
        public var consumerKey: String
        public var consumerSecret: String
        public var oauthToken: String?
        public var oauthTokenSecret: String?

        public init(
            consumerKey: String,
            consumerSecret: String,
            oauthToken: String?,
            oauthTokenSecret: String?
        ) {
            self.consumerKey = consumerKey
            self.consumerSecret = consumerSecret
            self.oauthToken = oauthToken
            self.oauthTokenSecret = oauthTokenSecret
        }
    }
}
