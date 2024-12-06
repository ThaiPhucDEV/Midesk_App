import UIKit
import Flutter
import PushKit
import FirebaseCore
import mitek_callkeep

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate, PKPushRegistryDelegate {
    var callbackHandler: ShareInstanceHandler?
    var channel: FlutterMethodChannel?
    var globalCallNum: String?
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
            if(call.method == "disable_flag_incoming"){
                let preferences = UserDefaults.standard
                preferences.set(false,forKey: "isIncomingFlag")
                result(true)
            }
            if(call.method == "getTokenVoip"){
                result(UserDefaults.standard.string(forKey: "tokenVoip"))
            }
            if(call.method == "missed_call"){
                print("Missed call called")
                let content = UNMutableNotificationContent()
                content.title = "Cuộc gọi nhỡ"
                content.subtitle = UserDefaults.standard.string(forKey: "flutter.prevDisplayName") ?? "Unknow"
                content.sound = UNNotificationSound.default
                
                // show this notification five seconds from now
                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 3, repeats: false)
                
                // choose a random identifier
                let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
                
                // add our notification request
                UNUserNotificationCenter.current().add(request)
                result(true)
            }
            if(call.method == "close_app"){
                UIApplication.shared.perform(#selector(NSXPCConnection.suspend))
                exit(0)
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
        print("Token voip: \(deviceToken)")
        UserDefaults.standard.set(deviceToken,forKey: "tokenVoip")
        //Save deviceToken to your server
        SwiftCallKeepPlugin.sharedInstance?.setDevicePushTokenVoIP(deviceToken)
    }
    
    func pushRegistry(_ registry: PKPushRegistry, didInvalidatePushTokenFor type: PKPushType) {
        print("didInvalidatePushTokenFor")
        SwiftCallKeepPlugin.sharedInstance?.setDevicePushTokenVoIP("")
    }
    
    // Handle incoming pushes
    func pushRegistry(_ registry: PKPushRegistry, didReceiveIncomingPushWith payload: PKPushPayload, for type: PKPushType, completion: @escaping () -> Void) {
        let payloadApns : [AnyHashable : Any] = payload.dictionaryPayload["aps"] as? [AnyHashable : Any] ?? [:]
        let type = payloadApns["type"] as? String ?? ""
        if(type == "alert"){
            UserDefaults.standard.set(true, forKey: "isIncomingFlag")
            let id = UUID().uuidString
            let callNum = payloadApns["call-num"] as? String ?? ""
            UserDefaults.standard.set(callNum, forKey: "flutter.prevCallNum")
            UserDefaults.standard.set(callNum, forKey: "flutter.prevDisplayName")
            globalCallNum = callNum
            let callerName = callNum
            let userId = payloadApns["call-id"] as? String ?? ""
            UserDefaults.standard.set(userId, forKey: "flutter.callId")
            let handle = payloadApns["handle"] as? String ?? ""
            let isVideo = payloadApns["isVideo"] as? Bool ?? false
            let data = mitek_callkeep.Data(id: id, callerName: callerName, handle: handle, hasVideo: isVideo)
            //set more data
            data.extra = ["userId": userId, "platform": "ios"]
            data.appName = "MITEK Phone"
            data.uuid = id
            //data.iconName = ...
            //data.....
            UserDefaults.standard.set("", forKey: "logs")
            SwiftCallKeepPlugin.sharedInstance?.displayIncomingCall(data, fromPushKit: true,completion: {
                completion()
            })
        }
    }
}
