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
            url: "https://github.com/devrev/devrev-sdk-ios/releases/download/v3.0.11/DevRevSDK.xcframework.zip",
            checksum: "82c8e93caff1d9179cae3cfa085d5c69c0501aa5c41cb2346bb0b478c3e5dd66"
        )
    ]
)
