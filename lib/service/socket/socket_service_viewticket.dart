import 'dart:convert';
import 'package:midesk/constants.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../utils/app_env.dart';

class SocketTicket {
  late io.Socket _socket;
  late String url = AppEnvironment().getSocketURL('');
  SocketTicket() {
    _socket = openSocket(url);
  }

  openSocket(String urls) {
    print('success initSocketTicket $urls');
    return _socket = io.io(serverUrlTicketPrd, {
      "transports": ['websocket'],
      "autoConnect": false
    });
  }

  connect() async {
    try {
      Map<String, dynamic>? userMap =
          jsonDecode(PreferenceUtils.getString("profile")!);
      var user = User.fromJson(userMap!);
      String? fullname = user.data_user.fullname;
      // _socket = io.io(serverUrlChat, {
      //   "transports": ['websocket'],
      //   "autoConnect": false
      // });
      _socket.connect();
      _socket.on('connect', (data) {
        _socket.emit('room', {
          'room': "room_2",
          'fullname': fullname,
          'level': "amin",
          'accountid': 1999,
          'array_agent': "",
          'array_team': "",
          'exten': 888888
        });
        print('connected');
      });
    } catch (e) {
      print(e);
    }
  }

  hanldeViewAdd(Map<String, dynamic> data) {
    _socket.emit('VIEWING_TICKET', data);
    print('TYPE ADD SOCKET TICKET' + data.toString());
  }

  handleLisent(Function(Map<String, dynamic>) onData) {
    _socket.on('VIEWING_TICKET', (data) {
      // print('TYPE ON SOCKET TICKET:' + data['view'].values.toString());
      // print('TYPE ON SOCKET TICKET2:' + data.toString());
      onData(data);
    });
  }

  hanldeViewRemove(Map<String, dynamic> data) {
    _socket.emit('VIEWING_TICKET', data);
    print(data.toString());
    // print('REMOVE SOCKET TICKET:' + data['view'].values.toString());
  }

  void dispose() {
    _socket.dispose();
    // _socket.destroy();
    // _socket.close();
    //_socket.disconnect();
  }
}
