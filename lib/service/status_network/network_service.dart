import 'package:internet_connection_checker/internet_connection_checker.dart';

enum NetworkStatus { connect, disconnect }

class NetWorkService {
  static Future<NetworkStatus> listenConnect() async {
    NetworkStatus network = NetworkStatus.connect;
    InternetConnectionChecker().onStatusChange.listen((InternetConnectionStatus status) {
      // print('${await InternetConnectionChecker().connectionStatus}');
      switch (status) {
        case InternetConnectionStatus.connected:
          print('connected network');
          network = NetworkStatus.connect;
          break;
        case InternetConnectionStatus.disconnected:
          print('disconnect network');
          network = NetworkStatus.disconnect;
          break;
      }
    });
    return network;
  }
}
