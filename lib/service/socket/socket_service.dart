import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/model/chat/Message.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

class SocketService {
  static late StreamController<List<Message>> _socketResponse;
  static late StreamController<List<String>> _userResponse;
  static late io.Socket _socket;
  static String _userName = '';
  static Message? setMessage;
  static var dataMessage = <Message>[];
  static String? get userId => _socket.id;
  static List<dynamic>? get dataMessages => dataMessage;
  static Stream<List<Message>> get getResponse =>
      _socketResponse.stream.asBroadcastStream();
  static Stream<List<String>> get userResponse =>
      _userResponse.stream.asBroadcastStream();

  static void setUserName(String name) {
    _userName = name;
  }

  static void addData(List<Message> item) {
    var maps = {};
    item.forEach((element) {
      Message message = Message(
          id: element.id,
          groupid: element.groupid,
          channel: element.channel,
          name: element.name,
          message: element.message,
          type: element.type,
          status: element.status,
          reply: element.reply,
          item: element.item);
    });
  }

  static void setStream(ResponseDataMessage message) {
    print("==================== Stream ========================");
    print(message);
    _socketResponse.sink.add(List.of(message.data));
  }

  static void sendMessage(String message, ChatMessage chats) {
    Map<String, dynamic>? userMap =
        jsonDecode(PreferenceUtils.getString("profile")!);
    var user = User.fromJson(userMap!);
    String? fullname = user.data_user!.fullname!;
    var params = {
      'channel': 'facebook',
      'group_id': chats.groupid,
      'message': '$message',
      'page_id': chats.id_page,
      'link_images': [
        {
          'urlImage':
              'dev2022.midesk.vn/upload/social/2/1656486677_z35282757982807f3d852b1e8153d634b8db7d462d0353jpg.jpg'
        },
        {
          'urlImage':
              'https://dev2022.midesk.vn/upload/social/2/1655094702_z3488323914130839cfbdd090b190f3e83f6dc2b725301-copyjpg.jpg'
        }
      ],
      'key_id': chats.id_key,
      'user_id': user.data_user?.agent_id,
      'created_by': fullname
    };
    print("=============== sendMessage ===================");
    print(params);
    try {
      _socket.emit('SEND_MESSAGE_SOCIAL', params);
    } catch (e) {
      print("========================== ERROR =============================");
      print(e);
    }
  }

  static void connectAndListen(ChatMessage chats) {
    Map<String, dynamic>? userMap =
        jsonDecode(PreferenceUtils.getString("profile")!);
    var user = User.fromJson(userMap!);
    String? fullname = user.data_user!.fullname!;
    _socketResponse = StreamController<List<Message>>();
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
        'NEW_MESSAGE',
        (data) => {
              print('NEW_MESSAGE'),
              print(data),
              messageCallBack(data),
            });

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

  static Message messageCallBack(List<dynamic> data) {
    setMessage = Message.fromRawJson(data[0]);
    print(setMessage?.id);
    return setMessage!;
  }

  static Message? getDataMessages() {
    if(setMessage == null) return null;
    return setMessage!;
  }
}
