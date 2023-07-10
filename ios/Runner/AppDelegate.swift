import UIKit
import Flutter
import PushKit
import FirebaseCore
import flutter_callkeep

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate, PKPushRegistryDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    FirebaseApp.configure()
      
    let mainQueue = DispatchQueue.main
    let voipRegistry: PKPushRegistry = PKPushRegistry(queue: mainQueue)
    voipRegistry.delegate = self
    voipRegistry.desiredPushTypes = [PKPushType.voIP]
      
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    }
    GeneratedPluginRegistrant.register(with: self)
    //[FlutterLocalNotificationsPlugin setPluginRegistrantCallback:registerPlugins];
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // Handle updated push credentials
    func pushRegistry(_ registry: PKPushRegistry, didUpdate credentials: PKPushCredentials, for type: PKPushType) {
        print(credentials.token)
        let deviceToken = credentials.token.map { String(format: "%02x", $0) }.joined()
        print(deviceToken)
        //Save deviceToken to your server
        SwiftCallKeepPlugin.sharedInstance?.setDevicePushTokenVoIP(deviceToken)
    }
    
    func pushRegistry(_ registry: PKPushRegistry, didInvalidatePushTokenFor type: PKPushType) {
        print("didInvalidatePushTokenFor")
        SwiftCallKeepPlugin.sharedInstance?.setDevicePushTokenVoIP("")
    }
    
    // Handle incoming pushes
    func pushRegistry(_ registry: PKPushRegistry, didReceiveIncomingPushWith payload: PKPushPayload, for type: PKPushType, completion: @escaping () -> Void) {
        print("didReceiveIncomingPushWith")
        guard type == .voIP else { return }
        print(payload.dictionaryPayload)

        let payloadApns : [AnyHashable : Any] = payload.dictionaryPayload["aps"] as? [AnyHashable : Any] ?? [:]
        let id = payloadApns["uuid"] as? String ?? ""
        let callerName = payloadApns["caller_name"] as? String ?? ""
        let userId = payloadApns["caller_id"] as? String ?? ""
        let handle = payloadApns["caller_id_type"] as? String ?? ""
        let isVideo = payloadApns["isVideo"] as? Bool ?? false
        //let data = flutter_callkeep.Data(id: id, callerName: callerName, handle: handle, hasVideo: isVideo)
        
        // let dataAPNS = payload.dictionaryPayload["aps"] as? String ?? ""
        // let id = dataAPNS["uuid"] as? String ?? ""
        // let callerName = dataAPNS["caller_name"] as? String ?? ""
        // let userId = dataAPNS["caller_id"] as? String ?? ""
        // let handle = dataAPNS["caller_id_type"] as? String ?? ""
        // let isVideo = dataAPNS["has_video"] as? Bool ?? false
        print("==================================")
        print(payloadApns)
        print("didReceiveIncomingPushWithPayload 1: " + String(id))
        print("didReceiveIncomingPushWithPayload 2: " + String(callerName))
        print("didReceiveIncomingPushWithPayload 3: " + String(handle))
        let data = flutter_callkeep.Data(id: id, callerName: callerName, handle: handle, hasVideo: isVideo)
        data.extra = ["userId": userId, "platform": "ios"]
        data.appName = "Done"
        SwiftCallKeepPlugin.sharedInstance?.displayIncomingCall(data, fromPushKit: true)
    }   
}
