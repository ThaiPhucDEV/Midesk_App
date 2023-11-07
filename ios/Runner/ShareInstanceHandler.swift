//
//  ShareInstanceHandler.swift
//  Runner
//
//  Created by James Ho on 10/16/23.
//

import Foundation
import Flutter

class ShareInstanceHandler: FlutterStreamHandler {
    private var eventSink: FlutterEventSink?
       
       public func send(_ event: String, _ body: Any) {
           let data: [String : Any] = [
               "event": event,
               "body": body
           ]
           eventSink?(data)
       }
       
       func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
           self.eventSink = events
           return nil
       }
       
       func onCancel(withArguments arguments: Any?) -> FlutterError? {
           self.eventSink = nil
           return nil
       }
}
