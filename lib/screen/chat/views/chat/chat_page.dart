import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/components/text_customize.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/model/home/contacts/contact.dart';
import 'package:midesk/model/chat/MessageDetail.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/screen/home_screen/home_screen.dart';
import 'package:midesk/screen/navigation/Argument/agrument.dart';
import 'package:midesk/screen/navigation/router.dart';
import 'package:midesk/service/isar_service/isar_service.dart';
import 'package:midesk/service/mifone_service.dart';
import 'package:midesk/utils/app_string.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../bloc/chat_bloc/page/chat_page_cubit.dart';
import 'package:flutter/cupertino.dart';
import '../../../../libs/src_action_sheets/bottom_sheet_action.dart';
import '../../../../libs/src_action_sheets/bottom_sheet_alert.dart';
import '../../../../libs/src_action_sheets/cancel_action.dart';
import '../../../../model/chat/Typing.dart';
import '../../../../model/user/user_locator.dart';
import '../../../../service/service_location.dart';
import '../../../home_screen/bottomNav/customer/screen_profile.dart';
import '../../../home_screen/bottomNav/ticket/component/shimmer.dart';
import 'close_chat/screen_close_chat.dart';
import 'message_view.dart';
import 'chat_text_input.dart';
import '../../../../model/chat/QuickChat.dart';

// ignore: must_be_immutable
class ChatPage extends StatefulWidget {
  ChatPage(
      {Key? key,
      required this.chats,
      required this.idKey,
      required this.flag,
      this.countNewChat = -1,
      this.newChats = const []})
      : super(key: key);
  ChatMessage chats;
  String idKey;
  int countNewChat;
  int flag;
  List<ChatMessage> newChats;

  @override
  ChatPageChild createState() => ChatPageChild();
}

