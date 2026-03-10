import Vapor

public enum MailgunError: Error, AbortError {
    case sendingFailed
    case noToAddresses

    public var status: HTTPResponseStatus {
        switch self {
        case .sendingFailed:
            return .internalServerError
        case .noToAddresses:
            return .badRequest
        }
    }

    public var reason: String {
        switch self {
        case .sendingFailed:
            return "Failed to send email via Mailgun"
        case .noToAddresses:
            return "No recipient addresses provided"
        }
    }
}
