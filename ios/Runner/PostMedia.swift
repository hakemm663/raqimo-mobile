import AVFoundation
import Flutter
import UIKit

/// Gets a picture or a video ready for Facebook and Instagram and uploads it
/// (see lib/features/posts/data/post_media_device.dart).
///
/// The upload belongs to iOS, not to the app: it goes on while the phone is locked.
final class PostMedia: NSObject, URLSessionDataDelegate {
  static let sessionId = "com.raqimo.app.post-upload"
  private static let work = FileManager.default.temporaryDirectory.appendingPathComponent("post-media", isDirectory: true)

  private var channel: FlutterMethodChannel?
  private var export: AVAssetExportSession?
  private var ticker: Timer?
  private var uploads: [Int: FlutterResult] = [:]

  /// iOS waits for this after it woke the app for a finished upload.
  var whenAwake: (() -> Void)?

  private lazy var session: URLSession = {
    let c = URLSessionConfiguration.background(withIdentifier: Self.sessionId)
    c.sessionSendsLaunchEvents = true
    c.isDiscretionary = false
    c.timeoutIntervalForResource = 60 * 60
    return URLSession(configuration: c, delegate: self, delegateQueue: .main)
  }()

  func listen(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "raqimo/media", binaryMessenger: messenger)
    self.channel = channel
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else { return result(nil) }
      let args = call.arguments as? [String: Any] ?? [:]
      let path = args["path"] as? String ?? ""
      switch call.method {
      case "look": self.look(path, result)
      case "frame": self.frame(path, at: args["at"] as? Double ?? 0, result)
      case "jpeg": self.jpeg((args["bytes"] as? FlutterStandardTypedData)?.data, result)
      case "prepare": 
        self.prepare(
          path, from: args["from"] as? Double ?? 0, seconds: args["seconds"] as? Double ?? 0,
          limit: args["limit"] as? Int64 ?? 0, result)
      case "upload": self.upload(path, to: args["url"] as? String ?? "", type: args["type"] as? String ?? "", result)
      case "stop": self.stop(result)
      default: result(FlutterMethodNotImplemented)
      }
    }
  }

  /// iOS gives the finished upload to a session with the same name.
  func wake(_ done: @escaping () -> Void) {
    whenAwake = done
    _ = session
  }

  private func look(_ path: String, _ result: @escaping FlutterResult) {
    let url = URL(fileURLWithPath: path)
    let asset = AVURLAsset(url: url)
    asset.loadValuesAsynchronously(forKeys: ["duration", "tracks"]) {
      let track = asset.tracks(withMediaType: .video).first
      // Turned the way a person sees it.
      let size = track.map { $0.naturalSize.applying($0.preferredTransform) }
      let bytes = (try? FileManager.default.attributesOfItem(atPath: path)[.size] as? Int) ?? 0
      DispatchQueue.main.async {
        guard let size = size, asset.duration.isNumeric else { return result(Self.error("unreadable")) }
        result([
          "path": path, "seconds": asset.duration.seconds, "bytes": bytes,
          "width": Int(abs(size.width)), "height": Int(abs(size.height)),
        ])
      }
    }
  }

  private func frame(_ path: String, at seconds: Double, _ result: @escaping FlutterResult) {
    DispatchQueue.global(qos: .userInitiated).async {
      let maker = AVAssetImageGenerator(asset: AVURLAsset(url: URL(fileURLWithPath: path)))
      maker.appliesPreferredTrackTransform = true
      maker.maximumSize = CGSize(width: 1080, height: 1920)
      maker.requestedTimeToleranceBefore = CMTime(value: 1, timescale: 10)
      maker.requestedTimeToleranceAfter = CMTime(value: 1, timescale: 10)
      let image = try? maker.copyCGImage(at: CMTime(seconds: seconds, preferredTimescale: 600), actualTime: nil)
      let data = image.flatMap { UIImage(cgImage: $0).jpegData(compressionQuality: 0.88) }
      DispatchQueue.main.async { result(data.map(FlutterStandardTypedData.init(bytes:)) ?? Self.error("unreadable")) }
    }
  }

  /// Any picture as a JPEG of at most 1440 points a side, on white: a clear
  /// background would turn black.
  private func jpeg(_ data: Data?, _ result: @escaping FlutterResult) {
    DispatchQueue.global(qos: .userInitiated).async {
      var out: Data?
      if let image = data.flatMap(UIImage.init(data:)) {
        let k = min(1, 1440 / max(image.size.width, image.size.height))
        let size = CGSize(width: (image.size.width * k).rounded(), height: (image.size.height * k).rounded())
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        out = UIGraphicsImageRenderer(size: size, format: format).jpegData(withCompressionQuality: 0.9) { c in
          UIColor.white.setFill()
          c.fill(CGRect(origin: .zero, size: size))
          image.draw(in: CGRect(origin: .zero, size: size))
        }
      }
      DispatchQueue.main.async { result(out.map(FlutterStandardTypedData.init(bytes:)) ?? Self.error("unreadable")) }
    }
  }

  /// iPhones film in HEVC and HDR; Meta wants H.264 at 1080 × 1920. A long part
  /// gets a lower quality so that it stays under [limit]; only the person cuts it.
  private func prepare(_ path: String, from: Double, seconds: Double, limit: Int64, _ result: @escaping FlutterResult) {
    export?.cancelExport()
    let asset = AVURLAsset(url: URL(fileURLWithPath: path))
    guard let export = AVAssetExportSession(asset: asset, presetName: AVAssetExportPreset1920x1080) else {
      return result(Self.error("unreadable"))
    }
    try? FileManager.default.removeItem(at: Self.work)
    try? FileManager.default.createDirectory(at: Self.work, withIntermediateDirectories: true)
    let out = Self.work.appendingPathComponent(UUID().uuidString + ".mp4")
    export.outputURL = out
    export.outputFileType = .mp4
    export.shouldOptimizeForNetworkUse = true
    if limit > 0 { export.fileLengthLimit = limit }
    if seconds > 0 {
      export.timeRange = CMTimeRange(
        start: CMTime(seconds: from, preferredTimescale: 600), duration: CMTime(seconds: seconds, preferredTimescale: 600))
    }
    self.export = export
    ticker?.invalidate()
    ticker = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { [weak self, weak export] _ in
      if let export = export { self?.tell("prepare", Double(export.progress)) }
    }
    export.exportAsynchronously {
      DispatchQueue.main.async {
        if self.export === export {
          self.export = nil
          self.ticker?.invalidate()
        }
        switch export.status {
        case .completed: result(out.path)
        case .cancelled: result(Self.error("stopped"))
        default: result(Self.error("unreadable"))
        }
      }
    }
  }

  private func upload(_ path: String, to address: String, type: String, _ result: @escaping FlutterResult) {
    guard let url = URL(string: address), url.scheme == "https", FileManager.default.fileExists(atPath: path) else {
      return result(Self.error("failed"))
    }
    var request = URLRequest(url: url)
    request.httpMethod = "PUT"
    request.setValue(type, forHTTPHeaderField: "Content-Type")
    let task = session.uploadTask(with: request, fromFile: URL(fileURLWithPath: path))
    uploads[task.taskIdentifier] = result
    task.resume()
  }

  private func stop(_ result: @escaping FlutterResult) {
    export?.cancelExport()
    session.getAllTasks { tasks in
      tasks.forEach { $0.cancel() }
      DispatchQueue.main.async { result(nil) }
    }
  }

  func urlSession(
    _ session: URLSession, task: URLSessionTask, didSendBodyData bytesSent: Int64, totalBytesSent: Int64,
    totalBytesExpectedToSend: Int64
  ) {
    if totalBytesExpectedToSend > 0 { tell("upload", Double(totalBytesSent) / Double(totalBytesExpectedToSend)) }
  }

  func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
    guard let result = uploads.removeValue(forKey: task.taskIdentifier) else { return }
    let code = (task.response as? HTTPURLResponse)?.statusCode ?? 0
    if let error = error as NSError? {
      result(Self.error(error.code == NSURLErrorCancelled ? "stopped" : "offline"))
    } else {
      result((200..<300).contains(code) ? nil : Self.error("failed"))
    }
  }

  func urlSessionDidFinishEvents(forBackgroundURLSession session: URLSession) {
    whenAwake?()
    whenAwake = nil
  }

  private func tell(_ work: String, _ part: Double) {
    channel?.invokeMethod("part", arguments: ["work": work, "part": part])
  }

  private static func error(_ code: String) -> FlutterError { FlutterError(code: code, message: nil, details: nil) }
}

/// A photo or video opened with Raqimo from another app (see
/// lib/core/share/shared_inbox.dart). iOS has put a copy into our own inbox.
enum SharedInbox {
  private static var waiting: URL?
  private static let folder = FileManager.default.temporaryDirectory.appendingPathComponent("shared", isDirectory: true)

  static func receive(_ contexts: Set<UIOpenURLContext>) {
    guard let url = contexts.map(\.url).first(where: \.isFileURL) else { return }
    let files = FileManager.default
    try? files.removeItem(at: folder)
    try? files.createDirectory(at: folder, withIntermediateDirectories: true)
    let own = folder.appendingPathComponent(UUID().uuidString).appendingPathExtension(url.pathExtension)
    waiting = (try? files.moveItem(at: url, to: own)) == nil ? nil : own
  }

  static func listen(_ messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "raqimo/shared", binaryMessenger: messenger).setMethodCallHandler { call, result in
      guard call.method == "take" else { return result(FlutterMethodNotImplemented) }
      defer { waiting = nil }
      guard let url = waiting else { return result(nil) }
      let video = ["mov", "mp4", "m4v", "3gp"].contains(url.pathExtension.lowercased())
      result(["path": url.path, "video": video])
    }
  }
}
