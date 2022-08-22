import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:midesk/libs/src/sanity_check.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:midesk/screen/chat/infomation/pages/profile_page.dart';
import 'package:midesk/screen/chat/infomation/pages/ticket_page.dart';
import 'package:midesk/service/socket/socket_service.dart';
import 'package:midesk/model/chat/Message.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/util/preference_utils.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'message_view.dart';
import 'chat_text_input.dart';
import 'user_list_view.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

class ChatPage extends StatelessWidget {
  ChatPage({Key? key, required this.chats}) : super(key: key);
  ChatMessage chats;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context),
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                  child: RefreshConfiguration(
                footerTriggerDistance: 15,
                dragSpeedRatio: 0.91,
                headerBuilder: () => const WaterDropHeader(),
                footerBuilder: () => const ClassicFooter(),
                headerTriggerDistance: 80.0,
                maxOverScrollExtent: 100,
                maxUnderScrollExtent: 0,
                enableScrollWhenRefreshCompleted: true,
                enableLoadingWhenFailed: true,
                enableLoadingWhenNoData: false,
                enableBallisticLoad: true,
                child: ChatPageScreen(
                  chats: chats,
                ),
              )),
              ChatTextInput(
                chats: chats,
              ),
            ],
          ),
        ),
      ),
    );
  }

  AppBar buildAppBar(BuildContext context) {
    final f = DateFormat('hh:mm a');
    return AppBar(
      automaticallyImplyLeading: false,
      title: Row(
        children: [
          const BackButton(),
          const CircleAvatar(
            backgroundImage: AssetImage("assets/images/user_2.png"),
          ),
          const SizedBox(width: kDefaultPadding * 0.75),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                chats.name!,
                style: const TextStyle(fontSize: 16),
              ),
            ],
          )
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.local_phone),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.videocam),
          onPressed: () {},
        ),
        PopupMenuButton<int>(
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 1,
              child: Text(
                "Contact Info",
                style:
                    TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
              ),
            ),
            const PopupMenuItem(
              value: 2,
              child: Text(
                "Create Ticket",
                style:
                    TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
              ),
            ),
            const PopupMenuItem(
              value: 3,
              child: Text(
                "Delete conversation",
                style:
                    TextStyle(color: Colors.red, fontWeight: FontWeight.w400),
              ),
            ),
          ],
          onSelected: (int menu) {
            if (menu == 1) {
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (context) => ProfilePage()));
            } else if (menu == 2) {
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (context) => TicketPage()));
            }
          },
          icon: const Icon(
            Icons.more_vert_rounded,
            color: Colors.white,
          ),
          offset: const Offset(40, 50.0),
        ),
        const SizedBox(width: kDefaultPadding / 10),
      ],
    );
  }
}

// ignore: must_be_immutable
class ChatPageScreen extends StatefulWidget {
  ChatPageScreen({Key? key, required this.chats}) : super(key: key);
  ChatMessage chats;
  @override
  _ListPage createState() => _ListPage();
}

class _ListPage extends State<ChatPageScreen> {
  int page = 1;
  int limit = 20;
  static var dataRes = <Message>[];

  RefreshController refreshController =
      RefreshController(initialRefresh: false);
  static late io.Socket _socket;
  List<Message> message = [];
  GlobalKey contentKey = GlobalKey();
  GlobalKey refreshKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();
  List<Message> dataSocket = [];
  @override
  void initState() {
    super.initState();
    _firstLoad();
    connectAndListen(widget.chats);
  }

