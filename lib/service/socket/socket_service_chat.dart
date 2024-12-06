import 'dart:convert';
import 'dart:core';
import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:midesk/bloc/chat_bloc/chat_cubit.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/model/chat/MessageDetail.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/service/service_singleton.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:mime/mime.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../../model/user/user_locator.dart';
import '../../network/rest_api.dart';
import '../../utils/MyBuffer.dart';

class SocketChat {
  // static final SocketChat _socket = SocketChat._internal();
  // factory SocketChat() {
  //   return _socket;
  // }
  // SocketChat._internal();

  // if case update link socket by api ->  comment
  // late String url = AppEnvironment().getSocketURL();
  // if case update link socket by api ->  uncomment
  String urls = '';
  late io.Socket _socket;
  String? userName;
  static String idTicketCall = '';
  static String idAgentCall = '';
  //
  // void setTicketCall(String data) {
  //   idTicketCall = data;
  //   log('idticketcall SocketChat $idTicketCall');
  // }

  // SocketChat() {
  //   _socket = openSocket('$url');
  // }
  void setBaseUrl(String value) {
    this.urls = value;
    PreferenceUtils.setString('socketChat', value ?? "");
    var ss = PreferenceUtils.getString('socketChat');
    log('setbaseurl socket $ss');
    log('setbaseurl url $urls');
  }

  bool _isImage(String path) {
    final mimeType = lookupMimeType(path);

    return mimeType!.startsWith('image/');
  }

  String? get userId => _socket.id;

  String getKeyProduct() {
    String keyUAT = 'midesk_uat'; //dev : "" //midesk_uat
    String keyPortal = 'midesk_portal'; //product : https://socket-2021.midesk.vn //midesk_portal
    String keyOmni = 'midesk_omni'; //omni https://omni-event.midesk.vn //midesk_omni
    String socketChat = PreferenceUtils.getString('socketChat') ?? '';
    if (socketChat == '') {
      return keyUAT;
    } else if (socketChat.contains('socket-2021.midesk.vn')) {
      return keyPortal;
    } else {
      return keyOmni;
    }
  }

  void connect() async {
    // socketChat != '' ? openSocket(socketChat) : openSocket(url); //setup key //old
    String newUrl = PreferenceUtils.getString('socketChat') ?? "";
    await openSocket(newUrl); //setup key //new , use product key to know 3 env
    String productKey = '';
    productKey = getKeyProduct();
    var dataUser = User.fromJson(locator.get<UserLocator>().getUserMap());
    String fullName = dataUser.data_user.fullname;
    log('extension ${dataUser.data_user.extension}');
    String ext = dataUser.data_user.extension;
    log('data ext $ext');
    int extension = (ext) == "" || (ext) == 'Empty Extension' ? 0 : int.parse(dataUser.data_user.extension);
    log('data extension $extension');
    String room = dataUser.data_user.groupId.toString();
    String level = dataUser.data_user.level;
    log('productKey $productKey');
    try {
      _socket.connect();
      _socket.on('connect', (data) {
        _socket.emit('room', {
          'room': "room_$room",
          // 'product': productKey,
          'fullname': fullName,
          'level': level,
          'accountid': dataUser.data_user.agent_id,
          'array_agent': "",
          'array_team': "",
          'exten': extension,
        });
        _socket.emit(
          'userConnect',
          {"${dataUser.data_user.agent_id}"},
        );
        log('====socketChat chat connected=== $productKey $newUrl');
      });
    } catch (e, st) {
      log('CANNOT CONNECT WITH SOCKET $e ,, $st');
    }
  }

  void setUserName(String name) {
    userName = name;
  }

  //event close ticket
  listenCloseTab(Function(Map<String, dynamic>) onData) {
    _socket.on('CLOSED_TAB', (value) {
      log("value data CLOSED_TAB $value");
      onData(value);
    });
  } //event close ticket

  listenOn(Function(Map<String, dynamic>) onData) {
    _socket.on('NAMTESTT', (value) {
      String data = ConvertBuffer().convert(value);
      log('convert $data');
    });
  }

