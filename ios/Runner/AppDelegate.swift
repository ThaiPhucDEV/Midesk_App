import UIKit
import Flutter
import PushKit
import FirebaseCore
import flutter_callkeep

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate, PKPushRegistryDelegate {
  var callbackHandler: ShareInstanceHandler?
  var channel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    FirebaseApp.configure()
      
    let mainQueue = DispatchQueue.main
    let voipRegistry: PKPushRegistry = PKPushRegistry(queue: mainQueue)
    voipRegistry.delegate = self
    voipRegistry.desiredPushTypes = [PKPushType.voIP]

    let controller : FlutterViewController = window?.rootViewController as! FlutterViewController
    channel = FlutterMethodChannel(name: "voip_channel", binaryMessenger: controller as! FlutterBinaryMessenger)
      
    let checkFlagAnswerChannel = FlutterMethodChannel(name: "channel_check_flag",binaryMessenger: controller.binaryMessenger)
    let flutterEventChannel = FlutterEventChannel(name: "channel_to_flutter", binaryMessenger: controller.binaryMessenger)
    callbackHandler = ShareInstanceHandler()
    flutterEventChannel.setStreamHandler(callbackHandler as? FlutterStreamHandler & NSObjectProtocol)
    checkFlagAnswerChannel.setMethodCallHandler({(call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
        if(call.method == "check_flag_incoming"){
            let preferences = UserDefaults.standard
            let isIncomingFlag = preferences.bool(forKey: "isIncomingFlag") ?? false
            result(isIncomingFlag)
        }
    })

    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    }
      
    GeneratedPluginRegistrant.register(with: self)
    //[FlutterLocalNotificationsPlugin setPluginRegistrantCallback:registerPlugins];
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
    
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        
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
        //channel.invokeMethod("handleIncomingCall", arguments: nil)
        if let channel = channel {
            channel.invokeMethod("handleIncomingCall", arguments: nil)
        }
        print("didReceiveIncomingPushWith")
        guard type == .voIP else { return }
        print(payload.dictionaryPayload)
        let payloadApns : [AnyHashable : Any] = payload.dictionaryPayload["payload"] as? [AnyHashable : Any] ?? [:]
        let payloadApnsAlert : [AnyHashable : Any] = payload.dictionaryPayload["payload"] as? [AnyHashable : Any] ?? [:]
        let idd = payloadApnsAlert["uuid"] as? String ?? ""
        print(idd)
        
        let id = payloadApns["uuid"] as? String ?? ""
        let callerName = payloadApns["caller_name"] as? String ?? ""
        let userId = payloadApns["caller_id"] as? String ?? ""
        let handle = payloadApns["caller_id_type"] as? String ?? ""
        let isVideo = payloadApns["isVideo"] as? Bool ?? false
        let data = flutter_callkeep.Data(id: id, callerName: callerName, handle: handle, hasVideo: isVideo)
        data.extra = ["userId": userId, "platform": "ios"]
        data.appName = "Done"
        UserDefaults.standard.set(true, forKey: "isIncomingFlag")
        SwiftCallKeepPlugin.sharedInstance?.displayIncomingCall(data, fromPushKit: true){
            
        }
    }
}
