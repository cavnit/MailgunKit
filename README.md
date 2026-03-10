# MailgunKit

A Mailgun email client for Vapor applications. Supports sending plain and HTML emails, file attachments, and fetching messages/attachments from the Mailgun API.

## Installation

Add MailgunKit to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/cavnit/mailgun-kit.git", from: "0.1.0"),
],
targets: [
    .target(
        name: "App",
        dependencies: [
            .product(name: "MailgunKit", package: "mailgun-kit"),
        ]
    ),
]
```

## Configuration

Configure MailgunKit in your `configure.swift`:

```swift
import MailgunKit

func configure(_ app: Application) throws {
    app.mailgun.configuration = .init(
        apiURL: Environment.get("MAILGUN_URL")!,
        apiKey: Environment.get("MAILGUN_SENDING_KEY")!,
        apiKeyID: Environment.get("MAILGUN_SENDING_KEY_ID")!,
        defaultFrom: Environment.get("MAILGUN_FROM")!
    )
}
```

| Environment Variable     | Description                                                             |
|--------------------------|-------------------------------------------------------------------------|
| `MAILGUN_URL`            | Mailgun API endpoint (e.g. `https://api.mailgun.net/v3/mg.example.com`) |
| `MAILGUN_SENDING_KEY`    | Mailgun API key                                                         |
| `MAILGUN_SENDING_KEY_ID` | Mailgun API key ID (used for fetching messages)                         |
| `MAILGUN_FROM`           | Default sender address (e.g. `App Name <noreply@example.com>`)          |

## Usage

### Send a simple email

```swift
try await app.mailgun.client.send(
    subject: "Welcome",
    htmlContent: "<h1>Hello!</h1>",
    textContent: "Hello!",
    to: MailgunAddress(fullName: "Jane Doe", email: "jane@example.com")
)
```

### Send to multiple recipients with CC/BCC

```swift
try await app.mailgun.client.send(
    subject: "Team Update",
    htmlContent: "<p>Here's the latest.</p>",
    textContent: "Here's the latest.",
    to: [
        MailgunAddress(fullName: "Alice", email: "alice@example.com"),
        MailgunAddress(fullName: "Bob", email: "bob@example.com"),
    ],
    cc: [MailgunAddress(fullName: "Manager", email: "manager@example.com")],
    from: MailgunAddress(fullName: "Notifications", email: "notify@example.com")
)
```

### Send with attachments

```swift
let attachment = MailgunAttachment(
    name: "report.pdf",
    type: "application/pdf",
    byteBuffer: pdfByteBuffer
)

try await app.mailgun.client.send(
    subject: "Monthly Report",
    htmlContent: "<p>Attached.</p>",
    textContent: "Attached.",
    to: [MailgunAddress(fullName: "Jane", email: "jane@example.com")],
    withAttachments: [attachment]
)
```

### Fetch a message or attachment from Mailgun

```swift
let messageResponse = try await app.mailgun.client.fetchMessage(url: messageURL)
let attachmentResponse = try await app.mailgun.client.fetchAttachment(url: attachmentURL)
```

### Using from a Queues job

```swift
func dequeue(_ context: QueueContext, _ payload: Payload) async throws {
    try await context.application.mailgun.client.send(
        subject: payload.subject,
        htmlContent: payload.html,
        textContent: payload.text,
        to: MailgunAddress(fullName: payload.name, email: payload.email)
    )
}
```

## License

MIT
