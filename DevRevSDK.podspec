Pod::Spec.new do |spec|
  spec.name = "DevRevSDK"
  spec.version = "3.0.11"
  spec.summary = "DevRev SDK, used for integrating DevRev services into your iOS app."
  spec.homepage = "https://devrev.ai"
  spec.license = "Apache 2.0"
  spec.author = { "DevRev" => "support@devrev.ai" }
  spec.platform = :ios, "15.0"
  spec.source = {
    http: "https://github.com/devrev/devrev-sdk-ios/releases/download/v3.0.11/DevRevSDK.xcframework.zip",
    type: :zip,
    headers: [
      "Accept: application/octet-stream",
    ],
 }
  spec.vendored_frameworks = "DevRevSDK.xcframework"
end
