import Vapor

struct MailgunMessage: Content {
    let from: String
    let to: String
    let cc: String?
    let bcc: String?
    let subject: String
    let text: String
    let html: String
}
