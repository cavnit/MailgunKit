import Foundation

enum MailgunMultipartField {
    case string(name: String, value: String)
    case file(fileName: String, fileType: String, fileData: Data)
}
