import 'dart:developer';

import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../model/user/user_locator.dart';
import '../../utils/app_env.dart';
import '../../utils/preference_utils.dart';
import '../service_singleton.dart';

class SocketTicket2 {
  late io.Socket _socket;
  late String url = AppEnvironment().getSocketURL();
  String? nameUser;
  // SocketTicket() {
  //   _socket = openSocket(url);
  // }
  void setBaseUrl(String data) {
    url = data;
    PreferenceUtils.setString('socketTicket', nameUser ?? "");
  }

  io.Socket openSocket(String urls) {
    print('success initSocketTicket $urls');
    return _socket = io.io(urls, {
      "transports": ['websocket'],
      "autoConnect": false
    });
  }

  connect() async {
    try {
      // _socket = io.io(serverUrlChat, {
      //   "transports": ['websocket'],
      //   "autoConnect": false
      // });
      _socket.connect();
      _socket.on('connect', (data) {
        _socket.emit('room', {
          'room': "room_2",
          'fullname': locator.get<UserLocator>().getUser().data_user.fullname,
          'level': "amin",
          'accountid': 1999,
          'array_agent': "",
          'array_team': "",
          'exten': 888888
        });
        print('====connected ticket ');
      });
    } catch (e) {
      print('====connect fail ' + e.toString());
    }
  }

  handleViewAdds(Map<String, dynamic> data) {
    _socket.emit('VIEWING_TICKET', data);
    print('TYPE ADD SOCKET TICKET' + data.toString());
  }

  hanldeViewRemove(Map<String, dynamic> data) {
    var params = {
      "user_id": locator.get<UserLocator>().getUser().data_user.agent_id.toString(),
      "fullname": locator.get<UserLocator>().getUser().data_user.fullname.toString(),
      "ticket_id": 23232,
      "type": "remove"
    };
    _socket.emit('VIEWING_TICKET', params);
    print(data.toString());
    // print('REMOVE SOCKET TICKET:' + data['view'].values.toString());
  }

  //called when start-end a call
  openTicket(Function(Map<String, dynamic>) onData) {
    _socket.on('OPEN TICKET', (data) {
      print('openn ' + data.toString());
      onData(data);
    });
  }

  void dispose() {
    _socket.dispose();
    // _socket.destroy();
    // _socket.close();
    //_socket.disconnect();
  }
}
