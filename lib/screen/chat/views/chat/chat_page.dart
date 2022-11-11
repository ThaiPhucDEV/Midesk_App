import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/intl.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/libs/src/sanity_check.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:midesk/screen/chat/call/callscreen.dart';
import 'package:midesk/screen/chat/infomation/pages/profile_page.dart';
import 'package:midesk/screen/chat/infomation/pages/ticket_page.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';
import 'package:midesk/service/socket/socket_service.dart';
import 'package:midesk/model/chat/Message.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/utils/dialog_untils.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import '../../../../accessories/size/scale_size.dart';
import '../../../../bloc/chat_bloc/chat_cubit.dart';
import '../../../../bloc/chat_bloc/page/chat_page_cubit.dart';
import '../../../../libs/src/sip_ua_helper.dart';
import '../../../../libs/src_action_sheets/bottom_sheet_action.dart';
import '../../../../libs/src_action_sheets/bottom_sheet_alert.dart';
import '../../../../libs/src_action_sheets/cancel_action.dart';
import '../../../../respository/chat_respository.dart';
import 'message_view.dart';
import 'chat_text_input.dart';
import 'user_list_view.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../../../../model/chat/QuickChat.dart';

class ChatPage extends StatefulWidget {
  final SIPUAHelper? _helper;
  ChatPage(this._helper, {Key? key, required this.chats}) : super(key: key);
  ChatMessage chats;

  @override
  ChatPageChild createState() => ChatPageChild();
}

class ChatPageChild extends State<ChatPage> implements SipUaHelperListener {
  var data;
  ChatContact? posts;
  SIPUAHelper? get helper => widget._helper;
  late final ChatPageCubit _cubit;
  String? receivedMsg;

  List<DataQuick> dataQuickChat = [];

  @override
  void initState() {
    _cubit = context.read<ChatPageCubit>();
    _cubit.fetchData(id: widget.chats.id!);
    _bindEventListeners();
    _loadQuick();
    super.initState();
  }

  void _bindEventListeners() {
    helper!.addSipUaHelperListener(this);
  }

  void _loadQuick() async {
    await ChatRepository().fetchQuickChat(1, 20)!.then((value) => setState(() {
          dataQuickChat = value.data!;
        }));
  }

