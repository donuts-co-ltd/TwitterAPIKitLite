import Foundation

public enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"

    public var prefersQueryParameters: Bool {
        switch self {
        case .get, .delete:
            return true
        default:
            return false
        }
    }
}

public enum BodyContentType: String {
    case wwwFormUrlEncoded = "application/x-www-form-urlencoded"
}

public protocol TwitterAPIRequest {
    var method: HTTPMethod { get }
    var baseURLType: TwitterBaseURLType { get }
    var path: String { get }
    var parameters: [String: Any] { get }
    var queryParameters: [String: Any] { get }
    var bodyParameters: [String: Any] { get }
    var bodyContentType: BodyContentType { get }
}

extension TwitterAPIRequest {
    public var baseURLType: TwitterBaseURLType {
        .api
    }

    public var bodyContentType: BodyContentType {
        .wwwFormUrlEncoded
    }

    public var parameters: [String: Any] {
        [:]
    }

    public var queryParameters: [String: Any] {
        if method.prefersQueryParameters {
            return self.parameters
        }
        return [:]
    }

    public var bodyParameters: [String: Any] {
        if !method.prefersQueryParameters {
            return self.parameters
        }
        return [:]
    }
}

extension TwitterAPIRequest {
    func buildRequest(environment: TwitterAPIEnvironment) throws -> URLRequest {
        guard
            var urlComponent = URLComponents(
                url: requestURL(for: environment),
                resolvingAgainstBaseURL: true
            )
        else {
            throw TwitterAPIKitError.requestFailed(reason: .invalidURL(url: ""))
        }
        if !self.queryParameters.isEmpty {
            urlComponent.percentEncodedQueryItems =
                self.queryParameters
                    .sorted(by: { a, b in a.key < b.key })
                    .map { .init(name: $0.urlEncodedString, value: "\($1)".urlEncodedString) }
        }

        var request = URLRequest(url: urlComponent.url!)
        request.httpMethod = method.rawValue

        if !self.bodyParameters.isEmpty {
            switch self.bodyContentType {
            case .wwwFormUrlEncoded:
                request.setValue(self.bodyContentType.rawValue, forHTTPHeaderField: "Content-Type")
                let query = self.bodyParameters.urlEncodedQueryString
                guard let data = query.data(using: .utf8) else {
                    throw TwitterAPIKitError.requestFailed(reason: .cannotEncodeStringToData(string: query))
                }
                request.httpBody = data
            }
        }
        return request
    }

    func requestURL(for environment: TwitterAPIEnvironment) -> URL {
        environment.baseURL(for: self.baseURLType).appendingPathComponent(path)
    }

    var parameterForOAuth: [String: Any] {
        switch self.bodyContentType {
        case .wwwFormUrlEncoded:
            return self.parameters
        }
    }
}

extension TwitterAPIEnvironment {
    fileprivate func baseURL(for type: TwitterBaseURLType) -> URL {
        switch type {
        case .twitter: return twitterURL
        case .api: return apiURL
        case .upload: return uploadURL
        }
    }
}
