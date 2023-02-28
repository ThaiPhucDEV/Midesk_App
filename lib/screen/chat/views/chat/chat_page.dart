import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_chat_ui/flutter_chat_ui.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/intl.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/libs/src/sanity_check.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:midesk/screen/chat/call/callscreen.dart';
import 'package:midesk/screen/chat/chat_screen.dart';
import 'package:midesk/screen/chat/infomation/pages/profile_page.dart';
import 'package:midesk/screen/chat/infomation/pages/ticket_page.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';
import 'package:midesk/service/socket/socket_service.dart';
import 'package:midesk/model/chat/MessageDetail.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/utils/dialog_untils.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:rxdart/rxdart.dart';
import '../../../../accessories/size/scale_size.dart';
import '../../../../bloc/chat_bloc/chat_cubit.dart';
import '../../../../bloc/chat_bloc/page/chat_page_cubit.dart';
import '../../../../libs/src/sip_ua_helper.dart';
import 'package:flutter/cupertino.dart';
import '../../../../libs/src_action_sheets/bottom_sheet_action.dart';
import '../../../../libs/src_action_sheets/bottom_sheet_alert.dart';
import '../../../../libs/src_action_sheets/cancel_action.dart';
import '../../../../respository/chat_respository.dart';
import '../../../../utils/app_string.dart';
import '../widget/bottom_loader.dart';
import 'message_view.dart';
import 'chat_text_input.dart';
import 'user_list_view.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../../../../model/chat/QuickChat.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;

class ChatPage extends StatefulWidget {
  //final SIPUAHelper? _helper;
  ChatPage({Key? key, required this.chats}) : super(key: key);
  ChatMessage chats;

  @override
  ChatPageChild createState() => ChatPageChild();
}

class ChatPageChild extends State<ChatPage> implements SipUaHelperListener {
  var data;
  ChatContact? contact;
  //SIPUAHelper? get helper => widget._helper;
  late final ChatPageCubit _cubit;
  static late io.Socket _socket;
  static var messageChat = <MessageDetail>[];
  String? receivedMsg;
  final scrollController = ScrollController();
  List<DataQuick> dataQuickChat = [];
  SocketService? socketService;
  //
  final List<types.Message> _messages = [];

  @override
  void initState() {
    _cubit = context.read<ChatPageCubit>();
    _cubit.fetchData(id: widget.chats.id!);
    setupScrollController(context);
    //_bindEventListeners();
    connectAndListen(widget.chats);
    //_loadQuick();
    //socketService = BehaviorSubject() as SocketService?;
    // loadPost();
    super.initState();
  }

  // loadPost() {
  //   _cubit.fetchData(id: widget.chats.id!).then((value) {
  //     socketService?.socketResponse.sink.add(value);
  //     return value;
  //   });
  // }

  @override
  void dispose() {
    _socket.dispose();
    _socket.destroy();
    _socket.close();
    _socket.disconnect();
    super.dispose();
  }

