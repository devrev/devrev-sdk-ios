import Foundation
import UIKit
import DevRevSDK

@main
class AppDelegate:
	UIResponder,
	UIApplicationDelegate,
	UNUserNotificationCenterDelegate {
	// MARK: - Configuration

	#error("The sample app needs a development team set for code signing.")
	#error("Enter your credentials here!")
	private let appID = "<APPID>"

	// MARK: - Properties

	let testOrganizer = UITestOrganizer()
	private let userNotificationCenter = UNUserNotificationCenter.current()

	// MARK: - App lifecycle

	func application(
		_ application: UIApplication,
		didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
	) -> Bool {
		userNotificationCenter.delegate = self

		guard
			let appID = testOrganizer.isInTestMode ? testOrganizer.appID : appID
		else {
			fatalError("Missing app ID for testing")
		}

		if testOrganizer.isInTestMode {
			DevRev.configure(
				appID: appID,
				featureConfiguration: FeatureConfiguration(
					enableFrameCapture: !testOrganizer.shouldDisableFrameCapture,
					autoStartRecording: !testOrganizer.shouldDisableAutoRecording,
					remoteConfigFetchType: testOrganizer.shouldDisableRemoteConfig ? .fetchAtEnd : .fetchAtStart,
					supportWidgetTheme: .systemDefault
				)
			)
		}
		else {
			DevRev.configure(
				appID: appID,
				featureConfiguration: FeatureConfiguration(
					networkObservability: NetworkObservabilityConfiguration(
						enabled: true,
						allowlist: ["*"],
						pathRedactionPatterns: ["/users/*/profile", "/accounts/*/transactions"],
						includeResponseBody: true
					)
				)
			)
		}

		Task { @MainActor in
			await requestPushNotificationsAuthorization()
		}

		return true
	}

	// MARK: Session lifecycle

	func application(
		_ application: UIApplication,
		configurationForConnecting connectingSceneSession: UISceneSession,
		options: UIScene.ConnectionOptions
	) -> UISceneConfiguration {
		.init(
			name: "Default Configuration",
			sessionRole: connectingSceneSession.role
		)
	}

	// MARK: - Push notifications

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

	private func requestPushNotificationsAuthorization() async {
		do {
			try await userNotificationCenter.requestAuthorization(options: [.alert, .sound, .badge])
		}
		catch {
			print("Could not request authorization for push notifications: \(error)")
		}
	}

	// MARK: - User notification center delegate

	func userNotificationCenter(
		_ center: UNUserNotificationCenter,
		didReceive response: UNNotificationResponse
	) async {
		await DevRev.processPushNotification(response.notification.request.content.userInfo)
	}
}
