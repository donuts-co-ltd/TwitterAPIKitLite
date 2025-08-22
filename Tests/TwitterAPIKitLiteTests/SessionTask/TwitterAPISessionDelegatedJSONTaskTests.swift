import XCTest

@testable import TwitterAPIKitLite

struct DecodableObj: Decodable, Equatable {
    let key: String
}

class TwitterAPISessionDelegatedJSONTaskTests: XCTestCase {
    override func setUpWithError() throws {}

    override func tearDownWithError() throws {}

    func testEXC_BAD_INSTRUCTION() throws {
        // EXC_BAD_INSTRUCTION will occur if the Dispatch Queue is released while suspended.
        let mockTask = MockTwitterAPISessionTask(taskIdentifier: 1)
        _ = TwitterAPISessionDelegatedJSONTask(task: mockTask)
    }
}
