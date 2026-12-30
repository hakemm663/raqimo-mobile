import BackgroundTasks
import UIKit
import Flutter
import FirebaseCore
import FirebaseMessaging
import UserNotifications

// FlutterAppDelegate already conforms to UNUserNotificationCenterDelegate —
// do NOT re-declare it; just add MessagingDelegate here.
@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate, MessagingDelegate {

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    FirebaseApp.configure()

    UNUserNotificationCenter.current().delegate = self
    Messaging.messaging().delegate = self

    // Register for remote (APNs) notifications so Firebase can obtain the device token.
    UIApplication.shared.registerForRemoteNotifications()

    prepareBackgroundNews()

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    alerts = FlutterMethodChannel(
      name: "raqimo/alerts", binaryMessenger: engineBridge.applicationRegistrar.messenger())
    FlutterMethodChannel(
      name: "raqimo/scanner", binaryMessenger: engineBridge.applicationRegistrar.messenger()
    ).setMethodCallHandler { [scanner] call, result in
      call.method == "scan" ? scanner.scan(result) : result(FlutterMethodNotImplemented)
    }
    // The kitchen stays readable all day.
    FlutterMethodChannel(
      name: "raqimo/screen", binaryMessenger: engineBridge.applicationRegistrar.messenger()
    ).setMethodCallHandler { call, result in
      guard call.method == "awake" else { return result(FlutterMethodNotImplemented) }
      UIApplication.shared.isIdleTimerDisabled = call.arguments as? Bool ?? false
      result(nil)
    }
    postMedia.listen(engineBridge.applicationRegistrar.messenger())
    SharedInbox.listen(engineBridge.applicationRegistrar.messenger())
  }

  // The video of a post finished uploading while the app was asleep.
  override func application(
    _ application: UIApplication, handleEventsForBackgroundURLSession identifier: String,
    completionHandler: @escaping () -> Void
  ) {
    guard identifier == PostMedia.sessionId else {
      return super.application(
        application, handleEventsForBackgroundURLSession: identifier, completionHandler: completionHandler)
    }
    postMedia.wake(completionHandler)
  }

  // Forward APNs device token to Firebase so it can map APNs token → FCM token.
  override func application(
    _ application: UIApplication,
    didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
  ) {
    Messaging.messaging().apnsToken = deviceToken
  }

  // Present the notification banner/sound/badge when the app is in the foreground.
  // FlutterAppDelegate provides the base conformance; override to opt in to
  // foreground delivery (banner + badge + sound).
  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler:
      @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    completionHandler([.banner, .badge, .sound])
  }

  // MARK: - News without Apple's push service (see lib/core/push/local_alerts.dart)

  private static let newsTask = "com.raqimo.app.news"
  private let scanner = PaperScanner()
  private let postMedia = PostMedia()
  private var alerts: FlutterMethodChannel?
  private var stayAwake = UIBackgroundTaskIdentifier.invalid

  /// Runs on for the short time iOS allows after the person leaves, and asks to
  /// be woken now and then to look for news.
  private func prepareBackgroundNews() {
    BGTaskScheduler.shared.register(forTaskWithIdentifier: Self.newsTask, using: .main) { [weak self] task in
      self?.lookForNews(task)
    }
    let center = NotificationCenter.default
    center.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main) {
      [weak self] _ in
      guard let self = self else { return }
      self.askToBeWoken()
      self.sleepNow()
      self.stayAwake = UIApplication.shared.beginBackgroundTask { [weak self] in self?.sleepNow() }
    }
    center.addObserver(forName: UIApplication.willEnterForegroundNotification, object: nil, queue: .main) {
      [weak self] _ in self?.sleepNow()
    }
  }

  private func sleepNow() {
    guard stayAwake != .invalid else { return }
    UIApplication.shared.endBackgroundTask(stayAwake)
    stayAwake = .invalid
  }

  private func askToBeWoken() {
    let request = BGAppRefreshTaskRequest(identifier: Self.newsTask)
    request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60)
    try? BGTaskScheduler.shared.submit(request)
  }

  private func lookForNews(_ task: BGTask) {
    askToBeWoken()
    var done = false
    let finish: (Bool) -> Void = { ok in
      if done { return }
      done = true
      task.setTaskCompleted(success: ok)
    }
    task.expirationHandler = { DispatchQueue.main.async { finish(false) } }
    // iOS closed the app completely: there is nobody to ask.
    guard let alerts = alerts else { return finish(false) }
    alerts.invokeMethod("check", arguments: nil) { _ in finish(true) }
  }
}
