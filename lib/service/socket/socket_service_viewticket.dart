import 'dart:developer';

import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../model/user/user_locator.dart';
import '../../utils/app_env.dart';
import '../../utils/preference_utils.dart';
import '../service_location.dart';

class SocketTicket {
  late io.Socket _socket;
  late String url = AppEnvironment().getSocketURL('');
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
      String socketTicket = PreferenceUtils.getString('socketTicket') ?? '';
      socketTicket != '' ? openSocket(socketTicket) : openSocket(url); //setup key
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

  handleViewAdd(Map<String, dynamic> data) {
    _socket.emit('VIEWING_TICKET', data);
    print('TYPE ADD SOCKET TICKET' + data.toString());
  }

  handleLisent(Function(Map<String, dynamic>) onData) {
    _socket.on('VIEWING_TICKET', (data) {
      onData(data);
    });
  }

  //called when start-end a call
  openTicket(Function(Map<String, dynamic>) onData) {
    _socket.on('OPEN TICKET', (data) {
      print('openn ' + data.toString());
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
