import XCTest

@testable import TwitterAPIKitLite

private class GetTwitterReqeust: TwitterAPIRequest {
    var method: HTTPMethod { .get }
    var path: String { "/get.json" }
    var parameters: [String: Any] {
        ["hoge": "😀"] // = %F0%9F%98%80
    }
}

private class PostTwitterReqeust: TwitterAPIRequest {
    var method: HTTPMethod { .post }
    var path: String { "/post.json" }
    var parameters: [String: Any] {
        ["hoge": "😀"] // = %F0%9F%98%80
    }
}

private class EmptyRequest: TwitterAPIRequest {
    var method: HTTPMethod { .get }
    var path: String { "/empty.json" }
    var parameters: [String: Any] {
        [:]
    }
}

class TwitterAPISessionTests: XCTestCase {
    private let environment = TwitterAPIEnvironment(
        twitterURL: URL(string: "https://twitter.example.com")!,
        apiURL: URL(string: "https://api.example.com")!,
        uploadURL: URL(string: "https://upload.example.com")!
    )

    lazy var session: TwitterAPISession = {
        let config = URLSessionConfiguration.default
        config.protocolClasses = [MockURLProtocol.self]

        return TwitterAPISession(
            auth: .oauth10a(.init(consumerKey: "", consumerSecret: "", oauthToken: "", oauthTokenSecret: "")),
            configuration: config,
            environment: self.environment
        )
    }()

    override func setUpWithError() throws {}

    override func tearDownWithError() throws {
        MockURLProtocol.cleanup()
    }

    func testGET() throws {
        MockURLProtocol.requestAssert = { request in
            XCTAssertEqual(request.httpMethod, "GET")
            XCTAssertEqual(request.url?.absoluteString, "https://api.example.com/get.json?hoge=%F0%9F%98%80")
            XCTAssertNil(request.httpBody)
        }

        let exp = expectation(description: "")
        self.session.send(GetTwitterReqeust()).responseData(queue: .main) { _ in
            exp.fulfill()
        }
        wait(for: [exp], timeout: 10)
    }

    func testPOST() throws {
        MockURLProtocol.requestAssert = { request in
            XCTAssertEqual(request.httpMethod, "POST")
            XCTAssertEqual(request.url?.absoluteString, "https://api.example.com/post.json")
            XCTAssertNil(request.httpBody)
            let data = try! Data(reading: request.httpBodyStream!)
            let body = String(data: data, encoding: .utf8)!
            XCTAssertEqual(body, "hoge=%F0%9F%98%80")
        }

        let exp = expectation(description: "")
        self.session.send(PostTwitterReqeust()).responseData(queue: .main) { _ in
            exp.fulfill()
        }
        wait(for: [exp], timeout: 10)
    }

    func testEmpty() throws {
        MockURLProtocol.requestAssert = { request in
            XCTAssertEqual(request.httpMethod, "GET")
            XCTAssertEqual(request.url?.absoluteString, "https://api.example.com/empty.json")
            XCTAssertNil(request.httpBody)
        }

        let exp = expectation(description: "")
        self.session.send(EmptyRequest()).responseData(queue: .main) { _ in
            exp.fulfill()
        }
        wait(for: [exp], timeout: 10)
    }

    // MARK: - Auth

    func testBasicAuth() throws {
        let config = URLSessionConfiguration.default
        config.protocolClasses = [MockURLProtocol.self]

        let session = TwitterAPISession(
            auth: .basic(apiKey: "api_key", apiSecretKey: "api_secret_key"),
            configuration: config,
            environment: environment
        )

        MockURLProtocol.requestAssert = { request in
            XCTAssertEqual(request.allHTTPHeaderFields?["Authorization"], "Basic YXBpX2tleTphcGlfc2VjcmV0X2tleQ==")
        }

        let exp = expectation(description: "")
        session.send(GetTwitterReqeust()).responseData(queue: .main) { _ in
            exp.fulfill()
        }
        wait(for: [exp], timeout: 10)
    }

    func testNoneAuth() throws {
        let config = URLSessionConfiguration.default
        config.protocolClasses = [MockURLProtocol.self]

        let session = TwitterAPISession(
            auth: .none,
            configuration: config,
            environment: environment
        )

        MockURLProtocol.requestAssert = { request in
            XCTAssertNil(request.allHTTPHeaderFields?["Authorization"])
        }

        let exp = expectation(description: "")
        session.send(GetTwitterReqeust()).responseData(queue: .main) { _ in
            exp.fulfill()
        }
        wait(for: [exp], timeout: 10)
    }

    func testOAuth10aAuth() throws {
        let config = URLSessionConfiguration.default
        config.protocolClasses = [MockURLProtocol.self]
        let session = TwitterAPISession(
            auth: .oauth10a(.init(consumerKey: "", consumerSecret: "", oauthToken: "", oauthTokenSecret: "")),
            configuration: config,
            environment: environment
        )

        MockURLProtocol.requestAssert = { request in
            XCTAssertNotNil(request.allHTTPHeaderFields?["Authorization"])
        }

        let exp = expectation(description: "")
        session.send(GetTwitterReqeust()).responseData(queue: .main) { _ in
            exp.fulfill()
        }
        wait(for: [exp], timeout: 10)
    }
}

extension Data {
    init(reading input: InputStream) throws {
        self.init()
        input.open()
        defer {
            input.close()
        }

        let bufferSize = 1024
        let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: bufferSize)
        defer {
            buffer.deallocate()
        }
        while input.hasBytesAvailable {
            let read = input.read(buffer, maxLength: bufferSize)
            if read < 0 {
                // Stream error occured
                throw input.streamError!
            } else if read == 0 {
                // EOF
                break
            }
            self.append(buffer, count: read)
        }
    }
}