  //send Close ticket
  sendCloseTab(String idChat) {
    //{room: room_2, fullname: Hoàng Kha dev, accountid: 1061, id: 3613079250380768467_2724886159161384491}
    var dataUser = User.fromJson(locator.get<UserLocator>().getUserMap()).data_user;
    var params = {
      "room": "room_${dataUser.groupId}",
      "fullname": "${dataUser.fullname}",
      "accountid": "${dataUser.agent_id}",
      "id": idChat,
    };
    log('send remove_tab $params');

    _socket.emit('CLOSED_TAB', params);
  }

//event HANDLE_ERROR_SOCIAL
  listenHandleMess(Function(Map<String, dynamic>) onData) {
    _socket.on('HANDLE_ERROR_SOCIAL', (value) {
      log("value HANDLE_ERROR_SOCIAL $value");
      onData(value);
    });
  }

  listenHandleMessNotToken(Function(Map<String, dynamic>) onData) {
    _socket.on('RESPONSE_SEND_MESSAGE_SOCIAL', (value) {
      log("value RESPONSE_SEND_MESSAGE_SOCIAL $value");
      onData(value);
    });
  }

  handleTyping(Function(Map<String, dynamic>) onData) {
    _socket.on('TYPING_SOCIAL', (data) {
      log('typing...$data');
      onData(data);
    });
  }

  handleUpdate(Function(List<dynamic>) onData) {
    _socket.on("NEW_UPDATE_TICKET", (data) {
      onData(data);
      log('UPDATE TICKETTTT' + data.toString());
    });
  }

  onReStoreTicket(Function(Map<String, dynamic>) onData) {
    _socket.on("RESTORE_TICKET", (data) {
      onData(data);
      log('RESTORE_TICKET $data');
    });
  }

  onFollowTicket(Function(Map<String, dynamic>) onData) {
    _socket.on("FOLLOW_TICKET", (data) {
      onData(data);
      log('FOLLOW_TICKET $data');
    });
  }

  void insertTicket(Function(Map<String, dynamic> data) onData) {
    _socket.on("NEW_INSERT_TICKET", (data) {
      onData(data);
      log('NEW_INSERT_TICKET$data');
    });
  }

  void sendRemoveTicket({required String createby, required String groupid, required int ticketid}) {
    try {
      String keyProduct = getKeyProduct();
      var formData = {
        "is_delete_creby": createby,
        "product": keyProduct,
        "ticketid": ["$ticketid"],
        "groupid": groupid,
        "room": "room_$groupid"
      };
      _socket.emit('REMOVE_TICKET', formData);
      log('send sendInsertTicket success $formData ');
    } catch (e) {
      log("failed sendInsertTicket $e");
    }
  }

  void onSendRestore(String id, String idTicket, String groupid) {
    //{is_restore_creby: "1047", ticketid: ["5814"], groupid: "2", room: "room_2"}
    try {
      String keyProduct = getKeyProduct();
      var formData = {
        'is_restore_creby': id,
        "ticketid": [idTicket],
        "groupid": groupid,
        'product': keyProduct,
        "room": "room_$groupid"
      };

      _socket.emit('RESTORE_TICKET', formData);
      log('send RESTORE_TICKET success $formData ');
    } catch (e) {
      log("failed RESTORE_TICKET $e");
    }
  }

  removeTicket(Function(Map<String, dynamic> data) onData) {
    _socket.on("REMOVE_TICKET", (data) {
      onData(data);
      log('REMOVE_TICKET listen $data');
    });
  }

  handleViewAdd(Map<String, dynamic> data) {
    String key = getKeyProduct();
    data['product'] = key;
    log('view add $data');
    _socket.emit('VIEWING_TICKET', data);
    log('handleViewAdd VIEWING_TICKET $data');
  }

  handleListentView(Function(Map<String, dynamic>) onData) {
    _socket.on('VIEWING_TICKET', (data) {
      log('handleListent VIEWING_TICKET $data');
      onData(data);
    });
  }

