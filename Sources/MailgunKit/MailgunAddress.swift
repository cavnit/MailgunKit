import Vapor

public struct MailgunAddress: Content, Sendable {
    public let fullName: String
    public let email: String

    public init(fullName: String, email: String) {
        self.fullName = fullName
        self.email = email
    }

    public func toString() -> String {
        return "\(fullName) <\(email)>"
    }
}
