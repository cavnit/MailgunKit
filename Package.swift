// swift-tools-version: 6.1

import PackageDescription

let package = Package(
    name: "mailgun-kit",
    platforms: [
        .macOS(.v15),
    ],
    products: [
        .library(
            name: "MailgunKit",
            targets: ["MailgunKit"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/vapor/vapor.git", from: "4.115.0"),
    ],
    targets: [
        .target(
            name: "MailgunKit",
            dependencies: [
                .product(name: "Vapor", package: "vapor"),
            ]
        ),
        .testTarget(
            name: "MailgunKitTests",
            dependencies: ["MailgunKit"]
        ),
    ]
)