  void _addMessage(types.Message message) {
    setState(() {
      _messages.insert(0, message);
    });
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
      MessageDetail message = MessageDetail.fromRawJson(i);
      setMessage(
          message.id,
          message.groupid,
          message.channel,
          message.name,
          message.item,
          message.message,
          0,
          // message.datecreate,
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
    setState(() {
      messageChat.insert(0, messageModel);
    });
  }

  // void _bindEventListeners() {
  //   helper!.addSipUaHelperListener(this);
  // }

  void setupScrollController(context) {
    scrollController.addListener(() {
      if (scrollController.position.atEdge) {
        if (scrollController.position.pixels != 0) {
          _cubit.fetchData(id: widget.chats.id!);
        }
      }
    });
  }

  // void _loadQuick() async {
  //   await ChatRepository().fetchQuickChat(1, 20)!.then((value) => setState(() {
  //         dataQuickChat = value.data!;
  //       }));
  // }

  // ignore: unused_field
  late String _selectedPriority = '';
  @override
  Widget build(BuildContext context) {
    SizeExtension().init(context);
    final f = DateFormat('hh:mm a');
    final _priority = ["Open", "Pending", "Solve"];

    return Scaffold(
      body: Container(
        child: Stack(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: _buildBody(context),
            ),
          ]),
        ]),
      ),
    );
  }

  Widget _buildBody(BuildContext ctt) {
    return BlocBuilder<ChatPageCubit, ChatPageState>(builder: (context, state) {
      if (state is ChatPageLoading && state.isFirstFetch) {
        return _loadingIndicator();
      }

      bool isLoading = false;

      if (state is ChatPageLoading) {
        isLoading = true;
      }
      if (state is ChatPageLoaded) {
        // messageChat = state.responseMessage.responseDataMessage!.data;
        messageChat = state.responseMessage.chatData!.data;
        contact = state.responseMessage.chatContact;
      }

      return Scaffold(
        appBar: buildAppBar(context),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ListView.builder(
                reverse: true,
                controller: scrollController,
                itemBuilder: (context, index) {
                  if (index < messageChat.length) {
                    return index >= messageChat.length
                        ? BottomLoader()
                        : MessageView(chat: messageChat[index]);
                    // return index >= messageChat.length
                    //     ? BottomLoader()
                    //     : Chat(
                    //         messages: _messages,
                    //         onAttachmentPressed: _handleAttachmentPressed,
                    //         onMessageTap: _handleMessageTap,
                    //         onPreviewDataFetched: _handlePreviewDataFetched,
                    //         onSendPressed: _handleSendPressed,
                    //         showUserAvatars: true,
                    //         showUserNames: true,
                    //         user: _user,
                    //       );
                  } else {
                    scrollController
                        .jumpTo(scrollController.position.maxScrollExtent);

                    return _loadingIndicator();
                  }
                },
                itemCount: messageChat.length + (isLoading ? 1 : 0),
              ),
            ),
            ChatTextInput(
              chats: widget.chats,
            ),
          ],
        ),
      );
    });
  }

  Widget _loadingIndicator() {
    return const Padding(
      padding: EdgeInsets.all(8.0),
      child: Center(child: CircularProgressIndicator()),
    );
  }

  bool get _isBottom {
    if (!scrollController.hasClients) return false;
    final maxScroll = scrollController.position.maxScrollExtent;
    final currentScroll = scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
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

    // widget._helper!
    //     .call(phoneNumber, voiceonly: voiceonly, mediaStream: mediaStream);
    return null;
  }

  AppBar buildAppBar(BuildContext context) {
    SizeExtension().init(context);
    final f = DateFormat('hh:mm a');
    final _priority = ["Open", "Pending", "Solve"];
    final _colorPri = [
      '#F83636'.HextoColor(),
      '#00B0FF'.HextoColor(),
      '#BDBDBD'.HextoColor(),
    ];
    return AppBar(
      backgroundColor: Colors.green,
      automaticallyImplyLeading: false,
      leading: IconButton(
        icon: const Icon(
          Icons.keyboard_backspace_rounded,
        ),
        onPressed: () => {
          Navigator.pop(context),
        },
      ),
      title: Row(
        children: [
          const CircleAvatar(
            backgroundImage: AssetImage("assets/images/user_2.png"),
          ),
          const SizedBox(width: kDefaultPadding * 0.7),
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
        // IconButton(
        //   icon: const Icon(Icons.videocam),
        //   onPressed: () {},
        // ),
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
              Navigator.of(context).push(CupertinoPageRoute(
                  builder: (context) => ProfilePage(contact: contact!)));
            } else if (menu == 2) {
              Navigator.of(context)
                  .push(CupertinoPageRoute(builder: (context) => TicketPage()));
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
      // Navigator.push(
      //   context,
      //   CupertinoPageRoute(
      //     builder: (context) => CallScreenWidget(helper, call),
      //   ),
      // );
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
              contact!.phone.last.toString(),
              style: const TextStyle(color: Colors.blue),
            ),
            onPressed: (context) {
              // _handleCall(context, '8007');
              // Navigator.of(context).pop();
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
                    style: TextStyle(color: Colors.black),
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
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(15.0)),
                  color: kF4F4F4,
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
