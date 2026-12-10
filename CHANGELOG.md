# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [3.0.11] - 2026-12-10

### Added
- Replays now show screen load performance, back navigation, periods of inactivity, and when the app is closed, so you can see where people slow down, turn back, or leave.
- More Session Context, whether a session was a user's first launch and which app version they upgraded from.

### Changed
- Tap events in replays now identify more precisely what kind of element was tapped.


## [3.0.10] - 2026-11-30

### Changed
- Session Replay auto-start recording, text masking, and network observability can now be configured remotely.

### Fixed
- Fixed inaccurate app launch time measurements in Session Replay events.

## [3.0.9] - 2026-11-04

### Added
- Introduced a new abort recording API to discard the current session recording without uploading it.

### Changed
- Improved the SDK startup process by introducing caching.

### Fixed
- Fixed an issue where session videos failed to upload when the app was killed rapidly.
- Fixed an issue where auto-masking settings were not properly applied when toggled on or off through remote settings.

## [3.0.8] - 2026-10-21

### Changed
- Improved session replay performance.

### Fixed
- Fixed an intermittent “session not found” error when uploading a killed or terminated session.

## [3.0.7] - 2026-10-05

### Added
- Added support for masking all text option in session replays

### Changed
- Improved SwiftUI session replay performance.

### Fixed
- Fixed a crash related to flushing of log entries.

## [3.0.6] - 2026-09-17

### Added
- Session Replay now masks the on-screen keyboard area to avoid capturing sensitive input.

## [3.0.5] - 2026-09-09

### Fixed
- Fixed a Session Replay crash during high-frequency capture.

## [3.0.4] - 2026-09-02

### Added
- Optional token refresh handler for verified user identification to renew expired session tokens without re-identifying the user.

### Changed
- Session replay recording now respects the server-provided admission gate, skipping capture when the session is rate-limited.

### Fixed
- Fixed a use-after-free crash when a network-intercepted URLSession completion handler fired.

## [3.0.3] - 2026-08-13

### Changed
- Refined network observability to track the SDK's essential API calls while excluding the SDK's own internal API traffic.
- Improved logs traceability

## [3.0.2] - 2026-08-03

### Changed
- Network observability now responds to runtime FeatureConfiguration updates, applying changes immediately without requiring a restart.

### Removed
- Removed an unused internal analytics network request. Custom events sent via `trackEvent(name:properties:)` continue to be captured as part of session replay.

## [3.0.1] - 2026-07-23

### Added
- Remote SDK version-based control for Session Replay recording, without requiring app updates.

## [3.0.0] - 2026-07-09

### Added
- Introduced network observability — automatic, privacy-aware capture of API requests with network events attached to session replays, configurable via `FeatureConfiguration.networkObservability`.

### Changed
- Key SDK improved diagnostics.

### Fixed
- Fixed a race condition that could affect network event counts during concurrent requests.

## [2.3.9] - 2026-06-24

### Added
- `ConversationPageOptions` on `SupportWidgetTheme` to customize the support chat conversation page header and subheader text.

### Changed
- Reduced memory allocation during session replay uploads with staged per-session processing and early validation guards.

### Fixed
- Fixed UI lag during native menu dropdown animations by skipping session replay capture while the menu platter is animating.

## [2.3.8] - 2026-06-11

### Fixed
- Fixed unknown network type in session events by correctly identifying the cellular data service, radio generation, and Wi‑Fi/cellular transitions.
- Fixed session replay snapshot quality and touch coordinate rendering in landscape orientation.
- Fixed support chat conversation being cleared when a transient modal is dismissed.
- Fixed trait collection initialization crash.

## [2.3.7] - 2026-05-28

### Added
- Optional prefilled message support the support chat input field.
- Feature configuration flag `maskAllTextByDefault` to automatically mask all visible text.

### Fixed
- Fixed crashes from thread-unsafe.
- Fixed pause and resume user interaction tracking APIs.
- Fixed session recordings associating events with the wrong DevRev's workspace.

## [2.3.6] - 2026-05-11

### Fixed
- Fixed missing crash type not appearing on the dashboard by exposing the crash type field in the iOS crash event.
- Fixed push notifications not being delivered in sandbox environments due to incorrect APNs push type.

## [2.3.5] - 2026-04-24

### Changed
- Reduced snapshot size and screen capture cost.

## [2.3.4] - 2026-04-20

### Fixed
- Fixed UI lag when multiple simultaneous gestures were active during session touch tracking.

## [2.3.3] - 2026-04-10

### Fixed
- Fixed screen tracking performance issues with embedded view controllers.

## [2.3.2] - 2026-04-06

### Changed
- Freed up memory and reduced CPU usage to zero on pause screen recording.

### Fixed
- Fixed a crash for exceeding nested views limit while screen recording.
- Handled web view masking edge cases.
- Fixed a few memory leaks.

## [2.3.1] - 2026-03-24

### Added
- Optional PLuG article search filters via `FeatureConfiguration.supportWidgetArticleSearchFilters` (widget search and CMDK), with typed filter operators and operand value types.
- Feature configuration flag to enable real-time AI agent response streaming in PLuG support chat.

### Fixed
- Resolved performance lag during paused recording by ensuring complete termination of all background processes.
- Avoided a potential runtime crash during decoding.
- Fixed a crash when a view was created before trait collection was available.

## [2.3.0] - 2026-02-19

### Added
- Feature configuration for screen capture, auto-start recording, plug chat theme, and remote config (fresh vs cached/lazy fetch).

### Changed
- Session upload now enforces minimum visit duration before uploading.

### Fixed
- Fixed frame capture flag injection so the flag is set at the correct place.
- Fixed native logs ingestion.

