import 'package:flutter/widgets.dart';
import 'package:midesk/service/call_service.dart';

class AppLifecycleObserver with WidgetsBindingObserver {
  
  BuildContext? _context;
  AppLifecycleObserver(this._context);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      handleIncomingCall(_context!);
    }
  }
  
  void handleIncomingCall(BuildContext context) {
    CallService().incomingCallSIP(context);
  }
}
