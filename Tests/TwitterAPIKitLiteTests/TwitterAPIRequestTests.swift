import XCTest

@testable import TwitterAPIKitLite

class TwitterAPIRequestTests: XCTestCase {
    private struct MockTwitterAPIRequest: TwitterAPIRequest {
        var method: HTTPMethod = .get
        var path: String = "/mock"
        var parameters: [String: Any]
        var baseURLType: TwitterBaseURLType = .api
        var bodyContentType: BodyContentType = .wwwFormUrlEncoded
    }

    private struct MockTwitterAPIQueryAndBodyRequest: TwitterAPIRequest {
        var method: HTTPMethod = .get
        var path: String = "/mock"
        var queryParameters: [String: Any]
        var bodyParameters: [String: Any]
        var baseURLType: TwitterBaseURLType = .api
        var bodyContentType: BodyContentType = .wwwFormUrlEncoded
    }

    private let env = TwitterAPIEnvironment(
        apiURL: .init(string: "https://api.example.com")!,
        uploadURL: .init(string: "https://upload.example.com")!
    )

    override func setUpWithError() throws {}

    override func tearDownWithError() throws {}

    func testRequestURL() throws {
        XCTContext.runActivity(named: "api") { _ in
            let req = MockTwitterAPIRequest(parameters: ["key": "value"], baseURLType: .api)
            XCTAssertEqual(req.requestURL(for: self.env).absoluteString, "https://api.example.com/mock")
        }

        XCTContext.runActivity(named: "upload") { _ in
            let req = MockTwitterAPIRequest(parameters: ["key": "value"], baseURLType: .upload)
            XCTAssertEqual(req.requestURL(for: self.env).absoluteString, "https://upload.example.com/mock")
        }
    }

    func testParameterForOAuth() throws {
        XCTContext.runActivity(named: "wwwFormUrlEncoded") { _ in
            let req = MockTwitterAPIRequest(parameters: ["key": "value"], bodyContentType: .wwwFormUrlEncoded)
            XCTAssertEqual(req.parameterForOAuth as! [String: String], ["key": "value"])
        }
    }

    func testParameterByMethods() throws {
        // 🥓 = F0 9F A5 93

        try XCTContext.runActivity(named: "GET") { _ in
            let req = MockTwitterAPIRequest(
                method: .get,
                parameters: ["key": "value,🥓"]
            )

            XCTAssertEqual(req.queryParameters as! [String: String], ["key": "value,🥓"])
            XCTAssertEqual(req.bodyParameters as! [String: String], [:])

            let urlReq = try req.buildRequest(environment: self.env)

            XCTAssertEqual(urlReq.httpMethod, "GET")
            XCTAssertEqual(urlReq.url?.query, "key=value%2C%F0%9F%A5%93")
            XCTAssertNil(urlReq.httpBody)
        }

        try XCTContext.runActivity(named: "POST") { _ in
            let req = MockTwitterAPIRequest(
                method: .post,
                parameters: ["key": "value,🥓"]
            )

            XCTAssertEqual(req.queryParameters as! [String: String], [:])
            XCTAssertEqual(req.bodyParameters as! [String: String], ["key": "value,🥓"])

            let urlReq = try req.buildRequest(environment: self.env)

            XCTAssertEqual(urlReq.httpMethod, "POST")
            XCTAssertNil(urlReq.url?.query)
            XCTAssertEqual(String(data: urlReq.httpBody!, encoding: .utf8)!, "key=value%2C%F0%9F%A5%93")
        }

        try XCTContext.runActivity(named: "PUT") { _ in
            let req = MockTwitterAPIRequest(
                method: .put,
                parameters: ["key": "value,🥓"]
            )

            XCTAssertEqual(req.queryParameters as! [String: String], [:])
            XCTAssertEqual(req.bodyParameters as! [String: String], ["key": "value,🥓"])

            let urlReq = try req.buildRequest(environment: self.env)

            XCTAssertEqual(urlReq.httpMethod, "PUT")
            XCTAssertNil(urlReq.url?.query)
            XCTAssertEqual(String(data: urlReq.httpBody!, encoding: .utf8)!, "key=value%2C%F0%9F%A5%93")
        }

        try XCTContext.runActivity(named: "DELETE") { _ in
            let req = MockTwitterAPIRequest(
                method: .delete,
                parameters: ["key": "value,🥓"]
            )

            XCTAssertEqual(req.queryParameters as! [String: String], ["key": "value,🥓"])
            XCTAssertEqual(req.bodyParameters as! [String: String], [:])

            let urlReq = try req.buildRequest(environment: self.env)

            XCTAssertEqual(urlReq.httpMethod, "DELETE")
            XCTAssertEqual(urlReq.url?.query, "key=value%2C%F0%9F%A5%93")
            XCTAssertNil(urlReq.httpBody)
        }
    }

    func testURLQueryPercentEncode() throws {
        let req = MockTwitterAPIRequest(
            method: .get,
            parameters: [
                "☃": "1970-01-01T00:01:00Z",
                "key": "v a l u e",
                "キー": "値",
            ]
        )

        let urlReq = try req.buildRequest(environment: self.env)

        XCTAssertEqual(
            urlReq.url?.query, #"key=v%20a%20l%20u%20e&%E2%98%83=1970-01-01T00%3A01%3A00Z&%E3%82%AD%E3%83%BC=%E5%80%A4"#
        )
    }

    func testBodyAndQueryParameter() throws {
        let req = MockTwitterAPIQueryAndBodyRequest(
            method: .post,
            queryParameters: ["key": "value,🥓"],
            bodyParameters: ["body": "あ"]
        )

        XCTAssertEqual(req.parameters as! [String: String], [:])
        XCTAssertEqual(req.queryParameters as! [String: String], ["key": "value,🥓"])
        XCTAssertEqual(req.bodyParameters as! [String: String], ["body": "あ"])

        let urlReq = try req.buildRequest(environment: self.env)

        XCTAssertEqual(urlReq.httpMethod, "POST")
        XCTAssertEqual(urlReq.url?.query, "key=value%2C%F0%9F%A5%93")
        XCTAssertEqual(String(data: urlReq.httpBody!, encoding: .utf8)!, "body=%E3%81%82")
    }

    func testBodyContentType() throws {
        try XCTContext.runActivity(named: "wwwFormUrlEncoded") { _ in

            let req = try MockTwitterAPIRequest(
                method: .post,
                parameters: ["key": "value,🥓"],
                bodyContentType: .wwwFormUrlEncoded
            ).buildRequest(environment: self.env)

            let body = String(data: req.httpBody!, encoding: .utf8)

            XCTAssertEqual(body, "key=value%2C%F0%9F%A5%93")
        }
    }
}
