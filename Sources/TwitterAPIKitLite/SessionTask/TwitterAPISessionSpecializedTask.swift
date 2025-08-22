import Foundation

protocol TwitterAPISessionSpecializedTask_: TwitterAPISessionDataTask {
    associatedtype Success
    @discardableResult
    func responseObject(
        queue: DispatchQueue,
        _ block: @escaping (TwitterAPIResponse<Success>) -> Void
    ) -> TwitterAPISessionSpecializedTask<Success>
}

public struct TwitterAPISessionSpecializedTask<Success>: TwitterAPISessionSpecializedTask_ {
    public var taskIdentifier: Int {
        self.innerTask.taskIdentifier
    }

    public var currentRequest: URLRequest? {
        self.innerTask.currentRequest
    }

    public var originalRequest: URLRequest? {
        self.innerTask.originalRequest
    }

    public var httpResponse: HTTPURLResponse? {
        self.innerTask.httpResponse
    }

    private let innerTask: TwitterAPISessionDataTask
    private let transform: (Data) throws -> Success

    public init(
        task: TwitterAPISessionDataTask,
        transform: @escaping (Data) throws -> Success
    ) {
        self.innerTask = task
        self.transform = transform
    }

    @discardableResult
    public func responseObject(
        queue: DispatchQueue = .main,
        _ block: @escaping (TwitterAPIResponse<Success>) -> Void
    ) -> TwitterAPISessionSpecializedTask<Success> {
        self.innerTask.responseData(queue: queue) { response in
            let success = response.tryMap(self.transform)
            block(success)
        }
        return self
    }

    @discardableResult
    public func responseData(
        queue: DispatchQueue,
        _ block: @escaping (TwitterAPIResponse<Data>) -> Void
    ) -> TwitterAPISessionSpecializedTask<Success> {
        self.innerTask.responseData(queue: queue, block)
        return self
    }

    @discardableResult
    public func responseData(
        _ block: @escaping (TwitterAPIResponse<Data>) -> Void
    ) -> TwitterAPISessionSpecializedTask<
        Success
    > {
        self.responseData(queue: .main, block)
    }

    public func cancel() {
        self.innerTask.cancel()
    }
}