  // ignore: unused_field
  late String _selectedPriority = '';
  @override
  Widget build(BuildContext context) {
    SizeExtension().init(context);
    final f = DateFormat('hh:mm a');
    final _priority = ["Open", "Pending", "Solve"];
    final _colorPri = [
      '#F83636'.ConvertHextoColor(),
      '#00B0FF'.ConvertHextoColor(),
      '#BDBDBD'.ConvertHextoColor(),
    ];

    return BlocBuilder<ChatPageCubit, ChatPageState>(builder: (context, state) {
      if (state is ChatPageLoading) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.green,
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
                      widget.chats.name!,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: SizeExtension.textSize(11.0)),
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
                      style: TextStyle(
                          color: Colors.black, fontWeight: FontWeight.w500),
                    ),
                  ),
                  const PopupMenuItem(
                    value: 2,
                    child: Text(
                      "Create Ticket",
                      style: TextStyle(
                          color: Colors.black, fontWeight: FontWeight.w500),
                    ),
                  ),
                  const PopupMenuItem(
                    value: 3,
                    child: Text(
                      "Delete conversation",
                      style: TextStyle(
                          color: Colors.red, fontWeight: FontWeight.w400),
                    ),
                  ),
                ],
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: Colors.white,
                ),
                offset: const Offset(40, 50.0),
              ),
              const SizedBox(width: kDefaultPadding / 10),
            ],
          ),
          body: ItemLoading(
            title: "Đợi xíu nhóc con!!!",
          ),
        );
      }

      bool isLoading = false;

      if (state is ChatPageLoaded) {
        posts = state.responseMessage.chatContact!;
      }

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
                    chats: widget.chats,
                  ),
                )),
                ChatTextInput(
                  chats: widget.chats,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Future<Widget?> _handleCall(BuildContext context, String? phoneNumber,
      [bool voiceonly = false]) async {
    if (phoneNumber == null || phoneNumber.isEmpty) {
      showDialog<Null>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Target is empty.'),
            content: const Text('Please enter a SIP URI or username!'),
            actions: <Widget>[
              TextButton(
                child: const Text('Ok'),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
      return null;
    }

    final mediaConstraints = <String, dynamic>{'audio': true, 'video': true};

    MediaStream mediaStream;

    if (kIsWeb && !voiceonly) {
      mediaStream =
          await navigator.mediaDevices.getDisplayMedia(mediaConstraints);
      mediaConstraints['video'] = false;
      MediaStream userStream =
          await navigator.mediaDevices.getUserMedia(mediaConstraints);
      mediaStream.addTrack(userStream.getAudioTracks()[0], addToNative: true);
    } else {
      mediaConstraints['video'] = !voiceonly;
      mediaStream = await navigator.mediaDevices.getUserMedia(mediaConstraints);
    }

    widget._helper!
        .call(phoneNumber, voiceonly: voiceonly, mediaStream: mediaStream);
    return null;
  }

  AppBar buildAppBar(BuildContext context) {
    SizeExtension().init(context);
    final f = DateFormat('hh:mm a');
    final _priority = ["Open", "Pending", "Solve"];
    final _colorPri = [
      '#F83636'.ConvertHextoColor(),
      '#00B0FF'.ConvertHextoColor(),
      '#BDBDBD'.ConvertHextoColor(),
    ];
    return AppBar(
      backgroundColor: Colors.green,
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
                widget.chats.name!,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: SizeExtension.textSize(11.0)),
              ),
            ],
          )
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.local_phone),
          onPressed: () {
            customSnackBar(context);
          },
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
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => ProfilePage(contact: posts!)));
            } else if (menu == 2) {
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (context) => TicketPage()));
            } else if (menu == 3) {
              _buildActionPriority(context, 'Leave Conversation',
                  _buildItemPriority(context, _priority, _colorPri));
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

  @override
  void registrationStateChanged(RegistrationState state) {
    setState(() {});
  }

  @override
  void transportStateChanged(TransportState state) {}

  @override
  void callStateChanged(Call call, CallState callState) {
    if (callState.state == CallStateEnum.CALL_INITIATION) {
      //Navigator.pushNamed(context, '/call_stable', arguments: call);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CallScreenWidget(helper, call),
        ),
      );
    }
  }

  @override
  void onNewMessage(SIPMessageRequest msg) {
    //Save the incoming message to DB
    String? msgBody = msg.request.body as String?;
    setState(() {
      receivedMsg = msgBody;
    });
  }

  @override
  void onNewNotify(Notify ntf) {
    // TODO: implement onNewNotify
  }

  customSnackBar(BuildContext context) {
    print(
        '--------------------------------------------------------------------');
    print(posts!.phone.length);

    showAdaptiveActionSheet(
      context: context,
      title: const Text(
        'Would you like to call the number',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 16.0, color: Colors.black),
      ),
      androidBorderRadius: 30,
      actions: <BottomSheetAction>[
        BottomSheetAction(
            title: Text(
              posts!.phone.last.toString(),
              style: const TextStyle(color: Colors.blue),
            ),
            onPressed: (context) {
              _handleCall(context, '8007');
              Navigator.of(context).pop();
            }),
      ],
      cancelAction: CancelAction(
          title: const Text(
              'Cancel')), // onPressed parameter is optional by default will dismiss the ActionSheet
    );
  }

  _buildActionPriority(BuildContext context, dynamic txt, Widget widget) {
    return showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.black45,
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (BuildContext buildContext, Animation animation,
            Animation secondaryAnimation) {
          return Center(
            child: Container(
                alignment: Alignment.center,
                width: MediaQuery.of(context).size.width - 40,
                height: MediaQuery.of(context).size.width -
                    MediaQuery.of(context).size.width * 0.4,
                child: DefaultTextStyle(
                    style: const TextStyle(color: Colors.black),
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.center,
                          child: Container(
                            child: Text(txt,
                                style: const TextStyle(
                                    fontSize: 20.0,
                                    fontWeight: FontWeight.w600)),
                            padding:
                                const EdgeInsets.only(top: 30.0, bottom: 15.0),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20.0),
                          //child: Divider(color: Colors.black),
                        ),
                        widget
                      ],
                    )),
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(Radius.circular(15.0)),
                  color: '#F4F4F4'.ConvertHextoColor(),
                )),
          );
        });
  }

  _buildItemPriority(
      BuildContext context, List<dynamic> status, dynamic color) {
    return Expanded(
        child: Padding(
      padding: const EdgeInsets.only(bottom: 15.0),
      child: ListView.builder(
          padding: EdgeInsets.zero,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () {
                print(
                    "============================================================================");
                print(index);
                setState(() {
                  _selectedPriority = status[index].toString();
                });
                Navigator.pop(context);
              },
              child: Container(
                  color: Colors.white,
                  margin: const EdgeInsets.symmetric(
                      horizontal: 20.0, vertical: 5.0),
                  padding: const EdgeInsets.all(10.0),
                  child: Row(
                    children: [
                      Text(
                        status[index].toString(),
                        style: const TextStyle(fontSize: 15.0),
                      ),
                      Container(
                        color: color[index],
                        height: 20.0,
                        width: 20.0,
                      )
                    ],
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  )),
            );
          },
          itemCount: status.length,
          shrinkWrap: true),
    ));
  }
}

final ButtonStyle raisedButtonStyle = ElevatedButton.styleFrom(
  onPrimary: Colors.black87,
  primary: const Color.fromARGB(255, 11, 147, 115),
  minimumSize: const Size(88, 36),
  padding: const EdgeInsets.symmetric(horizontal: 16),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(2)),
  ),
);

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
    String? fullname = user.data_user.fullname;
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
    var response = await _fetchingMessage(page, limit, widget.chats.id);
    setState(() {
      dataRes = response!.data.responseDataMessage!.data;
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
    var listContent = await _fetchingMessage(page, limit, widget.chats.id);
    dataRes.clear();
    dataRes.addAll(listContent!.data.responseDataMessage!.data);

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
    var listContent = await _fetchingMessage(page, limit, widget.chats.id);
    dataRes.addAll(listContent!.data.responseDataMessage!.data);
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

Future<ResponseMessage>? _fetchingMessage(
    int? page, int? limit, int? id) async {
  final _apiDioHttpProvider = DioHttpProvider();

  var url = 'chat/chatdetail/$id?';
  Map<String, dynamic>? params = {
    "page": '$page',
    "limit": '$limit',
    "search": "",
    "order_by": "datecreate:desc,id:asc",
    "fields":
        "social_message.id,social_message.groupid,social_message.channel,social_message.datecreate,social_message.type,social_message.chat_id,social_message.message,social_message.reply,social_message.name,social_message.item,social_message.status,social_message.url"
  };

  var response = await _apiDioHttpProvider.dioGetRequest(url, params: params);
  if (response == null) {
    return response;
  } else {
    return ResponseMessage.fromJson(response);
  }
}
