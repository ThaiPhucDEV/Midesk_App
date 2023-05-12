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

class SocketChat {
  io.Socket _socket = io.io(serverUrlChat, {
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
      String fullname = user.data_user.fullname;
      // _socket = io.io(serverUrl, {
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

  // typing() {
  //   _socket.on('TYPING_SOCIAL', (data) {
  //     // print('typing...' + data.toString());
  //     // if (data['action'] == 'typing') {
  //     //   return true;
  //     // } else if (data['action'] == 'stop') {
  //     //   return false;
  //     // }
  //   });
  // }

  handleTyping(Function(Map<String, dynamic>) onData) {
    _socket.on('TYPING_SOCIAL', (data) {
      print('typing...' + data.toString());
      onData(data);
      // if (data['action'] == 'typing') {
      //   return true;
      // } else if (data['action'] == 'stop') {
      //   return false;
      // }
    });
  }

  handleUpdate() {
    _socket.on("NEW_UPDATE_TICKET", (data) {
      print('UPDATE TICKETTTT' + data.toString());

      // if (data['action'] == 'typing') {
      //   return true;
      // } else if (data['action'] == 'stop') {
      //   return false;
      // }
    });
  }

//onData name function
  listenMessages(Function(List<ChatMessage>) onData) {
    _socket.on('NEW_MESSAGE', (value) {
      var json = value as List;
      print('json lisenner');
      print(json);
      if (json.isEmpty) {
        onData([]);
      } else {
        var messages = json.map((e) => ChatMessage.fromRawJson(e)).toList();
        print(messages.toString());
        onData(messages);
      }
    });
  }

  listenMessage(Function(List<BaseMessenger>) onData) {
    _socket.on('NEW_MESSAGE', (value) {
      var json = value as List;
      print('this is data :' + value.toString());
      if (json.isEmpty) {
        onData([]);
      } else {
        var messages = json.map((e) => BaseMessenger.fromJson(e)).toList();
        print('json detail chat');
        print(messages.toString());
        onData(messages);
      }
    });
  }

  listenMessageTicket(Function(List<ListenTicket>) data) {
    _socket.on('NEW_UPDATE_TICKET', (value) {
      print('data json' + value.toString());
      var json = value as List;
      // var data = jsonDecode(value.toString()).toString();

      if (json.isEmpty) {
        data([]);
      } else {
        var result = json
            // .map((e) => Content.fromJson(jsonDecode(e['content'])))
            .map((e) => ListenTicket.fromJson(e))
            .toList();
        print('listen ticket after map to Content:' + result.toString());
        data(result);
      }
      // if (json.isEmpty) {
      //   onData([]);
      // } else {
      //   var messages = json.map((e) => BaseMessenger.fromJson(e)).toList();
      //   print('json detail chat');
      //   print(messages.toString());
      //   onData(messages);
      // }
    });
  }

  void sendMessage(
      ChatMessage chats, String? message, List<XFile> files) async {
    print('submit in socket service');
    print(chats);
    Map<String, dynamic>? userMap =
        jsonDecode(PreferenceUtils.getString("profile")!);
    var user = User.fromJson(userMap!);

    List data = [];
    for (var filePath in files) {
      var file = await MultipartFile.fromFile(filePath.path,
          filename: filePath.path.split('/').last);
      data.add(file);
    }
    _socket.connect();
    String? fullname = user.data_user.fullname;
    var formData = {
      'channel': chats.channel,
      'group_id': chats.groupid,
      'message': '$message',
      'page_id': chats.id_page,
      // 'link_images': [
      //   "https://cskh.midesk.vn/upload/zalo_image_2021/2/2023/04/13/20230413_105524_0.jpg"
      // ],
      'key_id': chats.id_key,
      'user_id': user.data_user.agent_id,
      'created_by': fullname
    };
    print("=============== sendMessage ===================");
    _socket.emit('SEND_MESSAGE_SOCIAL', formData);
  }

  Future<List<dynamic>> convertFile(List<XFile> xFile) async {
    var pathFile;
    List<String> data = [];
    xFile.forEach((element) {
      pathFile = element.path;
      data.add(pathFile);
    });
    var dataRes = fileUpload(data);
    return dataRes;
  }

  Future<List<dynamic>> fileUpload(List<String> filepath) async {
    List uploadList = [];
    var formData = FormData();
    for (var file in filepath) {
      formData.files.addAll([
        MapEntry("file[]", await MultipartFile.fromFile(file)),
      ]);
    }
    final res = await DioHttpProvider()
        .dioPostRequestUploadServer('upload', body: formData);
    print(
        '===================================== **** OBJECT **** =====================================');
    print(res['data']);
    return res['data'] ?? [];
  }

  void connectAndListen(ChatMessage chats, String url) {
    Map<String, dynamic>? userMap =
        jsonDecode(PreferenceUtils.getString("profile")!);
    var user = User.fromJson(userMap!);
    String? fullname = user.data_user.fullname;
    _socket = io.io(url, <String, dynamic>{
      "transports": ['websocket'],
      'autoConnect': false
    });
    _socket.connect();

    _socket.on(
        'connect',
        (data) => {
              _socket.emit('room', {
                'room': "room_2",
                'fullname': fullname,
                'level': "amin",
                'accountid': 1999,
                'array_agent': "",
                'array_team': "",
                'exten': 888888
              }),
              print('connected')
            });

    // _socket.on('disconnect', (data) => {print('disconnected')});

    // ====== lắng nghe message trả về
    _socket.on(
        'NEW_MESSAGE',
        (data) => {
              print(data),
            });
    _socket.on(
        'VIEWING_TICKET', (data) => print('00000000000' + data.toString()));

    // ====== đây là các tin nhấn đang có
    // _socket.on(
    //     'QTY_QUEUES',
    //     (data) => {
    //           //_socketResponse.sink.add(messageCallBack(data)),
    //           print('QTY_QUEUES'),
    //           print(data)
    //         });

    // // ====== tổng số tin nhắn inbox/comment
    // _socket.on('QTY_HISTORY', (data) => {print('QTY_HISTORY'), print(data)});

    // // ====== Lang nghe ket qua tra ve =======
    // _socket.on('RESPONSE_SEND_MESSAGE_SOCIAL',
    //     (data) => {print('RESPONSE_SEND_MESSAGE_SOCIAL'), print(data)});
  }

  void dispose() {
    _socket.dispose();
    //   _socket.destroy();
    //   _socket.close();
    _socket.disconnect();
  }
}
