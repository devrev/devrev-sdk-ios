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
            url: "https://github.com/devrev/devrev-sdk-ios/releases/download/v3.0.10/DevRevSDK.xcframework.zip",
            checksum: "06120c4615a9d6c9cd9c333fd39d4c44cfbc609a08009b200d56235afe01f2c3"
        )
    ]
)
