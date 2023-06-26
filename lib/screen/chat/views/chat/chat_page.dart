import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/chat_bloc/chat_state.dart';
import 'package:midesk/bloc/close_chat/close_chat_cubit.dart';
import 'package:midesk/components/text_customize.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/model/home/contacts/contact.dart';
import 'package:midesk/respository/ticket_repository.dart';
import 'package:midesk/screen/chat/infomation/pages/profile_page.dart';
import 'package:midesk/screen/chat/infomation/pages/ticket_page.dart';
import 'package:midesk/model/chat/MessageDetail.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/utils/app_string.dart';
import '../../../../accessories/size/scale_size.dart';
import '../../../../bloc/chat_bloc/page/chat_page_cubit.dart';
import '../../../../libs/src/sip_ua_helper.dart';
import 'package:flutter/cupertino.dart';
import '../../../../libs/src_action_sheets/bottom_sheet_action.dart';
import '../../../../libs/src_action_sheets/bottom_sheet_alert.dart';
import '../../../../libs/src_action_sheets/cancel_action.dart';
import '../../../../utils/date_common.dart';
import '../../../home_screen/bottomNav/customer/screen_profile.dart';
import '../../../home_screen/bottomNav/ticket/component/shimmer.dart';
import 'close_chat/screen_close_chat.dart';
import 'message_view.dart';
import 'chat_text_input.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../../../../model/chat/QuickChat.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;

// ignore: must_be_immutable
class ChatPage extends StatefulWidget {
  final SIPUAHelper? _helper;
  ChatPage(this._helper, {Key? key, required this.chats, required this.idKey})
      : super(key: key);
  ChatMessage chats;
  String idKey;

  @override
  ChatPageChild createState() => ChatPageChild();
}

class ChatPageChild extends State<ChatPage> implements SipUaHelperListener {
  SIPUAHelper? get helper => widget._helper;
  late ChatPageCubit _cubit;
  List<List<BaseMessenger>> messageChat = [];
  String? receivedMsg;
  final scrollController = ScrollController();
  List<DataQuick> dataQuickChat = [];
  //
  final SIPUAHelper? _helper = SIPUAHelper();
  final List<types.Message> _messages = [];
  bool typing = false;
  @override
  void initState() {
    super.initState();
    _cubit = context.read<ChatPageCubit>();
    _cubit.chatId = widget.chats.id;
    _cubit.fetchData(id: widget.chats.id);
    scrollController.addListener(setupScrollController);
    _cubit.changeIdKey(widget.idKey);
  }

  @override
  void dispose() {
    _cubit.dispose();
    super.dispose();
  }

  void setupScrollController() {
    if (scrollController.position.pixels ==
        scrollController.position.maxScrollExtent) {
      _cubit.fetchDataLoadMore(id: widget.chats.id);
    }
  }

  // ignore: unused_field
  late String _selectedPriority = '';

