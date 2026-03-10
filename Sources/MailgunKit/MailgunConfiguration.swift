import Vapor

public struct MailgunConfiguration: Sendable {
    public let apiURL: String
    public let apiKey: String
    public let apiKeyID: String
    public let defaultFrom: String

    public init(apiURL: String, apiKey: String, apiKeyID: String, defaultFrom: String) {
        self.apiURL = apiURL
        self.apiKey = apiKey
        self.apiKeyID = apiKeyID
        self.defaultFrom = defaultFrom
    }
}
