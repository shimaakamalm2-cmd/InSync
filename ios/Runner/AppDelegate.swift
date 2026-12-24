import Flutter
import UIKit
import intelligence

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
      IntelligencePlugin.storage.attachListener {
          AppShortcuts.updateAppShortcutParameters()
        }
        if #available(iOS 18.0, *) {
          IntelligencePlugin.spotlightCore.attachEntityMapper() { item in
            return RepresentableEntity(
              id: item.id,
              representation: item.representation
            )
          }
        }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
