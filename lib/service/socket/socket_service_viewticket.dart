import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/model/chat/MessageDetail.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:socket_io_client/socket_io_client.dart';

import '../../bloc/chat_bloc/page/chat_page_cubit.dart';
import '../../model/home/ticket/ticket/tickets.dart';
import '../../network/rest_api.dart';
import '../../respository/chat_respository.dart';

class SocketTicket {
  io.Socket _socket = io.io(serverUrlTicket, {
    "transports": ['websocket'],
    "autoConnect": false
  });
  String _userName = '';

  String? get userId => _socket.id;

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

  void setUserName(String name) {
    _userName = name;
  }

  hanldeViewAdd(Map<String, dynamic> data) {
    _socket.emit('VIEWING_TICKET', data);
    print('TYPE ADD SOCKET TICKET' + data.toString());
  }

  hanldeLisent(Function(Map<String, dynamic>) onData) {
    _socket.on('VIEWING_TICKET', (data) {
      print('TYPE ON SOCKET TICKET:' + data['view'].values.toString());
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
    //   _socket.destroy();
    //   _socket.close();
    _socket.disconnect();
  }
}
