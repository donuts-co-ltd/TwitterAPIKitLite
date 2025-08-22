import Foundation

public struct TwitterAPIFailedTask: TwitterAPISessionDataTask, TwitterAPISessionTask {
    public let error: TwitterAPIKitError

    public init(_ error: TwitterAPIKitError) {
        self.error = error
    }

    public let taskIdentifier: Int = -1
    public let currentRequest: URLRequest? = nil
    public let originalRequest: URLRequest? = nil
    public let httpResponse: HTTPURLResponse? = nil

    public func responseData(
        queue: DispatchQueue,
        _ block: @escaping (TwitterAPIResponse<Data>) -> Void
    ) -> TwitterAPIFailedTask {
        queue.async {
            block(
                TwitterAPIResponse<Data>(
                    request: nil,
                    response: nil,
                    data: nil,
                    result: .failure(self.error),
                    rateLimit: nil
                )
            )
        }
        return self
    }

    @discardableResult
    public func responseData(
        _ block: @escaping (TwitterAPIResponse<Data>) -> Void
    ) -> TwitterAPIFailedTask {
        self.responseData(queue: .main, block)
    }

    public func cancel() {}
}
