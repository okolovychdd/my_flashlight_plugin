import Flutter
import UIKit

/// iOS-заглушка: нативна логіка ліхтарика реалізована лише для Android,
/// тому виклик повертає помилку, а Dart-шар перетворює її на діалог.
public class MyFlashlightPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "my_flashlight_plugin/torch",
      binaryMessenger: registrar.messenger()
    )
    registrar.addMethodCallDelegate(MyFlashlightPlugin(), channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    if call.method == "isAvailable" {
      result(false)
      return
    }
    result(FlutterError(
      code: "UNSUPPORTED",
      message: "Ліхтарик підтримується лише на Android.",
      details: nil
    ))
  }
}