  handleViewRemove(Map<String, dynamic> data) {
    String key = getKeyProduct();
    data['product'] = key;
    log('view remove $data');
    _socket.emit('VIEWING_TICKET', data);
    log('handleViewRemove VIEWING_TICKET $data');
    log(data.toString());
    // log
    // ('REMOVE SOCKET TICKET:' + data['view'].values.toString());
  }

//onData name function
  Future listenMessages(Function(List<ChatMessage>) onData) async {
    ChatMessage payload = ChatMessage();
    _socket.on('NEW_MESSAGE', (value) {
      bool checkExists = false;
      log("ON NEW MESSAGE list chat ======== $value");
      var json = value as List;
      if (json.isEmpty) {
        onData([]);
      } else {
        List<ChatMessage> messages = json.map((e) => ChatMessage.fromRawJson(e)).toList();
        for (var item in messages) {
          for (var element in ChatCubit.chatsOriginal) {
            if (item.id_key == element.id_key) {
              checkExists = true;
              print("equal keyy ${item.id_key} == ${element.id_key}");
              item.name = element.name;
              item.tags = element.tags;
              item.avatar = element.avatar;
              item.assign_name = element.assign_name;
              payload = item;
            }
          }
        }
        if (checkExists == false) {
          log('checkExists $checkExists');
          payload = messages.last;
        }

        // for (var i in messages) {
        //   if (i.name != AppString.textMiDesk) {
        //     messages.last.name = i.name;
        //   }
        // }
        log('data from listenMessages socket New_message $payload');
        onData([payload]);
      }
    });
  }

  listenMessage(Function(List<dynamic>) onData) {
    _socket.on('NEW_MESSAGE', (value) {
      log("ON NEW MESSAGE: ${value.toString()}");
      var json = value as List;
      log('listenMessage NEW_MESSAGE DETAIL::: $value');
      if (json.isEmpty) {
        onData([]);
      } else {
        var messages = json.map((e) => BaseMessenger.fromJson(e)).toList();
        log('parse NEW_MESSAGE DETAIL::: $messages');
        onData(messages);
      }
    });
  }

  listenMessageTicket(Function(List<ListenTicket>) data) {
    _socket.on('NEW_UPDATE_TICKET', (value) {
      log('data json NEW_UPDATE_TICKET $value');
      var json = value as List;
      // var data = jsonDecode(value.toString()).toString();

      if (json.isEmpty) {
        data([]);
      } else {
        var result = json
            // .map((e) => Content.fromJson(jsonDecode(e['content'])))
            .map((e) => ListenTicket.fromJson(e))
            .toList();
        log('listen ticket after map to Content: $result');
        data(result);
      }
      // if (json.isEmpty) {
      //   onData([]);
      // } else {
      //   var messages = json.map((e) => BaseMessenger.fromJson(e)).toList();
      //   log
      //   ('json detail chat');
      //   log
      //   (messages.toString());
      //   onData(messages);
      // }
    });
  }

  void sendInsertTicket({required String idAssigne, createby, groupid, requester, room}) {
    try {
      String keyProduct = getKeyProduct();
      var formData = {
        "assignee": idAssigne,
        "createby": createby,
        "groupid": groupid,
        "requester": requester,
        "room": "room_$groupid",
        'product': keyProduct
      };
      _socket.emit('NEW_INSERT_TICKET', formData);
      log('send sendInsertTicket success ');
    } catch (e) {
      log("failed sendInsertTicket $e");
    }
  }