class ChatPageChild extends State<ChatPage> {
  late ChatPageCubit _cubit;
  List<ChatDataChild> messageChat = [];
  String? receivedMsg;
  final scrollController = ScrollController();
  List<DataQuick> dataQuickChat = [];
  bool typing = false;
  bool onScrollController = false;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<ChatPageCubit>();
    _cubit.chatId = widget.chats.id;
    _cubit.initData(widget.chats.id_key, false,
        dataChat: widget.newChats, countNewChat: widget.countNewChat);
    scrollController.addListener(setupScrollController);
    _cubit.changeIdKey(widget.idKey);
    // _cubit.fetchTicketClose(id: widget.chats.id.toString());
  }

  @override
  void dispose() {
    super.dispose();
    _cubit.dispores();
    mountedSocket = false;
  }

  void setupScrollController() {
    if (scrollController.position.maxScrollExtent ==
        scrollController.position.pixels) {
      _cubit.fetchDetailLoadMore(id: widget.idKey);
    }
  }

  // ignore: unused_field
  late String _selectedPriority = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Expanded(child: _buildBody(context))])
      ]),
    );
  }

  _onScrollHiden() {
    setState(() {
      onScrollController = !onScrollController;
    });
    scrollController.animateTo(0,
        duration: const Duration(milliseconds: 1000), curve: Curves.easeInOut);
  }

  loadingWidget() {
    return Center(
        child: Container(
            margin: const EdgeInsets.symmetric(vertical: 5.0),
            width: 20.0,
            height: 20.0,
            child: const CircularProgressIndicator(color: kThemeApp)));
  }

  _buildBody(BuildContext ctt) {
    return BlocBuilder<ChatPageCubit, ChatsPageState>(
        builder: (context, state) {
      String timeCreate = DateTime.now().millisecondsSinceEpoch.toString();
      if (state.status == Status.loading) {
        return Scaffold(
            appBar: AppBar(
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
            body: Center(child: Text(state.mess)));
      }

      return Scaffold(
          floatingActionButton: Container(
              padding: const EdgeInsets.only(bottom: 80.0),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                if (onScrollController)
                  Padding(
                      padding: const EdgeInsets.only(bottom: 10.0),
                      child: SizedBox(
                          height: 40.0,
                          width: 40.0,
                          child: Tooltip(
                            message: "Jump to bottom",
                            child: FloatingActionButton(
                                    backgroundColor: Colors.grey,
                                    onPressed: () {
                                      _onScrollHiden();
                                    },
                                    child: const Icon(
                                        Icons.keyboard_double_arrow_down,
                                        size: 16))
                                .animate(effects: [
                              FadeEffect(duration: 1.0.seconds)
                            ]),
                          ))),
                if (state.countNewMess != 0)
                  Stack(alignment: AlignmentDirectional.topEnd, children: [
                    SizedBox(
                        height: 40.0,
                        width: 40.0,
                        child: FloatingActionButton(
                            backgroundColor: kThemeApp,
                            onPressed: () async {
                              _cubit.addNewChat(widget.idKey);
                              await IsarService()
                                  .changeSeenChatMessage(widget.idKey);
                            },
                            child: const Icon(Icons.maps_ugc_outlined))),
                    Positioned(
                        top: 4.0,
                        child: Container(
                            decoration: const BoxDecoration(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(10.0)),
                                color: Colors.red),
                            height: 10.0,
                            width: 10.0
                            // alignment: Alignment.center,
                            // child: Text(
                            //   '${state.countNewMess}',
                            //   style: const TextStyle(color: kWhiteColor),
                            // ),
                            ))
                  ])
              ])),
          backgroundColor: ColorHex.kBackgroundChat.HexToColor(),
          appBar: buildAppBar(context, state),
          body: NotificationListener<UserScrollNotification>(
              onNotification: (notification) {
                if (notification.direction == ScrollDirection.forward) {
                  setState(() {
                    onScrollController = false;
                  });
                } else if (notification.direction == ScrollDirection.reverse) {
                  setState(() {
                    onScrollController = true;
                  });
                }
                return true;
              },
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                        child: Stack(
                      children: [
                        ListView(
                            reverse: true,
                            physics: const BouncingScrollPhysics(),
                            controller: scrollController,
                            children: [
                              if (state.loadChatCheckTime)
                                Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 6.0),
                                    child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          loadingWidget(),
                                          // AnimatedTextKit(animatedTexts: [
                                          //   TyperAnimatedText(
                                          //       'Loading new messages',
                                          //       textStyle: const TextStyle(
                                          //           color: Colors.grey))
                                          // ])
                                        ])),
                              Container(
                                  padding: const EdgeInsets.only(
                                    left: 10.0,
                                  ),
                                  child: state.typing == false
                                      ? null
                                      : Stack(children: [
                                          const TypingIndicator(
                                              showIndicator: true),
                                          Positioned(
                                              top: 30.0,
                                              left: 15.0,
                                              child: Text(
                                                  '${state.fullname} is typing...',
                                                  style: const TextStyle(
                                                      fontSize: 9.0,
                                                      color: Colors.green,
                                                      fontStyle:
                                                          FontStyle.italic),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis))
                                        ])),
                              if (state.isSended)
                                Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      MessageView(
                                          chat: BaseMessenger().copyWith(
                                              message: state.content,
                                              reply: 1,
                                              name: locator
                                                  .get<UserLocator>()
                                                  .getUser()
                                                  .data_user
                                                  .fullname),
                                          datetime: timeCreate,
                                          idKey: widget.idKey,
                                          id: state.chatContact.id),
                                      Padding(
                                          padding: const EdgeInsets.only(
                                              bottom: 5.0, right: 20.0),
                                          child: Container(
                                              alignment: Alignment.centerRight,
                                              child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    const SizedBox(),
                                                    Container(
                                                        decoration: const BoxDecoration(
                                                            color: kC3C3C3,
                                                            borderRadius:
                                                                BorderRadius.all(
                                                                    Radius.circular(
                                                                        12.0))),
                                                        child: Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                        .symmetric(
                                                                    vertical:
                                                                        4.0,
                                                                    horizontal:
                                                                        6.0),
                                                            child: AnimatedTextKit(
                                                                animatedTexts: [
                                                                  TyperAnimatedText(
                                                                      translation(
                                                                              context)
                                                                          .sending,
                                                                      textStyle:
                                                                          const TextStyle(
                                                                              fontSize: 9.0))
                                                                ])))
                                                  ])))
                                    ]),
                              for (var data in state.newListen)
                                MessageView(
                                  chat: data,
                                  datetime: data.datecreate.toString(),
                                  idKey: widget.idKey,
                                  id: state.chatContact.id,
                                ),
                              for (var item in messageChat) ...[
                                for (var chatView in item.data)
                                  MessageView(
                                      chat: chatView,
                                      datetime:
                                          item.data.first.datecreate.toString(),
                                      idKey: widget.idKey,
                                      id: state.chatContact.id),
                                // Container(
                                //   margin: const EdgeInsets.only(right: 12),
                                //   alignment: Alignment.centerRight,
                                //   child: Text(
                                //     (item.first.name ?? ''),
                                //     style: const TextStyle(
                                //         fontSize: 13, fontWeight: FontWeight.bold),
                                //   ),
                                // ),
                                // Align(
                                //   alignment: Alignment.center,
                                //   child: item.data.isNotEmpty
                                //       ? Text(
                                //           '${DateCommon.dateTime(item.data.first.datecreate)}',
                                //           style: const TextStyle(fontSize: 10),
                                //         )
                                //       : const Text(''),
                                // ),
                              ],
                              (state.canLoadmore == true)
                                  ? loadingWidget()
                                  : Container(
                                      alignment: Alignment.center,
                                      margin: const EdgeInsets.symmetric(
                                          vertical: 8.0),
                                      child: const Text('No more chat to load ',
                                          style: TextStyle(
                                              fontStyle: FontStyle.italic,
                                              fontSize: 14.0,
                                              color: Colors.black54)))
                            ]),
                        if (state.newMess == true &&
                            state.newListen.isNotEmpty &&
                            (state.newListen.first.replyby !=
                                locator
                                    .get<UserLocator>()
                                    .getUser()
                                    .data_user
                                    .agent_id))
                          Align(
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                  margin: const EdgeInsets.only(bottom: 6.0),
                                  decoration: const BoxDecoration(
                                      color: Colors.black45,
                                      borderRadius: BorderRadius.all(
                                          Radius.circular(20))),
                                  child: const Padding(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 2.0, horizontal: 6.0),
                                      child: Text('New message',
                                          style: TextStyle(
                                              fontSize: 15.0,
                                              color: Colors.white,
                                              fontStyle: FontStyle.italic),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis)))),
                      ],
                    )),
                    BlocProvider.value(
                        value: _cubit,
                        child: Container(
                            color: Colors.white,
                            padding: const EdgeInsets.only(bottom: 30),
                            child: ChatTextInput(
                                onChatSubmitted: (value) {
                                  print('submit on chat page');
                                  print(value);
                                  if (value != null && value.isNotEmpty) {
                                    _cubit.sendMessage(widget.chats, value);
                                  }
                                },
                                chats: widget.chats)))
                  ])));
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

  AppBar buildAppBar(BuildContext context, ChatsPageState state) {
    print('[CHAT PAGE]  ${widget.chats.toString()}');
    return AppBar(
      elevation: 0,
      automaticallyImplyLeading: false,
      leading: IconButton(
        icon: const Icon(
          Icons.keyboard_backspace_rounded,
        ),
        onPressed: () => {
          Navigator.pop(context),
        },
      ),
      title: BlocBuilder<ChatPageCubit, ChatsPageState>(
        builder: (context, state) {
          return GestureDetector(
            onTap: () {
              ArgInforContact data = ArgInforContact(
                  id: state.chatContact.id,
                  tContact: typeContact.fromChat,
                  idKey: widget.idKey);

              Navigator.pushNamed(context, RoutePaths.screen_inforContact,
                      arguments: data)
                  .whenComplete(() {
                _cubit.initData(widget.chats.id_key, true);
              });
            },
            child: Row(children: [
              Flexible(
                  child: (widget.chats.avatar.contains('https'))
                      ? CircleAvatar(
                          backgroundImage:
                              CachedNetworkImageProvider(widget.chats.avatar))
                      : const CircleAvatar(
                          backgroundImage:
                              AssetImage('assets/images/userunknow.png'))),
              const SizedBox(width: kDefaultPadding * 0.7),
              Expanded(
                  flex: 3,
                  child: Text(widget.chats.name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14.0)))
            ]),
          );
        },
      ),
      actions: [
        Container(
            margin: const EdgeInsets.symmetric(vertical: 15.0),
            padding: const EdgeInsets.only(right: 10.0),
            width: 35.0,
            child:
                // state.idTicket
                // ?
                BlocProvider.value(
              value: _cubit,
              child: PopupMenuButton<int>(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.0)),
                  padding: EdgeInsets.zero,
                  itemBuilder: (context) => [
                        PopupMenuItem(
                            value: 1,
                            child: Text(translation(context).contactProfile,
                                style: TextStyleCustom.dynamicBoldTextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16))),
                       if (state.idTicket == true)
                            PopupMenuItem(
                                value: 2,
                                child: Text(translation(context).closeChat,
                                    style: TextStyleCustom.dynamicBoldTextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 16))),
                            // : PopupMenuItem(
                            //     value: 2,
                            //     child: Text('sasd',
                            //         style: TextStyleCustom.dynamicBoldTextStyle(
                            //             fontWeight: FontWeight.w500,
                            //             fontSize: 16))),
                        PopupMenuItem(
                            value: 3,
                            child: Text(translation(context).ticketHistory,
                                style: TextStyleCustom.dynamicBoldTextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16))),
                        // state.idTicket == true
                        //     ?
                        PopupMenuItem(
                            value: 4,
                            child: Text(translation(context).ticket,
                                style: TextStyleCustom.dynamicBoldTextStyle(
                                    fontWeight: FontWeight.w500, fontSize: 16)))
                        // : const PopupMenuItem(child: CircularProgressIndicator()
                        // )
                      ],
                  onSelected: (int menu) {
                    if (menu == 1) {
                      ArgInforContact data = ArgInforContact(
                          id: state.chatContact.id,
                          idKey: widget.idKey,
                          tContact: typeContact.fromChat);

                      Navigator.pushNamed(
                              context, RoutePaths.screen_inforContact,
                              arguments: data)
                          .whenComplete(() {
                        _cubit.initData(widget.chats.id_key, true);
                      });
                    }
                    if (menu == 2) {
                      Navigator.of(context)
                          .push(CupertinoPageRoute(builder: (context) {
                        return BlocProvider.value(
                          value: _cubit,
                          // create: (context) => CloseChatCubit(TicketRepository()),
                          child: ScreenCloseChat(
                              id: state.data.idChat,
                              flag: widget.flag,
                              idkey: widget.idKey,
                              ticket: state.ticket),
                        );
                      }));
                      // Navigator.of(context)
                      //     .push(CupertinoPageRoute(builder: (context) {
                      //   return BlocProvider(
                      //     create: (context) => CloseChatCubit(TicketRepository()),
                      //     child: ScreenCloseChat(
                      //         flag: widget.flag,
                      //         chat: widget.chats.id.toString(),
                      //         ticket: state.ticket),
                      //   );
                      // }));
                    }
                    if (menu == 3) {
                      ArgInforContact data = ArgInforContact(
                          tContact: typeContact.fromChat,
                          id: state.chatContact.id,
                          type: typeScreen.fromChat,
                          idKey: widget.idKey);
                      Navigator.pushNamed(
                          context, RoutePaths.screen_inforContact,
                          arguments: data);
                    }
                    if (menu == 4) {
                      Navigator.pushNamed(
                          context, RoutePaths.screen_ticketDetail,
                          arguments: ArgDetailTicket(id: state.ticket.id));
                    }
                    // else if (menu == 2) {
                    //   Navigator.of(context).push(
                    //       CupertinoPageRoute(builder: (context) => TicketPage()));
                    // } else if (menu == 3) {
                    //   _buildActionPriority(context, 'Leave Conversation',
                    //       _buildItemPriority(context, priority, colorPri));
                    // }
                  },
                  icon: const Icon(Icons.more_vert_rounded, color: kWhiteColor),
                  offset: const Offset(0, 40.0)),
            )
            // : const CircularProgressIndicator()
            )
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

    List<GetCustomer> customersConvert = chat.company.map((company) {
      return GetCustomer(fullname: company.fullname);
    }).toList();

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
        groupTitle: chat.group.group_name,
        groupColor: chat.group.color,
        getAssginAgent: chat.owner,
        getCustomer: customersConvert,
        getAllTag: chat.tagList);
    print('map to object Data to ChatData:' + data.toString());
    return data;
  }

  customSnackBar(BuildContext context, String phone) {
    if (MifoneService.instance
            .getStateRegistered()
            .contains("RegistrationStateEnum.REGISTRATION_FAILED") ||
        MifoneService.instance
            .getStateRegistered()
            .contains("RegistrationStateEnum.NONE") ||
        MifoneService.instance
            .getStateRegistered()
            .contains("RegistrationStateEnum.UNREGISTERED")) {
      showAdaptiveActionSheet(
        context: context,
        title: Text(
          'Would you like to call the ($phone)',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16.0, color: Colors.black),
        ),
        androidBorderRadius: 30,
        actions: <BottomSheetAction>[
          BottomSheetAction(
              title: const Text(
                'Call by phone',
                style: TextStyle(color: Colors.blue, fontSize: 18),
              ),
              onPressed: (context) async {
                final url = 'tel:$phone';
                if (await canLaunch(url)) {
                  await launch(url);
                } else {
                  throw 'Không thể gọi số điện thoại $url';
                }
              }),
        ],
        cancelAction: CancelAction(title: const Text('Cancel')),
      );
    } else {
      showAdaptiveActionSheet(
        context: context,
        title: Text(
          'Would you like to call the ($phone)',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16.0, color: Colors.black),
        ),
        androidBorderRadius: 30,
        actions: <BottomSheetAction>[
          BottomSheetAction(
              title: const Text(
                'Call by phone',
                style: TextStyle(color: Colors.blue, fontSize: 18),
              ),
              onPressed: (context) async {
                final url = 'tel:$phone';
                if (await canLaunch(url)) {
                  await launch(url);
                } else {
                  throw 'Không thể gọi số điện thoại $url';
                }
              }),
          BottomSheetAction(
              title: const Text(
                'Call by MiDesk',
                style: TextStyle(color: Colors.blue, fontSize: 18),
              ),
              onPressed: (context) {
                Navigator.of(context).pop();
                MifoneService.instance.makeCall(
                    phone: widget.chats.phone); // 0768673001 // 0938790617
                // Navigator.push(
                //     context,
                //     CupertinoPageRoute(
                //       builder: (context) =>
                //           CallScreenWidget(widget.chats.phone),
                //     ));
              }),
        ],
        cancelAction: CancelAction(title: const Text('Cancel')),
      );
    }
  }
}

final ButtonStyle raisedButtonStyle = ElevatedButton.styleFrom(
    foregroundColor: Colors.black87,
    primary: const Color.fromARGB(255, 11, 147, 115),
    minimumSize: const Size(88, 36),
    padding: const EdgeInsets.symmetric(horizontal: 16),
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(2))));
