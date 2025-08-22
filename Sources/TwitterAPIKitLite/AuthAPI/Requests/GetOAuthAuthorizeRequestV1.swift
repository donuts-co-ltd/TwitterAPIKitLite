import Foundation

/// https://developer.twitter.com/en/docs/authentication/api-reference/authorize
open class GetOAuthAuthorizeRequestV1: TwitterAPIRequest {
    public let oauthToken: String
    public let forceLogin: Bool?
    public let screenName: String?

    public var method: HTTPMethod {
        .get
    }

    public var path: String {
        "/oauth/authorize"
    }

    open var parameters: [String: Any] {
        var p = [String: Any]()
        p["oauth_token"] = self.oauthToken
        self.forceLogin.map { p["force_login"] = $0 }
        self.screenName.map { p["screen_name"] = $0 }
        return p
    }

    public init(
        oauthToken: String,
        forceLogin: Bool? = .none,
        screenName: String? = .none
    ) {
        self.oauthToken = oauthToken
        self.forceLogin = forceLogin
        self.screenName = screenName
    }
}
