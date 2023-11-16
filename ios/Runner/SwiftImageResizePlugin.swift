import Flutter
import UIKit

public class SwiftImageResizePlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "image_resize", binaryMessenger: registrar.messenger())
    let instance = SwiftImageResizePlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "resizeImage":
        if let arguments = call.arguments as? [String: Any],
           let imageData = arguments["imageData"] as? FlutterStandardTypedData,
           let width = arguments["width"] as? Int,
           let height = arguments["height"] as? Int {

            if let resizedImageData = resizeImage(imageData.data, width: width, height: height) {
                result(FlutterStandardTypedData(bytes: resizedImageData))
            } else {
                result(FlutterError(code: "IMAGE_RESIZE_ERROR", message: "Error resizing image", details: nil))
            }
        } else {
            result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid arguments", details: nil))
        }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func resizeImage(_ imageData: Data, width: Int, height: Int) -> Data? {
    guard let image = UIImage(data: imageData) else { return nil }

    let newSize = CGSize(width: CGFloat(width), height: CGFloat(height))
    UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
    image.draw(in: CGRect(origin: .zero, size: newSize))
    let resizedImage = UIGraphicsGetImageFromCurrentImageContext()
    UIGraphicsEndImageContext()

    return resizedImage?.jpegData(compressionQuality: 1.0)
  }
}