  @override
  Widget build(BuildContext context) {
    SizeExtension().init(context);

    return Scaffold(
      body: Stack(children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: _buildBody(context),
          ),
        ]),
      ]),
    );
  }

  _buildBody(BuildContext ctt) {
    return BlocBuilder<ChatPageCubit, ChatsPageState>(
        builder: (context, state) {
      bool isLoading = false;
      if (state.status == Status.loading) {
        return Scaffold(
            appBar: AppBar(
              backgroundColor: kThemeApp,
              title: const Text(
                AppString.textLoading,
                style: TextStyle(fontSize: 15.0, color: kWhiteColor),
              ),
              elevation: 0,
              centerTitle: true,
            ),
            body: LoadingShimmer.loadingShimmer(type: TypeLoading.chatdetail));
        // return Scaffold(
        //   appBar: buildAppBar(context, state),
        //   body: loadingInprocess(),
        // );
      }

      if (state.status == Status.success) {
        messageChat = state.chatData;
      }
      if (state.status == Status.failure) {
        return Scaffold(
          appBar: buildAppBar(context, state),
          body: Center(
            child: Text(state.mess),
          ),
        );
      }

      return Scaffold(
        backgroundColor: 'E2E9F1'.HextoColor(),
        appBar: buildAppBar(context, state),
        body: Column(
          children: [
            Expanded(
                child: ListView(
                    reverse: true,
                    physics: BouncingScrollPhysics(),
                    controller: scrollController,
                    children: [
                  for (var data in state.newListen) MessageView(chat: data),
                  for (var item in messageChat) ...[
                    for (var chatView in item) MessageView(chat: chatView),

                    // Container(
                    //   margin: const EdgeInsets.only(right: 12),
                    //   alignment: Alignment.centerRight,
                    //   child: Text(
                    //     (item.first.name ?? ''),
                    //     style: const TextStyle(
                    //         fontSize: 13, fontWeight: FontWeight.bold),
                    //   ),
                    // ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          Expanded(child: SizedBox()),
                          Expanded(
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 2.0),
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                  color: Color.fromARGB(29, 0, 0, 0),
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(25.0))),
                              child: Text(
                                  DateCommon.dateTime(item.first.datecreate)
                                      .toString(),
                                  style: const TextStyle(fontSize: 10)),
                            ),
                          ),
                          Expanded(child: SizedBox()),
                        ],
                      ),
                    )
                  ],
                  (state.canLoadmore == true)
                      ? Container(
                          padding: EdgeInsets.symmetric(vertical: 8.0),
                          alignment: Alignment.center,
                          child: const SizedBox.square(
                            dimension: 20.0,
                            child: CircularProgressIndicator(color: kThemeApp),
                          ))
                      : Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(vertical: 18.0),
                          child: Text(
                            'No messenger to loadmore ',
                            style: TextStyleCustom.dynamicMediumTextStyle(
                                textColor: Colors.black54,
                                fontstyle: FontStyle.italic,
                                fontSize: 14.0),
                          )),
                ])),
            BlocProvider.value(
              value: _cubit,
              child: ChatTextInput(
                onChatSubmitted: (value) {
                  print('submit on chat page');
                  print(value);
                  if (value != null && value.isNotEmpty) {
                    _cubit.sendMessage(widget.chats, value);
                  }
                },
                chats: widget.chats,
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget loadingInprocess() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Center(
        child: ItemLoading(),
      ),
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
      showDialog(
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

  AppBar buildAppBar(BuildContext context, ChatsPageState state) {
    SizeExtension().init(context);
    final f = DateFormat('hh:mm a');
    final priority = ["Open", "Pending", "Solve"];
    final colorPri = [
      '#F83636'.HextoColor(),
      '#00B0FF'.HextoColor(),
      '#BDBDBD'.HextoColor(),
    ];
    return AppBar(
      elevation: 0,
      backgroundColor: kThemeApp,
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
          const Flexible(
            child: CircleAvatar(
              backgroundImage: AssetImage("assets/images/userunknow.png"),
            ),
          ),
          const SizedBox(width: kDefaultPadding * 0.7),
          Expanded(
            flex: 3,
            child: Text(
              widget.chats.name,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: SizeExtension.textSize(
                11.0,
              )),
            ),
          )
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(null),
          // icon: const Icon(Icons.local_phone),
          onPressed: () {
            customSnackBar(context);
          },
        ),
        // IconButton(
        //   icon: const Icon(Icons.videocam),
        //   onPressed: () {},
        // ),
        (state.status == Status.loading)
            ? PopupMenuButton(
                itemBuilder: (context) => [],
              )
            : PopupMenuButton<int>(
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 1,
                    child: Text(
                      "Infor Contact",
                      style: TextStyle(
                          color: Colors.black, fontWeight: FontWeight.w500),
                    ),
                  ),
                  const PopupMenuItem(
                    value: 2,
                    child: Text(
                      "Close Chat",
                      style: TextStyle(
                          color: Colors.black, fontWeight: FontWeight.w500),
                    ),
                  ),
                  // const PopupMenuItem(
                  //   value: 2,
                  //   child: Text(
                  //     "Create Ticket",
                  //     style: TextStyle(
                  //         color: Colors.black, fontWeight: FontWeight.w500),
                  //   ),
                  // ),
                  // const PopupMenuItem(
                  //   value: 3,
                  //   child: Text(
                  //     "Delete conversation",
                  //     style: TextStyle(
                  //         color: Colors.red, fontWeight: FontWeight.w400),
                  //   ),
                  // ),
                ],
                onSelected: (int menu) {
                  if (menu == 1) {
                    Navigator.of(context).push(CupertinoPageRoute(
                        builder: (context) => ScreenProfile(helper,
                            type: typeScreen.fromChat,
                            contact: convertModel(state.chatContact))));
                  }
                  if (menu == 2) {
                    Navigator.of(context)
                        .push(CupertinoPageRoute(builder: (context) {
                      return BlocProvider(
                        create: (context) => CloseChatCubit(TicketRepository()),
                        child:
                            ScreenCloseChat(chat: widget.chats.id.toString()),
                      );
                    }));
                  }
                  // else if (menu == 2) {
                  //   Navigator.of(context).push(
                  //       CupertinoPageRoute(builder: (context) => TicketPage()));
                  // } else if (menu == 3) {
                  //   _buildActionPriority(context, 'Leave Conversation',
                  //       _buildItemPriority(context, priority, colorPri));
                  // }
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

  Contact convertModel(ChatContact chat) {
    List<String> listAddress = [];
    List<String> listRelationTitle = [];
    List<String> listRelationColor = [];

    for (int i = 0; i < chat.address.length; i++) {
      listAddress.add(chat.address[i]);
    } //same   reduce
    String? resultAddress;
    resultAddress = listAddress.fold<String>(
        '', (previousValue, element) => previousValue + element);

    for (int i = 0; i < chat.relationTitle.length; i++) {
      listRelationTitle.add(chat.relationTitle[i]);
    }
    String resultRelationTitle = '';
    resultRelationTitle = listRelationTitle.fold<String>(
        '', (previousValue, element) => previousValue + element);

    for (int i = 0; i < chat.relationColor.length; i++) {
      listRelationColor.add(chat.relationColor[i]);
    }
    String resultRelationColor = '';
    resultRelationColor = listRelationColor.fold<String>(
        '', (previousValue, element) => previousValue + element);

    var data = Contact(
        zaloName: chat.zaloName,
        firstname: chat.firstname,
        id: chat.id,
        createByUpdate: chat.createByUpdate,
        dateCreate: chat.groupid,
        lastname: chat.lastname,
        fullname: chat.fullname,
        phone: chat.phone,
        email: chat.email,
        address: resultAddress,
        birthday: chat.birthday,
        facebookName: chat.facebookName,
        position: chat.position,
        relationTitle: resultRelationTitle,
        relationColor: resultRelationColor,
        groupTitle: chat.groupTitle,
        groupColor: chat.groupColor,
        getAssginAgent: chat.owner,
        getCustomer: [],
        getAllTag: chat.tagList);
    print('map to object:' + data.toString());
    return data;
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
            title: widget.chats.phone.isEmpty
                ? Text('Null Phone')
                : Text(
                    widget.chats.phone,
                    style: const TextStyle(color: Colors.blue),
                  ),
            onPressed: (context) {
              _handleCall(context, '8007');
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
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(15.0)),
                  color: kF4F4F4,
                ),
                child: DefaultTextStyle(
                    style: TextStyle(color: Colors.black),
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.center,
                          child: Container(
                            padding:
                                const EdgeInsets.only(top: 30.0, bottom: 15.0),
                            child: Text(txt,
                                style: const TextStyle(
                                    fontSize: 20.0,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20.0),
                          //child: Divider(color: Colors.black),
                        ),
                        widget
                      ],
                    ))),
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                  )),
            );
          },
          itemCount: status.length,
          shrinkWrap: true),
    ));
  }
}

final ButtonStyle raisedButtonStyle = ElevatedButton.styleFrom(
  foregroundColor: Colors.black87,
  primary: const Color.fromARGB(255, 11, 147, 115),
  minimumSize: const Size(88, 36),
  padding: const EdgeInsets.symmetric(horizontal: 16),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(2)),
  ),
);
