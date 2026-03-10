import Vapor

public struct MailgunAttachment: Sendable {
    public let name: String
    public let type: String
    public let byteBuffer: ByteBuffer

    public init(name: String, type: String, byteBuffer: ByteBuffer) {
        self.name = name
        self.type = type
        self.byteBuffer = byteBuffer
    }
}
