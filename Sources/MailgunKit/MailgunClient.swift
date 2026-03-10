import Vapor

public struct MailgunClient: Sendable {
    let client: any Client
    let logger: Logger
    let configuration: MailgunConfiguration

    public func send(
        subject: String,
        htmlContent: String,
        textContent: String,
        to: MailgunAddress
    ) async throws {
        let message: MailgunMessage = MailgunMessage(
            from: configuration.defaultFrom,
            to: to.toString(),
            cc: nil,
            bcc: nil,
            subject: subject,
            text: textContent,
            html: htmlContent
        )

        let response: ClientResponse = try await client.post(
            "\(configuration.apiURL)/messages",
            headers: [:]
        ) { req in
            req.headers.basicAuthorization = BasicAuthorization(
                username: "api",
                password: configuration.apiKey
            )
            try req.content.encode(message, as: .urlEncodedForm)
        }

        if response.status != .created, response.status != .ok {
            throw MailgunError.sendingFailed
        }
    }

    public func send(
        subject: String,
        htmlContent: String,
        textContent: String,
        to: [MailgunAddress],
        cc: [MailgunAddress] = [],
        bcc: [MailgunAddress] = [],
        from: MailgunAddress? = nil,
        withAttachments attachments: [MailgunAttachment] = []
    ) async throws {
        guard to.count > 0 else {
            throw MailgunError.noToAddresses
        }

        let fromString: String = from?.toString() ?? configuration.defaultFrom

        let response: ClientResponse = try await client.post(
            "\(configuration.apiURL)/messages",
            headers: [:]
        ) { req in
            req.headers.basicAuthorization = BasicAuthorization(
                username: "api",
                password: configuration.apiKey
            )

            var fields: [MailgunMultipartField] = []
            fields.append(.string(name: "from", value: fromString))
            fields.append(.string(name: "to", value: to.map { $0.toString() }.joined(separator: ",")))
            if !cc.isEmpty {
                fields.append(.string(name: "cc", value: cc.map { $0.toString() }.joined(separator: ",")))
            }
            if !bcc.isEmpty {
                fields.append(.string(name: "bcc", value: bcc.map { $0.toString() }.joined(separator: ",")))
            }
            fields.append(.string(name: "subject", value: subject))
            fields.append(.string(name: "text", value: textContent))
            fields.append(.string(name: "html", value: htmlContent))
            for attachment in attachments {
                fields.append(
                    .file(
                        fileName: attachment.name,
                        fileType: attachment.type,
                        fileData: Data(buffer: attachment.byteBuffer, byteTransferStrategy: .automatic)
                    )
                )
            }

            let (body, contentType): (ByteBuffer, HTTPMediaType) = createMultipartFormData(from: fields)
            req.body = body
            req.headers.contentType = contentType
        }

        if response.status != .created, response.status != .ok {
            throw MailgunError.sendingFailed
        }
    }

    public func fetchMessage(url: String) async throws -> ClientResponse {
        try await client.get(URI(string: url), headers: [:]) { req in
            req.headers.basicAuthorization = BasicAuthorization(
                username: configuration.apiKeyID,
                password: configuration.apiKey
            )
        }
    }

    public func fetchAttachment(url: String) async throws -> ClientResponse {
        try await client.get(URI(string: url), headers: [:]) { req in
            req.headers.basicAuthorization = BasicAuthorization(
                username: configuration.apiKeyID,
                password: configuration.apiKey
            )
        }
    }

    private func createMultipartFormData(from fields: [MailgunMultipartField]) -> (ByteBuffer, HTTPMediaType) {
        let boundary: String = UUID().uuidString
        var buffer: ByteBuffer = ByteBuffer()

        for field in fields {
            switch field {
            case .file(let fileName, let fileType, let fileData):
                buffer.writeString("--\(boundary)\r\n")
                buffer.writeString("Content-Disposition: form-data; name=\"attachment\"; filename=\"\(fileName)\"\r\n")
                buffer.writeString("Content-Type: \(fileType)\r\n\r\n")
                buffer.writeData(fileData)
                buffer.writeString("\r\n")
            case .string(let name, let value):
                buffer.writeString("--\(boundary)\r\n")
                buffer.writeString("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n")
                buffer.writeString("\(value)\r\n")
            }
        }

        buffer.writeString("--\(boundary)--\r\n")

        let mediaType: HTTPMediaType = HTTPMediaType(
            type: "multipart",
            subType: "form-data",
            parameters: ["boundary": boundary]
        )

        return (buffer, mediaType)
    }
}