  Future sendMessage(ChatMessage chats, String? message, List<File> files, String typeChat) async {
    try {
      DataUser dataUser = locator.get<UserLocator>().getUser().data_user;
      // _socket.connect();
      String? fullName = dataUser.fullname;
      int userId = dataUser.agent_id;
      List data = [];
      String img = '';
      String fileName = '';
      List<Map<String, dynamic>> paramsImageZalo = [];
      for (var filePath in files) {
        var file = await MultipartFile.fromFile(filePath.path, filename: filePath.path.split('/').last);
        fileName = filePath.path.split('/').last;
        data.add(file);
        File imageFile = File(filePath.path);
        Uint8List imageBytes = await imageFile.readAsBytes();
        String base64String = base64.encode(imageBytes);
        String domain = filePath.path.split('.').last;
        img = "data:image/$domain;base64,$base64String";
        log("base64 $img");
        log("==== IS IMG ===== ${_isImage(filePath.path)}");
        paramsImageZalo.add({'type': _isImage(filePath.path) ? 'image' : 'file', 'filename': fileName, 'urlImage': img});
        log('sendm $fileName');
      }
      String keyProduct = getKeyProduct();
      // Tạo một buffer từ base64
      var formData = {};
      if (typeChat == 'liveChat' || chats.channel == 'chat' && typeChat == 'inbox') {
        formData = {"body": "$message", "groupid": chats.groupid, "from": userId, "name": fullName, "visitor_jid": chats.id_key};
      } else {
        formData = {
          'channel': chats.channel,
          'group_id': chats.groupid,
          'product': keyProduct,
          'message': '$message',
          'page_id': chats.id_page,
          'link_images': paramsImageZalo,
          'key_id': chats.id_key,
          'user_id': userId,
          'created_by': fullName
        };
      }
      log("=============== sendMessage =================== + $formData");
      (typeChat == 'liveChat' || chats.channel == 'chat' && typeChat == 'inbox')
          ? _socket.emit('SEND_MESSAGE_LIVE_CHAT', formData)
          : _socket.emit('SEND_MESSAGE_SOCIAL', formData);
      // _socket.emit('SEND_MESSAGE_LIVE_CHAT', formData); //SEND_MESSAGE_LIVE_CHAT//SEND_MESSAGE_SOCIAL
      log('url socket chat $urls');
    } catch (e) {
      log("=============== sendMessage Error =================== + $e");
    }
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
    var formData = FormData();
    for (var file in filepath) {
      formData.files.addAll([
        MapEntry("file[]", await MultipartFile.fromFile(file)),
      ]);
    }
    final res = await locator<DioHttpProvider>().dioPostRequestUploadServer('upload', body: formData);
    log('===================================== **** OBJECT **** =====================================');
    log(res['data']);
    return res['data'] ?? [];
  }

  openTicket(Function(Map<String, dynamic>) onData) {
    _socket.on('OPEN TICKET', (data) {
      // idTicketCall = '';
      // idAgentCall = '';
      print('open TICKET $data');
      String idAgentFromCall = "${locator.get<UserLocator>().getId()}";
      // idTicketCall = "11292";
      print('data openTicket $idAgentFromCall assign_agent :${data['assign_agent']}');
      if (idAgentFromCall == data['assign_agent'].toString()) {
        idTicketCall = "${data['id']}";
        idAgentCall = "${data['assign_agent']}";
        print('ticket id openTicket ::: $idTicketCall');
        onData(data);
      }
    });
  }

  void connectAndListen(ChatMessage chats, String url) {
    String? fullname = locator.get<UserLocator>().getUser().data_user.fullname;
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
                'exten': 888888,
              }),
              log('connected')
            });

    // _socket.on('disconnect', (data) => {log
    // ('disconnected')});

    // ====== lắng nghe message trả về
    _socket.on(
        'NEW_MESSAGE',
        (data) => {
              log(data),
            });
    _socket.on('VIEWING_TICKET', (data) => log('00000000000' + data.toString()));

    // ====== đây là các tin nhấn đang có
    // _socket.on(
    //     'QTY_QUEUES',
    //     (data) => {
    //           //_socketResponse.sink.add(messageCallBack(data)),
    //           log
    //           ('QTY_QUEUES'),
    //           log
    //           (data)
    //         });

    // // ====== tổng số tin nhắn inbox/comment
    // _socket.on('QTY_HISTORY', (data) => {log
    // ('QTY_HISTORY'), log
    // (data)});

    // // ====== Lang nghe ket qua tra ve =======
    // _socket.on('RESPONSE_SEND_MESSAGE_SOCIAL',
    //     (data) => {print('RESPONSE_SEND_MESSAGE_SOCIAL'), print(data)});
  }

  void disposes() {
    print('===dispore/disconnect socket====');
    _socket.dispose();
  }

  openSocket(String urls) {
    print('success initSocketChat $urls');
    return _socket = io.io(urls, {
      "transports": ['websocket'],
      "autoConnect": false
    });
  }
}
