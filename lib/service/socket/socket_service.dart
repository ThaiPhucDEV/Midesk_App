import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/model/chat/MessageDetail.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../network/rest_api.dart';

class SocketService {
  static late StreamController<MessageDetail> _socketResponse;
  static late StreamController<List<String>> _userResponse;
  static late io.Socket _socket;
  static String _userName = '';

  static String? get userId => _socket.id;

  static Stream<MessageDetail> get getResponse =>
      _socketResponse.stream.asBroadcastStream();
  static Stream<List<String>> get userResponse =>
      _userResponse.stream.asBroadcastStream();

  static void setUserName(String name) {
    _userName = name;
  }

  static void sendMessage(
      ChatMessage chats, String? message, List<XFile> _image) {
    Map<String, dynamic>? userMap =
        jsonDecode(PreferenceUtils.getString("profile")!);
    var user = User.fromJson(userMap!);
    var _files;
    var params;
    String? fullname = user.data_user.fullname;
    if (_image.isNotEmpty) {
      try {
        convertFile(_image).then((value) => {
              params = {
                'channel': chats.channel,
                'group_id': chats.groupid,
                'message': '$message',
                'page_id': chats.id_page,
                'link_images': value,
                'key_id': chats.id_key,
                'user_id': user.data_user.agent_id,
                'created_by': fullname
              },
              print("=============== sendMessage ==================="),
              print(params),
              _socket.emit('SEND_MESSAGE_SOCIAL', params),
              _image = [],
            });
        //removeAllImages();
      } catch (e) {
        print('=============== Error Message ===================');
        print(e);
      }
    } else {
      params = {
        'channel': chats.channel,
        'group_id': chats.groupid,
        'message': '$message',
        'page_id': chats.id_page,
        'link_images': [],
        'key_id': chats.id_key,
        'user_id': user.data_user.agent_id,
        'created_by': fullname
      };
      try {
        _socket.emit('SEND_MESSAGE_SOCIAL', params);
      } catch (e) {
        print("========================== ERROR =============================");
        print(e);
      }
    }
  }

  static Future<List<dynamic>> convertFile(List<XFile> xFile) async {
    var pathFile;
    List<String> data = [];
    xFile.forEach((element) {
      pathFile = element.path;
      data.add(pathFile);
    });
    var dataRes = fileUpload(data);
    return dataRes;
  }

  static Future<List<dynamic>> fileUpload(List<String> filepath) async {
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

  static void connectAndListen(ChatMessage chats, String serverUrl) {
    Map<String, dynamic>? userMap =
        jsonDecode(PreferenceUtils.getString("profile")!);
    var user = User.fromJson(userMap!);
    String? fullname = user.data_user.fullname;
    _socketResponse = StreamController<MessageDetail>();
    _userResponse = StreamController<List<String>>();
    _socket = io.io(serverUrl, <String, dynamic>{
      "transports": ['websocket']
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

    _socket.on('disconnect', (data) => {print('disconnected')});

    // ====== lắng nghe message trả về
    _socket.on(
        'NEW_MESSAGE', (data) => {print(data), coverToListChat(data[0])});

    // ====== đây là các tin nhấn đang có
    _socket.on(
        'QTY_QUEUES',
        (data) => {
              //_socketResponse.sink.add(messageCallBack(data)),
              print('QTY_QUEUES'),
              print(data)
            });

    // ====== tổng số tin nhắn inbox/comment
    _socket.on('QTY_HISTORY', (data) => {print('QTY_HISTORY'), print(data)});

    // ====== Lang nghe ket qua tra ve =======
    _socket.on('RESPONSE_SEND_MESSAGE_SOCIAL',
        (data) => {print('RESPONSE_SEND_MESSAGE_SOCIAL'), print(data)});
  }

  static void dispose() {
    _socket.dispose();
    _socket.destroy();
    _socket.close();
    _socket.disconnect();
    _socketResponse.close();
    _userResponse.close();
  }

  static coverToListChat(List<dynamic> data) async {
    for (var i in data) {
      MessageDetail message = MessageDetail.fromRawJson(i);
      setMessage(
          message.id,
          message.groupid,
          message.channel,
          message.name,
          message.item,
          message.message,
          message.datecreate,
          message.type,
          message.status,
          message.reply,
          message.url!);
    }
  }

  static setMessage(
    int? id,
    int? grouped,
    String? channel,
    String? name,
    String? item,
    String? message,
    int? datecreate,
    String? type,
    String? status,
    int? reply,
    String? url,
  ) {
    MessageDetail messageModel = MessageDetail(
        id: id,
        groupid: grouped,
        channel: channel,
        name: name,
        item: item,
        message: message,
        datecreate: datecreate ?? 0,
        type: type,
        status: status,
        reply: reply,
        url: url);
    _socketResponse.sink.add(messageModel);
  }
}