## [2.2.10] - 2026-02-17

### Added
- Implemented caching and lazy fetch for SDK configuring to improve startup performance.
- Improved sample apps to showcase error capture APIs and camera screens recordings.

### Fixed
- Fixed SwiftUI screen name injection in session events.

## [2.2.9] - 2026-02-10

### Fixed
- Fixed crash session missing for frame capture feature.

## [2.2.8] - 2026-02-02

### Added
- Enabled internal native logging to improve diagnostics and troubleshooting.

### Changed
- Modernized legacy components and aligned for better performance.

### Removed
- Removed deprecated and non-public iOS APIs.

## [2.2.7] - 2026-01-19

### Added
- Added feature configuration options to support or enable/disable screen capture, auto-start recording and configuring plug chat theme locally.

### Changed
- Improved session replays performance.
- Reduced log noise.

## [2.2.6] - 2025-12-17

### Added
- Introduced a capture error API so apps can report runtime errors through the SDK.
- Improved rage tap detection to avoid misclassifying double taps as rage taps.

### Fixed
- Corrected timer response rounding to return accurate durations.

## [2.2.5] - 2025-11-20

### Added
- Added automatic restoration of sessions lost when the app is killed.

### Changed
- Improved crash log parsing and formatting for clearer diagnostics.
- Refined the session upload pipeline improved reliability.

## [2.2.4] - 2025-11-03

### Added
- Added support to track user interactions within WebView components, improving analytics and engagement insights.

### Changed
- Simplified identification flow by deprecating redundant anonymous API usage.

### Fixed
- Fixed issues in the logout process to ensure complete session termination and improved reliability.

## [2.2.3] - 2025-10-13

### Added
- Added the ability to pause and resume user interaction event tracking, offering more security on the confidential screens.

### Changed
- Improved performance and modularity by decoupling the screen recording functionality from the main tracking flow.

### Fixed
- Corrected incorrect or missing device model names on certain iPhone versions.
- Fixed visual distortion issues when zooming inside web view.

## [2.2.2] - 2025-09-16

### Changed
- Improved the infrastructure for custom masking.

## [2.2.1] - 2025-08-28

### Added
- Extended the sample app with masking of web views, table views and lists.

### Fixed
- Fixed the broken Objective-C signature for the `identifyVerifiedUser:sessionToken:` method.
- Fixed user properties missing in session recording.

### Changed
- Improved the API reference and integration guide.

## [2.2.0] - 2025-08-05

### Added
- Introduced custom masking controls for improved privacy management.

### Fixed
- Fixed an issue where manual unmasking did not work during session capture.
- Resolved a session recording issue affecting SwiftUI views.

## [2.1.0] - 2025-06-26

### Added
- Introduced crash reporting integrated with session recordings.
- Improved support widget navigaion.

### Fixed
- Fixed an issue with timer tracking to ensure correct session properties are recorded.

## [2.0.2] - 2025-06-12

### Fixed
- Included the actual changes intended for version [2.0.1] related to improved masking support for web views and plugins.

## [2.0.1] - 2025-06-12

### Fixed
- Improved masking support for web views and plugins.

## [2.0.0] - 2025-06-11

### Changed
- Improved the communication with the DevRev backend.
- Improved the encryption techniques used throughout the SDK.

### Removed
- The `DevRevDelegate` protocol has been removed.

## [1.1.7] - 2025-06-03

### Fixed
- Fixed an issue with the sandbox detection.

### Deprecated
- The `DevRevDelegate` protocol is deprecated. It will be removed in the next major release.

## [1.1.6] - 2025-05-19

### Fixed
- Fixed an issue where the DevRev SDK would go into an unrecoverable state.

## [1.1.5] - 2025-04-30

### Changed
- Added a flag to enforce the preferred theme for the DevRev UI, overriding system theme when enabled.
- Added support for sandbox notification testing in debug mode.

## [1.1.4] - 2025-04-02

### Changed
- Improved the handling of custom fields in user, account and organization traits.

## [1.1.3] - 2025-03-13

### Added
- Created a brand-new sample app showcasing DevRev SDK's features.
- Added support for CSS masking classes using the `devrev-mask` and `devrev-unmask` classes.

### Changed
- Improved the handling of the automatic session recording.

## [1.1.2] - 2025-03-06

### Changed
- Enhanced the session analytics feature to work better across different environments.

### Removed
- Removed the support for automatic processing of DevRev push notifications. For more info, please refer to the integration guide (README.md).

## [1.1.1] - 2025-02-25

### Fixed
- Improved the stability of the on-demand sessions feature.

## [1.1.0] - 2025-02-18

### Added
- Introducing a logout mechanism that clears the user's credentials, unregisters the device from receiving push notifications, and stops the session recording.
- Added a boolean flag to check if the SDK has been configured.
- Added a boolean flag to check if the user has been identified.
- Added a boolean flag to check if the session is being recorded.
- Added a boolean flag to check if the monitoring is enabled.
- Added a boolean flag to check if the on-demand sessions are enabled.

## [1.0.3] - 2025-02-03

### Fixed
- Fixed an issue where an already identified user could not be switched with a new user of the same type.

### Deprecated
- This version drops support for iOS versions below 15.

## [1.0.2] - 2025-01-13

### Fixed
- Fixed an issue with the verified user identification.

## [1.0.1] - 2025-01-03

### Changed
- Improved the user identification mechanism.

## [1.0.0] - 2024-12-18

### Added
- Introducing the Session Analytics feature. This feature allows you to monitor the health of your application and its components.
- Added support for Push Notifications for the PLuG support chat.
- Added support for on-demand (offline) sessions.
- Added support to create new conversations in the PLuG support chat.
- Added support for in-app link handling.
