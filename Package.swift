// swift-tools-version:5.7

import PackageDescription

let package = Package(
    name: "DevRevSDK",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "DevRevSDK",
            targets: [
                "DevRevSDK",
            ]
        ),
    ],
    targets: [
        .binaryTarget(
            name: "DevRevSDK",
            url: "https://github.com/devrev/devrev-sdk-ios/releases/download/v3.0.9/DevRevSDK.xcframework.zip",
            checksum: "1d6ce7a5cb029851bb5041e77597a355bcc9954b952dd97c30bb8339a4ccac5b"
        )
    ]
)
