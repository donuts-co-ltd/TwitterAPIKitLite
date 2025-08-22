import Foundation

protocol TwitterAPISessionDelegatedJSONTaskDelegate: AnyObject {
    func didFinishQueueInJsonTask(task: TwitterAPISessionDelegatedJSONTask)
}

public class TwitterAPISessionDelegatedJSONTask: TwitterAPISessionDataTask, TwitterAPISessionDelegatedTask {
    public var taskIdentifier: Int {
        self.task.taskIdentifier
    }

    public var currentRequest: URLRequest? {
        self.task.currentRequest
    }

    public var originalRequest: URLRequest? {
        self.task.originalRequest
    }

    public var httpResponse: HTTPURLResponse? {
        self.task.httpResponse
    }

    weak var delegate: TwitterAPISessionDelegatedJSONTaskDelegate?

    public private(set) var error: Error?
    public var data: Data? {
        guard self.completed else { return nil }
        return self.dataChunk
    }

    public private(set) var completed = false

    let task: TwitterAPISessionTask

    private let taskQueue: DispatchQueue
    private var dataChunk: Data = Data()
    private let group = DispatchGroup()

    public init(task: TwitterAPISessionTask) {
        self.task = task

        // Serial queue
        self.taskQueue = DispatchQueue(label: "TwitterAPIClient.task.\(task.taskIdentifier)")
        self.taskQueue.suspend()
    }

    deinit {
        // EXC_BAD_INSTRUCTION will occur if the Dispatch Queue is released while suspended.
        if !completed {
            taskQueue.resume()
        }
    }

    func append(chunk: Data) {
        self.dataChunk.append(chunk)
    }

    func complete(error: Error?) {
        self.error = error
        self.completed = true

        self.group.notify(queue: self.taskQueue) { [weak self] in
            guard let self else { return }
            self.delegate?.didFinishQueueInJsonTask(task: self)
        }
        self.taskQueue.resume()
    }

    private func getResponse() -> TwitterAPIResponse<Data> {
        guard self.completed, let data = self.data else {
            fatalError("Request not completed yet.")
        }

        guard self.error == nil, let httpResponse else {
            return TwitterAPIResponse(
                request: self.currentRequest,
                response: httpResponse,
                data: data,
                result: .failure(.responseFailed(reason: .invalidResponse(error: self.error))),
                rateLimit: nil
            )
        }

        let rateLimit = TwitterRateLimit(header: httpResponse.allHeaderFields)

        guard 200 ..< 300 ~= httpResponse.statusCode else {
            return TwitterAPIResponse(
                request: self.currentRequest,
                response: httpResponse,
                data: data,
                result: .failure(
                    .responseFailed(
                        reason: .unacceptableStatusCode(
                            statusCode: httpResponse.statusCode, error: .init(data: data), rateLimit: rateLimit
                        ))),
                rateLimit: rateLimit
            )
        }

        return TwitterAPIResponse(
            request: self.currentRequest,
            response: httpResponse,
            data: data,
            result: .success(data),
            rateLimit: rateLimit
        )
    }

    private func registerResponseBlock<T>(
        queue: DispatchQueue,
        flatMap transform: @escaping (Data) -> Result<T, TwitterAPIKitError>,
        response block: @escaping ((TwitterAPIResponse<T>) -> Void)
    ) -> Self {
        self.group.enter()
        self.taskQueue.async { [weak self] in
            guard let self else { return }

            let response = self.getResponse().flatMap(transform)

            queue.async { [weak self] in
                guard let self else { return }
                block(response)
                self.group.leave()
            }
        }

        return self
    }

    public func responseData(queue: DispatchQueue, _ block: @escaping (TwitterAPIResponse<Data>) -> Void) -> Self {
        self.registerResponseBlock(queue: queue, flatMap: { .success($0) }, response: block)
    }

    public func responseData(_ block: @escaping (TwitterAPIResponse<Data>) -> Void) -> Self {
        self.responseData(queue: .main, block)
    }

    public func cancel() {
        self.task.cancel()
    }
}
