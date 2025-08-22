import XCTest

@testable import TwitterAPIKitLite

class TwitterAPISessionSpecializedTaskTests: XCTestCase {
    override func setUpWithError() throws {}

    override func tearDownWithError() throws {}

    func test() throws {
        let mockTask = MockTwitterAPISessionDataTask(
            data: Data("hoge".utf8), taskIdentifier: 10, currentRequest: nil, originalRequest: nil, httpResponse: nil
        )

        let task = TwitterAPISessionSpecializedTask(task: mockTask) { data in
            String(data: data, encoding: .utf8)!
        }

        let exp = expectation(description: "")
        exp.expectedFulfillmentCount = 2
        task.responseObject(queue: .main) { response in
            XCTAssertEqual(response.success, "hoge")
            exp.fulfill()
        }.responseData { response in
            XCTAssertEqual(response.success, Data("hoge".utf8))
            exp.fulfill()
        }

        wait(for: [exp], timeout: 100)
    }
}
