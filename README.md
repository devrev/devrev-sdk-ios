# DevRev SDK for iOS
DevRev SDK, used for integrating DevRev services into your iOS app.

- [DevRev SDK for iOS](#devrev-sdk-for-ios)
	- [Quickstart](#quickstart)
		- [Requirements](#requirements)
		- [Integration](#integration)
			- [Swift Package Manager (Recommended)](#swift-package-manager-recommended)
			- [CocoaPods](#cocoapods)
		- [Set up the DevRev SDK](#set-up-the-devrev-sdk)
			- [Update the feature configuration](#update-the-feature-configuration)
			- [Feature configuration reference](#feature-configuration-reference)
				- [Configuration caching](#configuration-caching)
				- [Support widget theme options](#support-widget-theme-options)
	- [Features](#features)
		- [Identification](#identification)
			- [Identify an unverified user](#identify-an-unverified-user)
			- [Identify a verified user](#identify-a-verified-user)
				- [Generate an AAT](#generate-an-aat)
				- [Exchange your AAT for a session token](#exchange-your-aat-for-a-session-token)
				- [Identify the verified user](#identify-the-verified-user)
			- [Update the user](#update-the-user)
			- [Logout](#logout)
			- [Identity model](#identity-model)
				- [Properties](#properties)
				- [User traits](#user-traits)
				- [Organization traits](#organization-traits)
				- [Account traits](#account-traits)
		- [Support chat](#support-chat)
			- [UIKit](#uikit)
			- [SwiftUI](#swiftui)
		- [Create a new support conversation](#create-a-new-support-conversation)
		- [New conversation closure](#new-conversation-closure)
		- [In-app link handling](#in-app-link-handling)
		- [Dynamic theme configuration](#dynamic-theme-configuration)
		- [PLuG article search filters](#plug-article-search-filters)
		- [Analytics](#analytics)
		- [Session analytics](#session-analytics)
			- [Opt in or out](#opt-in-or-out)
			- [Session recording](#session-recording)
			- [Session properties](#session-properties)
			- [Masking sensitive data](#masking-sensitive-data)
			- [Custom masking provider](#custom-masking-provider)
			- [User interaction tracking](#user-interaction-tracking)
			- [Timers](#timers)
			- [Capture errors](#capture-errors)
			- [Track screens](#track-screens)
			- [Network observability](#network-observability)
				- [Network observability reference](#network-observability-reference)
				- [Remote configuration on DevRev portal (Coming soon)](#remote-configuration-on-devrev-portal-coming-soon)
		- [Push notifications](#push-notifications)
			- [Configuration](#configuration)
			- [Register for push notifications](#register-for-push-notifications)
			- [Unregister from push notifications](#unregister-from-push-notifications)
			- [Handle push notifications](#handle-push-notifications)
	- [Sample app](#sample-app)
	- [Troubleshooting](#troubleshooting)
	- [Migration guide](#migration-guide)

## Quickstart

### Requirements

- Xcode 16.0 or later (latest stable version available on the App Store).
- Swift 5.9 or later.
- The minimum deployment target should be 15.0.
- Recommended: An SSH key configured locally and registered with [GitHub](https://docs.github.com/en/github/authenticating-to-github/connecting-to-github-with-ssh).

### Integration
The DevRev SDK can be integrated using either Swift Package Manager (SPM) or CocoaPods.

> [!CAUTION]
> We recommend integrating the DevRev SDK using Swift Package Manager and SSH. CocoaPods is in [maintenance mode](https://blog.cocoapods.org/CocoaPods-Support-Plans/) since August 2024 and will be [deprecated in the future](https://blog.cocoapods.org/CocoaPods-Specs-Repo/).

#### Swift Package Manager (Recommended)

To integrate the DevRev SDK into your project using SPM:

1. Open your project in Xcode and go to the **Add Package Dependency**.
2. Enter the DevRev SDK URL under **Enter Package URL**:
	- For SSH: `git@github.com:devrev/devrev-sdk-ios.git` (recommended)
	- For HTTPS: https://github.com/devrev/devrev-sdk-ios
3. In the **Build Phases** section of your app target, locate the **Link Binary With Libraries** phase and confirm that `DevRevSDK` is linked. If not, add it by clicking **+** and selecting `DevRevSDK` from the list.

Now you should be able to import and use the DevRev SDK in your project.

#### CocoaPods

To integrate the DevRev SDK using CocoaPods:

1. Add the following to your `Podfile`:
	```ruby
	pod 'DevRevSDK', '~> <VERSION>'
	```
2. Run `pod install` in your project directory.

This will install the DevRev SDK in your project, making it ready for use.

### Set up the DevRev SDK

1. Open the DevRev web app at [https://app.devrev.ai](https://app.devrev.ai) and go to the **Settings** page.
2. Under **PLuG settings** copy the value under **Your unique App ID**.
3. Configure the DevRev SDK in your app using the obtained credentials.

> [!CAUTION]
> The DevRev SDK must be configured before you can use any of its features.

The SDK becomes ready for use once the configuration API is executed. Remote configuration is fetched from the backend and cached locally. On subsequent launches, you can use the cached configuration to avoid a network round-trip and speed up cold start (see [Configuration caching](#configuration-caching)).

```swift
DevRev.configure(appID:)
```

To provide a feature configuration during setup, call the overload that accepts it:

```swift
DevRev.configure(appID:featureConfiguration:)
```

For default behavior, call the simpler overload:

```swift
DevRev.configure(appID: "abcdefg12345")
```

To customize behavior such as frame capture, auto-start recording, configuration caching, or theme preferences, pass a `FeatureConfiguration` instance:

```swift
DevRev.configure(
	appID: "abcdefg12345",
	featureConfiguration: FeatureConfiguration(
		enableFrameCapture: false,
		autoStartRecording: false,
		remoteConfigFetchType: .fetchAtStart,
		supportWidgetTheme: .systemDefault,
		enableSupportChatStreaming: false
	)
)
```

#### Update the feature configuration

You can adjust the feature configuration without reconfiguring the SDK:

```swift
DevRev.updateFeatureConfiguration(
	FeatureConfiguration(
		enableFrameCapture: true,
		autoStartRecording: true,
		remoteConfigFetchType: .fetchAtStart,
		supportWidgetTheme: .systemDefault,
		enableSupportChatStreaming: false
	)
)
```

#### Feature configuration reference

`FeatureConfiguration` controls how the SDK behaves both during initial setup and when calling `DevRev.updateFeatureConfiguration(_:)`.

```swift
let configuration = FeatureConfiguration.default
```

| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `enableFrameCapture` | `Bool` | `true` | Enables the screen capture pipeline used by session replay. |
| `autoStartRecording` | `Bool` | `true` | Automatically starts recording after the SDK finishes remote configuration (or when using cached config). |
| `remoteConfigFetchType` | `RemoteConfigFetchType` | `.fetchAtStart` | Controls when the SDK fetches its remote configuration and identifies the user: `.fetchAtStart`, `.fetchAtEnd`, or `.useCachedConfig`. See [Configuration caching](#configuration-caching). |
| `supportWidgetTheme` | `SupportWidgetTheme` | `.systemDefault` | Controls the appearance of the in-app support widget, including dynamic theme behavior. |
| `enableSupportChatStreaming` | `Bool` | `false` | When `true`, enables real-time AI agent response streaming in PLuG conversations (WebSocket streaming, optimistic UI, animated text). |
| `supportWidgetArticleSearchFilters` | `ArticleSearchFilters?` | `nil` | Optional filters for PLuG article search (widget and CMDK). Applied automatically when the support widget is ready. |
| `maskAllTextByDefault` | `Bool` | `false` | When `true`, every view that displays text — including labels, buttons, and SwiftUI `Text` views — is automatically masked in session recordings. When `false` (the default), only text input fields (`UITextField`, `UITextView`) are auto-masked. |
| `networkObservability` | `NetworkObservabilityConfiguration?` | `nil` | Optional configuration for capturing network requests in session replays. Pass `nil` (the default) to leave network observability off. See [Network observability](#network-observability). |

Use the designated initializer to override any combination of options:

```swift
let configuration = FeatureConfiguration(
	enableFrameCapture: false,
	autoStartRecording: false,
	remoteConfigFetchType: .fetchAtEnd,
	supportWidgetTheme: .systemDefault,
	enableSupportChatStreaming: true,
	supportWidgetArticleSearchFilters: myFilters,
	maskAllTextByDefault: true
)
```

When you only need to toggle frame capture while preserving the current runtime values for other options, use the convenience initializer:

```swift
DevRev.updateFeatureConfiguration(
	.init(withShouldEnableFrameCapture: false)
)
```

When you only need to change the support widget theme, use the convenience initializer that preserves the current values for other options:

```swift
DevRev.updateFeatureConfiguration(
	.init(witCustomSupportWidgetTheme: .systemDefault)
)
```

##### Configuration caching

`remoteConfigFetchType` controls when the SDK fetches its remote configuration and identifies the user. Choose the trade-off between always-fresh settings and a faster cold start with fewer network calls.

| Value | At startup | Afterwards |
|-------|------------|------------|
| `.fetchAtStart` (default) | Identifies the user and fetches the remote configuration on every launch. | Uses the fetched configuration for the rest of the launch. |
| `.fetchAtEnd` | Starts from the cached configuration when one exists. | Fetches the remote configuration at the end of each session. |
| `.useCachedConfig` | Starts from the cached configuration and session, with no identify, current-user, or settings calls, as long as the access token has not expired. | Refreshes the settings every 30 minutes while the app is in the foreground, and re-identifies the user in the background when the access token expires within 24 hours. |

```swift
DevRev.configure(
	appID: "abcdefg12345",
	featureConfiguration: FeatureConfiguration(remoteConfigFetchType: .useCachedConfig)
)
```

With `.useCachedConfig`:

- The first launch, and the first launch after the app ID changes, still identifies the user and fetches the settings.
- Logging out removes the cached session, so the SDK identifies a new anonymous user instead of starting from the cache.
- Calling an identify method again for the same user with identical traits reuses the cached session instead of calling the backend. Changed traits or a different user trigger a new identification.
- When the access token has already expired, the SDK identifies the user before starting, as in the other modes.
- Verified users keep refreshing their session token through the token refresh handler you provide.
- The access token is stored in the keychain so the session can be restored on the next launch. It is removed when the user logs out, and the other modes never store it.

In `.useCachedConfig`, identify calls are also capped at 24 per user per UTC day, so a misbehaving trigger cannot re-identify on every cold start. Refreshing an already expired token and calls that never leave the device do not count toward the cap.

> [!NOTE]
> `alwaysUseRemoteConfig` is deprecated. `true` maps to `.fetchAtStart` and `false` maps to `.fetchAtEnd`.

##### Support widget theme options

`SupportWidgetTheme` lets you fine-tune the support UI. Start from `.systemDefault` or provide explicit values:

```swift
let customTheme = SupportWidgetTheme(
	prefersSystemTheme: false,
	primaryTextColor: "#1F2933",
	accentColor: "#F97316",
	spacing: [
		"bottom": "20px",
		"side": "16px"
	],
	conversationPageOptions: ConversationPageOptions(
		headerText: "DevRev Support",
		subheaderText: "Typically replies in minutes"
	)
)
```

| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `prefersSystemTheme` | `Bool` | `true` | Follows the device appearance when `true`; otherwise uses your custom colors. |
| `primaryTextColor` | `String?` | `nil` | Hex or RGB value for primary text in the support widget. |
| `accentColor` | `String?` | `nil` | Hex or RGB value applied to buttons and highlights. |
| `spacing` | `[String: String]?` | `nil` | CSS-like spacing overrides (`"bottom"` and `"side"` keys are recognized). |
| `conversationPageOptions` | `ConversationPageOptions?` | `nil` | Customizes the conversation page header and subheader text. |

`ConversationPageOptions` controls branding on the support chat conversation page:

| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `headerText` | `String?` | `nil` | Custom text for the conversation header. Uses the server default when `nil`. |
| `subheaderText` | `String?` | `nil` | Custom text for the conversation subheader. Uses the server default when `nil`. Pass a single space (`" "`) to render a blank subheader. |

- UIKit apps

Configure the SDK in the `AppDelegate.application(_:didFinishLaunchingWithOptions:)` method.

- SwiftUI apps

Depending on your app's architecture, configure the SDK at the app's entry point or initial view.

## Features

### Identification

To access certain features of the DevRev SDK, user identification is required.

The identification function should be placed appropriately in your app after the user logs in. If you have the user information available at app launch, call the function after your `DevRev.configure` call has completed.

> [!TIP]
> If you haven't previously identified the user, the DevRev SDK will automatically create an anonymous user for you immediately after the SDK is configured.

> [!TIP]
> The `Identity` structure allows for custom fields in the user, organization, and account traits. These fields must be configured through the DevRev app before they can be utilized. For more information, refer to [Object customization](https://devrev.ai/docs/product/object-customization).

You can select from the following methods to identify users within your application:

#### Identify an unverified user

The unverified identification method identifies users with a unique identifier, but it does not verify their identity with the DevRev backend.

```swift
DevRev.identifyUnverifiedUser(_:)
```

The function accepts the `DevRev.Identity` structure, with the user identifier (`userID`) as the only required property, all other properties are optional.

#### Identify a verified user

The verified identification method is used to identify users with an identifier unique to your system within the DevRev platform. The verification is done through a token exchange process between you and the DevRev backend.

The steps to identify a verified user are as follows:
1. Generate an AAT for your system (preferably through your backend).
2. Exchange your AAT for a session token for each user of your system.
3. Pass the user identifier and the exchanged session token to the `DevRev.identifyVerifiedUser(_:sessionToken:)` method.

> [!CAUTION]
> For security reasons, it is **strongly recommended** that the token exchange is executed on your backend to prevent exposing your application access token (AAT).

##### Generate an AAT

1. Open the DevRev web app at [https://app.devrev.ai](https://app.devrev.ai) and go to the **Settings** page.
2. Open the **PLuG Tokens** page.
3. Under the **Application access tokens** panel, click **New token** and copy the token that's displayed.

> [!CAUTION]
> Ensure that you copy the generated application access token, as you cannot view it again.

##### Exchange your AAT for a session token

To proceed with identifying the user, you need to exchange your AAT for a session token. This step helps you identify a user of your own system within the DevRev platform.

Here is a simple example of an API request to the DevRev backend to exchange your AAT for a session token:

> [!CAUTION]
> Make sure that you replace the `<AAT>` and `<YOUR_USER_ID>` with the actual values.

```bash
curl \
--location 'https://api.devrev.ai/auth-tokens.create' \
--header 'accept: application/json, text/plain, */*' \
--header 'content-type: application/json' \
--header 'authorization: <AAT>' \
--data '{
  "rev_info": {
    "user_ref": "<YOUR_USER_ID>"
  }
}'
```

The response of the API call contains a session token that you can use with the verified identification method in your app.

> [!CAUTION]
> As a good practice, **your** app should retrieve the exchanged session token from **your** backend at app launch or any relevant app lifecycle event.

##### Identify the verified user

Pass the user identifier and the exchanged session token to the verified identification method:

```swift
DevRev.identifyVerifiedUser(_:sessionToken:)
```

Session tokens expire. To keep a verified user identified without re-identifying them, use the overload that accepts a token refresh handler. The SDK invokes the handler when the session token is about to expire and uses the returned token to continue making authenticated calls on the user's behalf. The handler should return a fresh session token using the same mechanism that produced the initial `sessionToken` (i.e. exchanging your AAT on your backend):

```swift
await DevRev.identifyVerifiedUser(
    "foo@example.org",
    sessionToken: "bar-1337",
    tokenRefreshHandler: {
        // Fetch and return a fresh session token from your backend.
        try await yourBackend.fetchDevRevSessionToken()
    }
)
```

> [!TIP]
> The handler runs off the SDK's internal queue and is bounded by a timeout, so a slow or failing refresh does not block other SDK operations. The refresh is single-flight: concurrent triggers await the same in-flight refresh and your handler is invoked at most once per refresh.

> [!NOTE]
> Passing `nil` for `tokenRefreshHandler` matches `DevRev.identifyVerifiedUser(_:sessionToken:)`: an expired session token is not refreshed and authenticated calls will start failing once it expires.

From Objective-C, use the completion-handler variant. Call the completion with a fresh session token, or with `nil` when a new token could not be produced:

```objc
[DevRev identifyVerifiedUser:@"foo@example.org"
                sessionToken:@"bar-1337"
         tokenRefreshHandler:^(void (^completion)(NSString * _Nullable)) {
    // Fetch a fresh session token from your backend, then:
    completion(freshSessionToken); // or completion(nil) if none could be produced.
}];
```

#### Update the user

You can update the user's information using the following method:

```swift
DevRev.updateUser(_:)
```

This function accepts the `DevRev.Identity` structure.

> [!CAUTION]
> The `userID` property cannot be updated.

> [!TIP]
> The identification functions are asynchronous. Ensure you wrap them in a `Task` when calling from synchronous contexts.

Use this property to check whether the user is identified in the current session:

```swift
DevRev.isUserIdentified
```

#### Logout

You can perform a logout of the current user by calling the following method:

```swift
DevRev.logout(deviceID:)
```

The user is logged out by clearing their credentials, as well as unregistering the device from receiving push notifications, and stopping the session recording.

For example:

```swift
// Identify an unverified user using their email address as the user identifier.
await DevRev.identifyUnverifiedUser(Identity(userID: "user@example.org"))

// Identify a verified user using their email address as the user identifier.
await DevRev.identifyVerifiedUser("foo@example.org", sessionToken: "bar-1337")

// Update the user's information.
await DevRev.updateUser(Identity(organizationID: "organization-1337"))

// Logout the identified user.
await DevRev.logout(deviceID: "dvc32423")
```

#### Identity model

The `Identity` class is used to provide user, organization, and account information when identifying users or updating their details. This class is used primarily with the `identifyUnverifiedUser(_:)` and `updateUser(_:)` methods.

##### Properties

The `Identity` class contains the following properties:

| Property | Type | Required | Description |
|----------|------|----------|-------------|
| `userID` | `String` | ✅ | A unique identifier for the user |
| `organizationID` | `String?` | ❌ | An identifier for the user's organization |
| `accountID` | `String?` | ❌ | An identifier for the user's account |
| `userTraits` | `UserTraits?` | ❌ | Additional information about the user |
| `organizationTraits` | `OrganizationTraits?` | ❌ | Additional information about the organization |
| `accountTraits` | `AccountTraits?` | ❌ | Additional information about the account |

> [!NOTE]
> The custom fields properties defined as part of the user, organization and account traits, must be configured in the DevRev web app **before** they can be used. See [Object customization](https://devrev.ai/docs/product/object-customization) for more information.

##### User traits

The `UserTraits` class contains detailed information about the user:

> [!NOTE]
> All properties in `UserTraits` are optional.

| Property | Type | Description |
|----------|------|-------------|
| `displayName` | `String?` | The displayed name of the user |
| `email` | `String?` | The user's email address |
| `fullName` | `String?` | The user's full name |
| `userDescription` | `String?` | A description of the user |
| `phoneNumbers` | `[String]?` | Array of the user's phone numbers |
| `customFields` | `[String: Any]?` | Dictionary of custom fields configured in DevRev |

##### Organization traits

The `OrganizationTraits` class contains detailed information about the organization:

> [!NOTE]
> All properties in `OrganizationTraits` are optional.

| Property | Type | Description |
|----------|------|-------------|
| `displayName` | `String?` | The displayed name of the organization |
| `domain` | `String?` | The organization's domain |
| `organizationDescription` | `String?` | A description of the organization |
| `phoneNumbers` | `[String]?` | Array of the organization's phone numbers |
| `tier` | `String?` | The organization's tier or plan level |
| `customFields` | `[String: Any]?` | Dictionary of custom fields configured in DevRev |

##### Account traits

The `AccountTraits` class contains detailed information about the account:

> [!NOTE]
> All properties in `AccountTraits` are optional.

| Property | Type | Description |
|----------|------|-------------|
| `displayName` | `String?` | The displayed name of the account |
| `domains` | `[String]?` | Array of domains associated with the account |
| `accountDescription` | `String?` | A description of the account |
| `phoneNumbers` | `[String]?` | Array of the account's phone numbers |
| `websites` | `[String]?` | Array of websites associated with the account |
| `tier` | `String?` | The account's tier or plan level |
| `customFields` | `[String: Any]?` | Dictionary of custom fields configured in DevRev |

### Support chat

#### UIKit

The support chat feature can be shown as a modal screen from a specific view controller or the top-most one, or can be pushed onto a navigation stack.

To show the support chat screen in your app, you can use the following overloaded method:

```swift
DevRev.showSupport(from:isAnimated:)
```

- When a `UIViewController` is passed as the `from` parameter, the screen is shown modally.

- When a `UINavigationController` is passed as the `from` parameter, the screen is pushed onto the navigation stack.

If you want to display the support chat screen from the top-most view controller, use the following method:

```swift
DevRev.showSupport(isAnimated:)
```

For example:

```swift
// Push the support chat screen to a navigation stack.
await DevRev.showSupport(from: mainNavigationController)

// Show the support chat screen modally from a specific view controller.
await DevRev.showSupport(from: settingsViewController)

// Show the support chat screen from the top-most view controller, without an animation.
await DevRev.showSupport(isAnimated: false)
```

#### SwiftUI

To display the support chat screen in a SwiftUI app, you can use the following view:

```swift
DevRev.supportView
```

### Create a new support conversation

You can initiate a new support conversation directly from your app. This method displays the support chat screen and simultaneously creates a new conversation.

```swift
DevRev.createSupportConversation(isAnimated:prefillMessage:)
```

You can optionally pass a plain-text message to prefill the conversation input field:

```swift
// Create a new support conversation with animation and a prefilled message.
await DevRev.createSupportConversation(isAnimated: true, prefillMessage: "I need help with billing for order #12345")

// Create a new support conversation with animation and without a prefilled message.
await DevRev.createSupportConversation(isAnimated: true)
```

### New conversation closure

You can receive a callback when a user creates a new conversation by setting the following closure:

```swift
DevRev.conversationCreatedCompletion
```

This allows your app to access the ID of the newly created conversation.

For example:

```swift
DevRev.conversationCreatedCompletion = { conversationID in
	print("A new conversation has been created: \(conversationID).")
}
```

### In-app link handling

The DevRev SDK provides a mechanism to handle links opened from within any screen that is part of the DevRev SDK.

You can fully customize the link handling behavior by setting the specialized in-app link handler. That way you can decide what should happen when a link is opened from within the app.

```swift
DevRev.inAppLinkHandler: ((URL) -> Void)?
```

You can further customize the behavior by setting the `shouldDismissModalsOnOpenLink` boolean flag. This flag controls whether the DevRev SDK should dismiss the top-most modal screen when a link is opened.

```swift
DevRev.shouldDismissModalsOnOpenLink: Bool
```

### Dynamic theme configuration

The DevRev SDK allows you to configure the theme dynamically based on the system appearance, or use the theme configured on the DevRev portal. By default, the theme is dynamic and follows the system appearance.

Use `SupportWidgetTheme` inside your `FeatureConfiguration` to align the support experience with your brand:

```swift
DevRev.updateFeatureConfiguration(
	FeatureConfiguration(
		enableFrameCapture: true,
		autoStartRecording: true,
		remoteConfigFetchType: .fetchAtStart,
		supportWidgetTheme: SupportWidgetTheme(
			prefersSystemTheme: false,
			primaryTextColor: "#202020",
			accentColor: "#34C759",
			conversationPageOptions: ConversationPageOptions(
				headerText: "Acme Support",
				subheaderText: "We're here to help"
			)
		),
		enableSupportChatStreaming: true
	)
)
```

> [!CAUTION]
> Directly mutating `DevRev.prefersSystemTheme` is maintained only for backward compatibility and is deprecated. Prefer configuring the theme through `SupportWidgetTheme` passed via `FeatureConfiguration`.

### PLuG article search filters

Set `FeatureConfiguration.supportWidgetArticleSearchFilters` to control which articles are returned by PLuG search (widget search and CMDK search). Filters are applied automatically when the support widget is ready.

Use `ArticleSearchFilters` to set separate filters for widget search (`widgetSearch`) and CMDK search (`searchBarSearch`). Each filter uses DQL-style expressions with an operator (`op`) and `operands` (field, op, value, valueType). Use `ArticleSearchFilterOperator` cases such as `.and`, `.or`, `.in`, `.eq`, `.ne`, `.gt`, `.gte`, `.lt`, `.lte` (plus other backend-supported operators), and `ArticleSearchFilterOperandValueType` (`.json` or `.part`) for each operand’s `valueType`.

Example:

```swift
let filters = ArticleSearchFilters(
    widgetSearch: ArticleSearchFilter(
        op: .and,
        operands: [
            ArticleSearchFilterOperand(
                field: "article.tags.tag_id",
                op: .in,
                value: .stringArray(["don:core:dvrv-us-1:devo/1T6yo cw2Y9:tag/32"]),
                valueType: .json
            )
        ]
    ),
    searchBarSearch: ArticleSearchFilter(
        op: .and,
        operands: [
            ArticleSearchFilterOperand(
                field: "article.tags.tag_id",
                op: .ne,
                value: .stringArray(["don:core:dvrv-us-1:devo/1T6yo cw2Y9:tag/32"]),
                valueType: .json
            )
        ]
    )
)
DevRev.configure(
    appID: appID,
    featureConfiguration: FeatureConfiguration(
        enableFrameCapture: true,
        autoStartRecording: true,
        remoteConfigFetchType: .fetchAtStart,
        supportWidgetTheme: .systemDefault,
        supportWidgetArticleSearchFilters: filters
    )
)
```

To filter only one surface, pass a filter for that surface only (e.g. `ArticleSearchFilters(widgetSearch: someFilter, searchBarSearch: nil)`). Pass `nil` for `supportWidgetArticleSearchFilters` for no filter.

> [!NOTE]
> For the AI agent on the conversation page to use the same filtered article set, configure the Hybrid Search snap-in and attach it to the agent’s skills in the DevRev app, and include the required filters in the search query. See [DevRev docs](https://devrev.ai/docs) for snap-in setup.

### Analytics

The DevRev SDK allows you to record custom analytic events by using a name and a string dictionary. You can track these events using the following function:

```swift
DevRev.trackEvent(name:properties:)
```

For example:

```swift
await DevRev.trackEvent(name: "open-message-screen", properties: ["id": "message-1337"])
```

> [!NOTE]
> Custom events are captured as part of session replay. Event names must be non-empty, at most 250 characters, and match the regular expression `^[a-zA-Z0-9_-]+$` — use only letters, digits, underscores, and hyphens. Calls that violate this are ignored. Keep event names and properties small: large payloads bloat the device's local memory and can lead to missed recordings.

### Session analytics

The DevRev SDK offers session analytics features to help you understand how users interact with your app.

#### Opt in or out

Session analytics features are opted-in by default, enabling them from the start. However, you can opt-out using the following method:

```swift
DevRev.stopAllMonitoring()
```

To opt back in, use the following method:

```swift
DevRev.resumeAllMonitoring()
```

#### Session recording

You can enable session recording to capture user interactions with your app.

> [!NOTE]
> The session recording feature is opt-out and is enabled by default.

The session recording feature includes the following methods to control the recording:

| Method                                                               | Action                                                    |
|--------------------------------------------------------------------|-----------------------------------------------------------|
|`DevRev.startRecording()`   | Starts the session recording.                             |
|`DevRev.stopRecording()`    | Ends the session recording and uploads it to the portal. |
|`DevRev.abortRecording(autoStartOnNextForeground: Bool = false)`   | Ends the session recording and discards it without uploading it. Pass `true` to start a new recording the next time the app returns to the foreground. |
|`DevRev.pauseRecording()`   | Pauses the ongoing session recording.                     |
|`DevRev.resumeRecording()`  | Resumes a paused session recording.                       |
|`DevRev.processAllOnDemandSessions()`  | Stops the ongoing user recording and sends all on-demand sessions along with the current recording. |

You can also check the following flags for session recording:

```swift
// Check if session recording is currently active.
let isRecording = DevRev.isRecording

// Check if session monitoring is enabled.
let isMonitoringEnabled = DevRev.isMonitoringEnabled

// Check if on-demand sessions are enabled.
let areOnDemandSessionsEnabled = DevRev.areOnDemandSessionsEnabled
```

#### Session properties

You can add custom properties to the session recording to help you understand the context of the session. The properties are defined as a dictionary of string values.

```swift
DevRev.addSessionProperties(_:)
```

To clear the session properties in scenarios such as user logout or when the session ends, use the following method:

```swift
DevRev.clearSessionProperties()
```

#### Masking sensitive data

To protect sensitive data, the DevRev SDK provides an auto-masking feature that masks data before sending to the server. Input views such as text fields, text views, and web views are automatically masked.

When `FeatureConfiguration.maskAllTextByDefault` is set to `true`, all text-bearing views — including labels, buttons, and SwiftUI `Text` views — are also automatically masked in session recordings. It is `false` by default, meaning only input fields are masked.

While the auto-masking feature may be sufficient for most situations, you can manually mark additional views as sensitive using the following method:

```swift
DevRev.markSensitiveViews(_:)
```

If any previously masked views need to be unmasked, you can use the following method:

```swift
DevRev.unmarkSensitiveViews(_:)
```

#### Custom masking provider

For advanced use cases, you can provide a custom masking provider to specify exactly which regions of the UI should be masked in snapshots.

You can implement your own masking logic by conforming to the `DevRev.MaskLocationProviding` protocol and setting your custom object as the masking provider. This allows you to specify explicit regions to be masked or to skip snapshots entirely.

| Symbol | Description |
|-|-|
|`DevRev.setMaskingLocationProvider(_ provider: DevRev.MaskLocationProviding)`|A custom provider that determines which UI regions should be masked for privacy during snapshots.|
|`DevRev.MaskLocationProviding`|A protocol for providing explicit masking locations for UI snapshots.|
|`DevRev.SnapshotMask`|An object that describes the regions of a snapshot to be masked.|
|`DevRev.SnapshotMask.Location`|An object that describes a masked region.|

For example:

```swift
import Foundation
import UIKit
import DevRevSDK

class MyMaskingProvider: NSObject, DevRev.MaskLocationProviding {
	func provideSnapshotMask() async -> DevRev.SnapshotMask {
        let region = CGRect(x: 10, y: 10, width: 100, height: 40)
        let location = DevRev.SnapshotMask.Location(location: region)
        let mask = DevRev.SnapshotMask(locations: [location], shouldSkip: false)
		return mask
	}
}
```

```swift
DevRev.setMaskingLocationProvider(MyMaskingProvider())
```

> [!TIP]
> Setting a new provider overrides any previously set masking location provider.

#### User interaction tracking

The DevRev SDK automatically tracks user interactions such as taps, swipes, and scrolls. However, in some cases you may want to disable this tracking to prevent sensitive user actions from being recorded.

To **temporarily disable** user interaction tracking, use the following method:

```swift
DevRev.pauseUserInteractionTracking()
```

To **resume** user interaction tracking, use the following method:
```swift
DevRev.resumeUserInteractionTracking()
```

#### Timers

The DevRev SDK offers a timer mechanism to measure the time spent on specific tasks, allowing you to track events such as response time, loading time, or any other duration-based metrics.

The mechanism works using balanced start and stop methods that both accept a timer name and an optional dictionary of properties.

To start a timer, use the following method:

```swift
DevRev.startTimer(_:properties:)
```

To stop a timer, use the following method:

```swift
DevRev.endTimer(_:properties:)
```

For example:

```swift
DevRev.startTimer("response-time", properties: ["id": "task-1337"])

// Perform the task that you want to measure.

DevRev.endTimer("response-time", properties: ["id": "task-1337"])
```

#### Capture errors

You can report a handled error from a catch block using the `captureError` function.

This ensures that even if the error is handled in your app, it will still be logged for diagnostics.

```swift
DevRev.captureError(
    _ error: Error,
    tag: String
)
```

**Example:**

```swift
do {
    try someFunction()
} catch {
    DevRev.captureError(
        error,
        tag: "network-failure"
    )
}
```

#### Track screens

The DevRev SDK offers automatic screen tracking to help you understand how users navigate through your app. Although view controllers are automatically tracked, you can manually track screens using the following method:

```swift
DevRev.trackScreenName(_:)
```

For example:

```swift
DevRev.trackScreenName("profile-screen")
```

#### Network observability

Network observability captures outgoing network requests (URL, method, status, and timing) and attaches them to session replays, helping you correlate user activity with the underlying network traffic.

The feature is **off by default**. To enable it, pass a `NetworkObservabilityConfiguration` instance via `FeatureConfiguration.networkObservability` while configuring the SDK:

```swift
DevRev.configure(
	appID: "abcdefg12345",
	featureConfiguration: FeatureConfiguration(
		networkObservability: NetworkObservabilityConfiguration(
			enabled: true,
			allowlist: ["*.myapp.com/*", "https://api.example.org/*"],
			pathRedactionPatterns: ["users/*", "orders/*/items"],
			includeResponseBody: false,
			includeTimingBreakdown: true,
			maxBodySize: 64 * 1024,
			maxEventsPerSession: 5000,
			customSensitiveKeys: ["org_id", "session_token"]
		)
	)
)
```

> [!IMPORTANT]
> Only requests matching the `allowlist` are captured. When the allowlist is `nil` or empty, **no requests are captured** even if `enabled` is `true`. Set the allowlist to the endpoints you want to observe.

##### Network observability reference

`NetworkObservabilityConfiguration` controls which requests are captured and how their data is sanitized before being recorded.

| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `enabled` | `Bool` | `true` | Master toggle for network observability. |
| `allowlist` | `[String]?` | `nil` | Glob patterns matched against the full URL, where `*` matches any sequence. Only matching URLs are captured; when `nil` or empty, nothing is captured. |
| `pathRedactionPatterns` | `[String]?` | `nil` | Path patterns whose wildcard segments are replaced with `<redacted>`. `*` matches one segment, `**` matches zero or more. Prefix-based, e.g. `users/*` redacts the id in `users/42/profile`. |
| `includeResponseBody` | `Bool` | `false` | When `true`, response bodies are captured and scrubbed. |
| `includeTimingBreakdown` | `Bool` | `false` | When `true`, the timing breakdown (DNS, TCP, TLS, TTFB) is captured. |
| `maxBodySize` | `Int` | `65536` (64 KB) | Maximum response body size in bytes before truncation. |
| `maxEventsPerSession` | `Int` | `5000` | Maximum number of events captured per session. Once reached, monitoring pauses for the rest of the session. |
| `customSensitiveKeys` | `[String]?` | `nil` | Extra keys whose values are redacted in query params, JSON bodies, headers, and form data, merged with the built-in list. Matched case-insensitively as a substring, so `"org_id"` also redacts `"sub_org_id"`. |

> [!NOTE]
> A ready-made `NetworkObservabilityConfiguration.default` is available: network observability enabled, but with no allowlist (so nothing is captured until you set one), no path redaction, and response bodies and timing breakdown excluded.

##### Remote configuration on DevRev portal (Coming soon)

Network observability can be controlled remotely from the DevRev web app, without shipping an app update. When remote configuration is fetched, it **overrides** the developer-set `NetworkObservabilityConfiguration` values.

- Setting `enabled` to `false` remotely stops all network interception immediately.
- Changes to the allowlist, path redaction patterns, and event caps apply immediately (hot-toggle) — no relaunch required.
- If the settings fetch fails, the SDK falls back to the last cached configuration.

> [!TIP]
> Because remote configuration overrides local values, an admin can enable or disable network observability for all app installs from the DevRev portal even if the app was configured with `networkObservability: nil`.

**Set up the remote flag in the DevRev web app:**

1. Open the DevRev web app at [https://app.devrev.ai](https://app.devrev.ai) and go to the **Settings** page.
2. Navigate to **Session Replays > iOS > General**.
3. Locate the **Network Observability** toggle (marked with the iOS and Android platform indicators, since it applies to mobile SDKs) and switch it on or off.
4. On selecting toggle will Expand the **Advanced** section to configure the allowlist and path redaction patterns.
5. Save the changes. The updated configuration is delivered to the SDK on its next settings fetch (at startup and when the app enters the background).

The toggle reflects the current remote state on page load, persists across reloads, and surfaces success or error feedback when saving.

> [!NOTE]
> When the fetch succeeds and no cached configuration exists yet, the SDK defaults to `enabled: true`. Only URLs matching the allowlist are ever captured, so an empty allowlist means no requests are recorded even while the feature is enabled.

### Push notifications

You can configure your app to receive push notifications from the DevRev SDK. The SDK is designed to handle push notifications and execute actions based on the notification's content.

The DevRev backend sends push notifications to your app to notify users about new messages in the support chat.

#### Configuration

To receive push notifications, you need to configure your DevRev organization by following the instructions in the [push notifications](https://developer.devrev.ai/sdks/mobile/push-notifications) section.

You need to ensure that your iOS app is configured to receive push notifications. You can follow the [Apple documentation](https://developer.apple.com/documentation/usernotifications/registering_your_app_with_apns) for guidance on registering your app with Apple Push Notification service (APNs).

#### Register for push notifications

> [!TIP]
> Push notifications require that the SDK has been configured and the user has been identified (unverified and verified users). The user identification is required to send the push notification to the correct user.

The DevRev SDK offers a method to register your device for receiving push notifications. You can register for push notifications using the following method:

```swift
DevRev.registerDeviceToken(_:deviceID:)
```

The method requires a device identifier, which can either be an identifier unique to your system or the Apple-provided Vendor Identifier (IDFV). Typically, the token registration is called from the `AppDelegate.application(_:didRegisterForRemoteNotificationsWithDeviceToken:)` method.

For example:

```swift
func application(
	_ application: UIApplication,
	didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
) {
	guard
		let deviceID = UIDevice.current.identifierForVendor?.uuidString
	else {
		return
	}

	Task {
		await DevRev.registerDeviceToken(
			deviceToken,
			deviceID: deviceID
		)
	}
}
```

#### Unregister from push notifications

If your app no longer needs to receive push notifications, you can unregister the device.

Use the following method to unregister the device:

```swift
DevRev.unregisterDevice(_:)
```

This method requires the device identifier, which should be the same as the one used during registration. It is recommended to place this method after calling `UIApplication.unregisterForRemoteNotifications()` in your app.

For example:

```swift
UIApplication.shared.unregisterForRemoteNotifications()

Task {
	guard
		let deviceID = UIDevice.current.identifierForVendor?.uuidString
	else {
		return
	}

	await DevRev.unregisterDevice(deviceID)
}
```

#### Handle push notifications

Push notifications coming to the DevRev SDK need to be handled manually. To properly handle them, implement the following method, typically in either the `UNUserNotificationCenterDelegate.userNotificationCenter(_:didReceive:)` or `UIApplicationDelegate.application(_:didReceiveRemoteNotification:fetchCompletionHandler:)`:

```swift
DevRev.processPushNotification(_:)
```

> [!TIP]
> For convenience, this method provides two overloads that accept `userInfo` as either `[AnyHashable: Any]` or `[String: any Sendable]` dictionary types.

For example:

```swift
func userNotificationCenter(
	_ center: UNUserNotificationCenter,
	didReceive response: UNNotificationResponse
) async {
	await DevRev.processPushNotification(response.notification.request.content.userInfo)
}
```

## Sample app

A sample app with use cases for both UIKit and SwiftUI has been provided as part of our [public repository](https://github.com/devrev/devrev-sdk-ios).

Before you start using the sample app you will need to configure it to be used with your Apple Developer team and your DevRev credentials. For your convenience the code has been marked with compiler error directives (`#error`) at the places that need attention.

1. Add your credentials to the relevant `AppDelegate.swift` of the SwiftUI or UIKit sample.
   - After you have added the credentials, delete or comment out the compiler error lines in the respective files.
1. Configure the code signing for the sample target:
	- Open the project settings (1),
	- Select the appropriate target (2),
	- Go to the Signing & Capabilities section (3), and
	- Select your development team under Team (4).
	<img src="docs/screenshots/screenshot-xcode-signing.png" width="400" />

## Troubleshooting

- **Issue**: Can't import the SDK into my app.
	**Solution**: Double-check the setup process and ensure that `DevRevSDK` is correctly linked to your application.

- **Issue**: How does the DevRev SDK handle errors?
	**Solution**: The DevRev SDK reports all errors in the console using Apple's Unified Logging System. Look for error messages in the subsystem `ai.devrev.sdk`.

- **Issue**: Support chat doesn't show.
	**Solution**: Ensure you have correctly called one of the identification methods: `DevRev.identifyUnverifiedUser(...)` or `DevRev.identifyVerifiedUser(...)`.

- **Issue**: Not receiving push notifications.
	**Solution**: Ensure that your app is configured to receive push notifications and that your device is registered with the DevRev SDK.

## Migration guide

If you are migrating from the legacy UserExperior SDK to the new DevRev SDK, please refer to the [Migration guide](./MIGRATION.md) for detailed instructions and feature equivalence.
