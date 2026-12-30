import AVFoundation
import Flutter
import UIKit
import VisionKit

/// Apple's own paper scanner. The pages become one PDF that goes straight to the
/// app: nothing is written on the phone (see lib/features/hr/presentation/document_source.dart).
final class PaperScanner: NSObject, VNDocumentCameraViewControllerDelegate {
  private var result: FlutterResult?

  func scan(_ result: @escaping FlutterResult) {
    guard self.result == nil else { return result(nil) }
    guard VNDocumentCameraViewController.isSupported, let top = Self.topController() else {
      return result(FlutterError(code: "unavailable", message: nil, details: nil))
    }
    self.result = result
    let camera = VNDocumentCameraViewController()
    camera.delegate = self
    top.present(camera, animated: true)
  }

  func documentCameraViewController(
    _ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan
  ) {
    controller.dismiss(animated: true)
    guard scan.pageCount > 0 else { return finish(nil) }
    DispatchQueue.global(qos: .userInitiated).async {
      let pdf = Self.pdf(of: scan)
      DispatchQueue.main.async { self.finish(FlutterStandardTypedData(bytes: pdf)) }
    }
  }

  func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
    controller.dismiss(animated: true)
    finish(nil)
  }

  func documentCameraViewController(
    _ controller: VNDocumentCameraViewController, didFailWithError error: Error
  ) {
    controller.dismiss(animated: true)
    let denied = AVCaptureDevice.authorizationStatus(for: .video) == .denied
    finish(FlutterError(code: denied ? "camera" : "failed", message: nil, details: nil))
  }

  private func finish(_ value: Any?) {
    result?(value)
    result = nil
  }

  /// Every page as wide as an A4 sheet, its picture sharp enough to read and print
  /// (about 200 dots per inch) and small enough to send on a phone line.
  private static func pdf(of scan: VNDocumentCameraScan) -> Data {
    let width: CGFloat = 595
    let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: width, height: 842))
    return renderer.pdfData { context in
      for index in 0..<scan.pageCount {
        autoreleasepool {
          let page = scan.imageOfPage(at: index)
          let bounds = CGRect(x: 0, y: 0, width: width, height: width * page.size.height / page.size.width)
          context.beginPage(withBounds: bounds, pageInfo: [:])
          small(page).draw(in: bounds)
        }
      }
    }
  }

  private static func small(_ page: UIImage) -> UIImage {
    let scale = min(1, 1700 / page.size.width)
    let size = CGSize(width: page.size.width * scale, height: page.size.height * scale)
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.opaque = true
    let jpeg = UIGraphicsImageRenderer(size: size, format: format)
      .jpegData(withCompressionQuality: 0.7) { _ in page.draw(in: CGRect(origin: .zero, size: size)) }
    return UIImage(data: jpeg) ?? page
  }

  private static func topController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    var top = scenes.flatMap { $0.windows }.first { $0.isKeyWindow }?.rootViewController
    while let next = top?.presentedViewController { top = next }
    return top
  }
}
