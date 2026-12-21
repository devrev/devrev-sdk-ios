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
            url: "https://github.com/devrev/devrev-sdk-ios/releases/download/v3.0.12/DevRevSDK.xcframework.zip",
            checksum: "c3acb897663c672b1219b45d6fdfc39d7df35c5a97bd4ac453c933e64ad86c17"
        )
    ]
)
