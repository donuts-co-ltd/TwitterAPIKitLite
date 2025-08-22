import TwitterAPIKitLite
import XCTest

final class TwitterAuthenticationMethodTests: XCTestCase {
    override func setUpWithError() throws {}

    override func tearDownWithError() throws {}

    // MARK: - OAuth10a

    func testOAuth10aInit() throws {
        let oauth10 = TwitterAuthenticationMethod.OAuth10a(
            consumerKey: "ck",
            consumerSecret: "cs",
            oauthToken: "t",
            oauthTokenSecret: "ts"
        )

        XCTAssertEqual(oauth10.consumerKey, "ck")
        XCTAssertEqual(oauth10.consumerSecret, "cs")
        XCTAssertEqual(oauth10.oauthToken, "t")
        XCTAssertEqual(oauth10.oauthTokenSecret, "ts")
    }
}
