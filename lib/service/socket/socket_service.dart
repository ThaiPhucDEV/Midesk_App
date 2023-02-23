import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/model/chat/MessageDetail.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:rxdart/rxdart.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

class SocketService {
  late BehaviorSubject<MessageDetail> socketResponse =
      BehaviorSubject<MessageDetail>();
  late BehaviorSubject<List<String>> _userResponse =
      BehaviorSubject<List<String>>();
  static late io.Socket _socket;
  static String _userName = '';

  static String? get userId => _socket.id;

  Stream<MessageDetail> get getResponse => // nhận được data api->
      socketResponse.stream;
  Stream<List<String>> get userResponse => _userResponse.stream;

  static void setUserName(String name) {
    _userName = name;
  }

  void sendMessage(ChatMessage chats, String? message) {
    Map<String, dynamic>? userMap =
        jsonDecode(PreferenceUtils.getString("profile")!);
    var user = User.fromJson(userMap!);
    String? fullname = user.data_user.fullname;
    var params = {
      'channel': chats.channel,
      'group_id': chats.groupid,
      'message': '$message',
      'page_id': chats.id_page,
      'link_images': [
        {
          "urlImage":
              "https://app-api.midesk.vn/storage/I6qwB24dtxgp8pDY5CyjiBC6UzHafO7svO0FTSyB.jpg"
        },
        {
          "urlImage":
              "https://app-api.midesk.vn/storage/I6qwB24dtxgp8pDY5CyjiBC6UzHafO7svO0FTSyB.jpg"
        }
      ],
      'key_id': chats.id_key,
      'user_id': user.data_user.agent_id,
      'created_by': fullname
    };
    _socket.emit('SEND_MESSAGE_SOCIAL', params);
  }

  void connectAndListen(ChatMessage chats) {
    Map<String, dynamic>? userMap =
        jsonDecode(PreferenceUtils.getString("profile")!);
    var user = User.fromJson(userMap!);
    String? fullname = user.data_user.fullname;
    socketResponse = BehaviorSubject<MessageDetail>();
    _userResponse = BehaviorSubject<List<String>>();
    _socket = io.io(serverUrl, <String, dynamic>{
      "transports": ['polling']
    });
    _socket.connect();

    _socket.on(
        'connect',
        (data) => {
              _socket.emit('room', {
                'room': "room_2",
                'fullname': fullname,
                'level': user.data_user.level,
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

  void dispose() {
    _socket.dispose();
    _socket.destroy();
    _socket.close();
    _socket.disconnect();
    socketResponse.close();
    _userResponse.close();
  }

  coverToListChat(List<dynamic> data) async {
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

  setMessage(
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
    socketResponse.sink.add(messageModel); //
  }
}
