import Foundation

open class TwitterAPISession {
    public private(set) var auth: TwitterAuthenticationMethod
    public let session: URLSession
    public let environment: TwitterAPIEnvironment
    let sessionDelegate = TwitterAPISessionDelegate()
    public init(
        auth: TwitterAuthenticationMethod,
        configuration: URLSessionConfiguration,
        environment: TwitterAPIEnvironment
    ) {
        self.auth = auth
        self.session = URLSession(configuration: configuration, delegate: self.sessionDelegate, delegateQueue: nil)
        self.environment = environment
    }

    deinit {
        session.invalidateAndCancel()
    }

    public func send(_ request: TwitterAPIRequest) -> TwitterAPISessionDataTask {
        do {
            let urlRequest: URLRequest = try tryBuildURLRequest(request)
            let task = self.session.dataTask(with: urlRequest)
            return self.sessionDelegate.appendAndResume(task: task)
        } catch {
            return TwitterAPIFailedTask(.init(error: error))
        }
    }

    private func tryBuildURLRequest(_ request: TwitterAPIRequest) throws -> URLRequest {
        var urlRequest = try request.buildRequest(environment: self.environment)

        switch self.auth {
        case let .oauth(
            consumerKey: consumerKey,
            consumerSecret: consumerSecret,
            oauthToken: oauthToken,
            oauthTokenSecret: oauthTokenSecret
        ):
            let authHeader = authorizationHeader(
                for: request.method,
                url: request.requestURL(for: self.environment),
                parameters: request.parameterForOAuth,
                consumerKey: consumerKey,
                consumerSecret: consumerSecret,
                oauthToken: oauthToken,
                oauthTokenSecret: oauthTokenSecret
            )
            urlRequest.setValue(authHeader, forHTTPHeaderField: "Authorization")

        case let .oauth10a(oauth10a):
            let authHeader = authorizationHeader(
                for: request.method,
                url: request.requestURL(for: self.environment),
                parameters: request.parameterForOAuth,
                consumerKey: oauth10a.consumerKey,
                consumerSecret: oauth10a.consumerSecret,
                oauthToken: oauth10a.oauthToken,
                oauthTokenSecret: oauth10a.oauthTokenSecret
            )
            urlRequest.setValue(authHeader, forHTTPHeaderField: "Authorization")

        case let .basic(apiKey: apiKey, apiSecretKey: apiSecretKey):

            let credential = "\(apiKey):\(apiSecretKey)"
            guard let credentialData = credential.data(using: .utf8) else {
                throw TwitterAPIKitError.requestFailed(reason: .cannotEncodeStringToData(string: credential))
            }
            let credentialBase64 = credentialData.base64EncodedString(options: [])
            let basicAuth = "Basic \(credentialBase64)"
            urlRequest.setValue(basicAuth, forHTTPHeaderField: "Authorization")

        case .none: break
        }

        return urlRequest
    }
}
