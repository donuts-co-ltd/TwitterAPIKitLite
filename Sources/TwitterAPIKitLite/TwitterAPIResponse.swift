import Foundation

public struct TwitterAPIResponse<Success> {
    public let request: URLRequest?
    public let response: HTTPURLResponse?

    public let data: Data?
    public let result: Result<Success, TwitterAPIKitError>
    public let rateLimit: TwitterRateLimit?

    public var success: Success? { self.result.success }
    public var error: TwitterAPIKitError? { self.result.error }
    public var isError: Bool { self.error != nil }

    public init(
        request: URLRequest?,
        response: HTTPURLResponse?,
        data: Data?,
        result: Result<Success, TwitterAPIKitError>,
        rateLimit: TwitterRateLimit?
    ) {
        self.request = request
        self.response = response
        self.data = data
        self.result = result
        self.rateLimit = rateLimit
    }
}

extension TwitterAPIResponse {
    public func flatMap<NewSuccess>(_ transform: (Success) -> Result<NewSuccess, TwitterAPIKitError>)
        -> TwitterAPIResponse<NewSuccess> {
        .init(
            request: self.request,
            response: self.response,
            data: self.data,
            result: self.result.flatMap(transform),
            rateLimit: self.rateLimit
        )
    }

    public func tryMap<NewSuccess>(_ transform: (Success) throws -> NewSuccess) -> TwitterAPIResponse<NewSuccess> {
        let nextResult: Result<NewSuccess, TwitterAPIKitError> = self.result.flatMap { data in
            let r: Result<NewSuccess, Error> = .init {
                try transform(data)
            }
            return r.mapError { TwitterAPIKitError(error: $0) }
        }
        return .init(
            request: self.request,
            response: self.response,
            data: self.data,
            result: nextResult,
            rateLimit: self.rateLimit
        )
    }
}
