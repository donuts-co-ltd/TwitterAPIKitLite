import TwitterAPIKitLite
import XCTest

class TwitterAuthAPITests: XCTestCase {
    var client: TwitterAuthAPI!

    override func setUpWithError() throws {
        let config = URLSessionConfiguration.default
        config.protocolClasses = [MockURLProtocol.self]

        self.client =
            TwitterAPIClient(
                .oauth10a(.init(consumerKey: "", consumerSecret: "", oauthToken: "", oauthTokenSecret: "")),
                configuration: config
            ).auth
    }

    override func tearDownWithError() throws {
        MockURLProtocol.cleanup()
    }

    func testMakeOAuthAuthorizeURL() throws {
        let url = self.client.oauth10a.makeOAuthAuthorizeURL(
            .init(oauthToken: "token", forceLogin: true, screenName: "name")
        )
        XCTAssertEqual(
            url?.absoluteString,
            "https://api.twitter.com/oauth/authorize?force_login=true&oauth_token=token&screen_name=name"
        )
    }
}
