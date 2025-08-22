open class TwitterAuthAPI {
    public let oauth10a: OAuth10aAPI

    public init(session: TwitterAPISession) {
        self.oauth10a = .init(session: session)
    }
}