  void connectAndListen(ChatMessage chats) {
    Map<String, dynamic>? userMap =
        jsonDecode(PreferenceUtils.getString("profile")!);
    var user = User.fromJson(userMap!);
    String? fullname = user.data_user!.fullname!;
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
              coverToListChat(data),
              //_scrollDown(),
            });

    // ====== đây là các tin nhấn đang có
    _socket.on('QTY_QUEUES', (data) => {print('QTY_QUEUES'), print(data)});

    // ====== tổng số tin nhắn inbox/comment
    _socket.on('QTY_HISTORY', (data) => {print('QTY_HISTORY'), print(data)});

    // ====== Lang nghe ket qua tra ve =======
    _socket.on('RESPONSE_SEND_MESSAGE_SOCIAL',
        (data) => {print('RESPONSE_SEND_MESSAGE_SOCIAL'), print(data)});
  }

  coverToListChat(List<dynamic> data) async {
    for (var i in data) {
      Message message = Message.fromRawJson(i);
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

  void setMessage(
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
    Message messageModel = Message(
        id: id,
        groupid: grouped,
        channel: channel,
        name: name,
        item: item,
        message: message,
        datecreate: datecreate,
        type: type,
        status: status,
        reply: reply,
        url: url);
    setState(() {
      dataRes.insert(0, messageModel);
    });
  }

  _firstLoad() async {
    var response = await _fetchingMessage(page, limit, widget.chats.groupid,
        widget.chats.id_page, widget.chats.id_key);
    setState(() {
      dataRes = response!.data;
    });
  }

  // ignore: unused_element
  _scrollDown() {
    try {
      Future.delayed(
          const Duration(milliseconds: 300),
          () => _scrollController
              .jumpTo(_scrollController.position.maxScrollExtent));
    } on Exception catch (_) {}
  }

  void _onRefresh() async {
    print("onRefresh");
    await Future.delayed(const Duration(seconds: 2));
    page = 1;
    var listContent = await _fetchingMessage(page, limit, widget.chats.groupid,
        widget.chats.id_page, widget.chats.id_key);
    dataRes.clear();
    dataRes.addAll(listContent!.data);

    try {
      setState(() {
        refreshController.refreshCompleted();
      });
    } catch (e) {
      setState(() {
        refreshController.refreshFailed();
      });
    }
  }

  void _onLoading() async {
    print("onLoading");
    page++;
    var listContent = await _fetchingMessage(page, limit, widget.chats.groupid,
        widget.chats.id_page, widget.chats.id_key);
    dataRes.addAll(listContent!.data);
    await Future.delayed(const Duration(seconds: 2));

    try {
      setState(() {
        refreshController.loadComplete();
      });
    } catch (e) {
      setState(() {
        refreshController.refreshFailed();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ScrollController _scrollController = ScrollController();

    return RefreshConfiguration.copyAncestor(
      enableLoadingWhenFailed: true,
      context: context,
      child: Scaffold(
        body: SmartRefresher(
          key: refreshKey,
          controller: refreshController,
          enablePullUp: true,
          child: buildContent(),
          physics: const BouncingScrollPhysics(),
          footer: const ClassicFooter(
            loadStyle: LoadStyle.ShowWhenLoading,
          ),
          onRefresh: _onRefresh,
          onLoading: _onLoading,
        ),
      ),
      headerBuilder: () => WaterDropMaterialHeader(
        backgroundColor: Theme.of(context).primaryColor,
      ),
      footerTriggerDistance: 30,
    );
  }

  Widget buildContent() {
    return ListView.separated(
      key: contentKey,
      reverse: true,
      controller: _scrollController,
      itemBuilder: (BuildContext context, int index) =>
          MessageView(chat: dataRes[index]),
      itemCount: dataRes.length,
      separatorBuilder: (BuildContext context, int index) {
        return Container();
      },
    );
  }
}

Future<ResponseDataMessage>? _fetchingMessage(int? page, int? limit,
    int? groupId, String? id_page, String? id_key) async {
  Map<String, dynamic>? userMap =
      jsonDecode(PreferenceUtils.getString("profile")!);
  var user = User.fromJson(userMap!);
  String token = user.access_token!;
  final _apiDioHttpProvider = DioHttpProvider();
  var mainString = apiUrl;
  var url = mainString + 'chat/chatdetail/$groupId/$id_page/$id_key?';
  Map<String, dynamic>? params = {
    "page": '$page',
    "limit": '$limit',
    "search": "",
    "order_by": "datecreate:desc,id:asc",
    "fields":
        "table_users.id,social_message.id,social_message.groupid,social_message.channel,social_message.datecreate,social_message.type,social_message.chat_id,social_message.message,social_message.reply,social_message.name,social_message.item,social_message.status,social_message.url"
  };

  var response =
      await _apiDioHttpProvider.dioGetRequest(url, token, params: params);
  return ResponseDataMessage.fromRawJson(response['data']);
}
