import 'dart:async';
import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/close_chat/close_chat_cubit.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/model/home/contacts/contact.dart';
import 'package:midesk/model/home/ticket/ticket/ticket_model.dart';
import 'package:midesk/respository/ticket_repository.dart';
import 'package:midesk/model/chat/MessageDetail.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/screen/chat/call/callscreen.dart';
import 'package:midesk/screen/navigation/Argument/agrument.dart';
import 'package:midesk/screen/navigation/router.dart';
import 'package:midesk/utils/app_string.dart';
import 'package:mifone_sdk_flutter/mifone_sdk_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../bloc/chat_bloc/page/chat_page_cubit.dart';
import 'package:flutter/cupertino.dart';
import '../../../../libs/src_action_sheets/bottom_sheet_action.dart';
import '../../../../libs/src_action_sheets/bottom_sheet_alert.dart';
import '../../../../libs/src_action_sheets/cancel_action.dart';
import '../../../../model/chat/Typing.dart';
import '../../../../model/user/User.dart';
import '../../../../utils/date_common.dart';
import '../../../../utils/preference_utils.dart';
import '../../../home_screen/bottomNav/customer/screen_profile.dart';
import '../../../home_screen/bottomNav/ticket/component/shimmer.dart';
import 'close_chat/screen_close_chat.dart';
import 'message_view.dart';
import 'chat_text_input.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../../../../model/chat/QuickChat.dart';

// ignore: must_be_immutable
class ChatPage extends StatefulWidget {
  ChatPage(
      {Key? key, required this.chats, required this.idKey, required this.flag})
      : super(key: key);
  ChatMessage chats;
  String idKey;
  int flag;

  @override
  ChatPageChild createState() => ChatPageChild();
}

class ChatPageChild extends State<ChatPage> {
  late ChatPageCubit _cubit;
  List<List<BaseMessenger>> messageChat = [];
  String? receivedMsg;
  final scrollController = ScrollController();
  List<DataQuick> dataQuickChat = [];
  //
  bool typing = false;
  bool onScrollController = false;

  var userMap = jsonDecode(PreferenceUtils.getString("profile")!);
  @override
  void initState() {
    super.initState();
    _cubit = context.read<ChatPageCubit>();
    _cubit.chatId = widget.chats.id;
    _cubit.initData(widget.chats.id_key.toString());
    scrollController.addListener(setupScrollController);
    _cubit.changeIdKey(widget.idKey);
    // _cubit.fetchTicketClose(id: widget.chats.id.toString());
  }

  @override
  void dispose() {
    _cubit.dispose();
    _cubit.close();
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

  _buildBody(BuildContext ctt) {
    var dataUser = User.fromJson(userMap);
    return BlocBuilder<ChatPageCubit, ChatsPageState>(
        builder: (context, state) {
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
        floatingActionButton: onScrollController
            ? Padding(
                padding: const EdgeInsets.only(bottom: 50),
                child: SizedBox(
                  height: 50,
                  width: 50,
                  child: FloatingActionButton(
                      backgroundColor: Colors.grey,
                      onPressed: () {
                        _onScrollHiden();
                      },
                      child: const Icon(
                        Icons.arrow_downward,
                        size: 16,
                      )).animate(
                    effects: [
                      FadeEffect(duration: 1.0.seconds),
                    ],
                  ),
                ),
              )
            : null,
        backgroundColor: 'E2E9F1'.HextoColor(),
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
          child:
              // Column(
              //   crossAxisAlignment: CrossAxisAlignment.start,
              //   children: [
              //     Expanded(
              //         child: ListView(
              //             reverse: true,
              //             physics: const BouncingScrollPhysics(),
              //             controller: scrollController,
              //             children: [
              //           for (var data in state.newListen)
              //             MessageView(
              //               chat: data,
              //               id: state.chatContact.id,
              //             ),
              //           for (var item in messageChat) ...[
              //             for (var chatView in item)
              //               MessageView(chat: chatView, id: state.chatContact.id),
              //             Align(
              //               alignment: Alignment.center,
              //               child: Text(
              //                 DateCommon.dateTime(item.first.datecreate).toString(),
              //                 style: const TextStyle(fontSize: 10),
              //               ),
              //             ),
              //           ],
              //           (state.canLoadmore == true)
              //               ? Center(
              //                   child: Container(
              //                   margin: const EdgeInsets.symmetric(vertical: 5.0),
              //                   width: 20.0,
              //                   height: 20.0,
              //                   child: const CircularProgressIndicator(
              //                     color: kThemeApp,
              //                   ),
              //                 ))
              //               : Container(
              //                   alignment: Alignment.center,
              //                   margin: const EdgeInsets.symmetric(vertical: 8.0),
              //                   child: const Text(
              //                     'No more chat to load ',
              //                     style: TextStyle(
              //                         fontStyle: FontStyle.italic,
              //                         fontSize: 14.0,
              //                         color: Colors.black54),
              //                   ),
              //                 )
              //         ])),
              //     BlocProvider.value(
              //       value: _cubit,
              //       child: ChatTextInput(
              //         onChatSubmitted: (value) {
              //           print('submit on chat page');
              //           print(value);
              //           if (value != null && value.isNotEmpty) {
              //             _cubit.sendMessage(widget.chats, value);
              //           }
              //         },
              //         chats: widget.chats,
              //       ),
              //     ),
              //   ],
              // ),
              Column(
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
                        Container(
                          padding: const EdgeInsets.only(
                            left: 10.0,
                          ),
                          child: state.typing == false
                              ? null
                              : Stack(
                                  children: [
                                    const TypingIndicator(showIndicator: true),
                                    Positioned(
                                      top: 30.0,
                                      left: 15.0,
                                      child: Text(
                                        '${state.fullname} is typing...',
                                        style: const TextStyle(
                                            fontSize: 9.0,
                                            color: Colors.green,
                                            fontStyle: FontStyle.italic),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                        for (var data in state.newListen)
                          MessageView(
                            chat: data,
                            id: state.chatContact.id,
                          ),
                        for (var item in messageChat) ...[
                          for (var chatView in item)
                            MessageView(
                                chat: chatView, id: state.chatContact.id),
                          // Container(
                          //   margin: const EdgeInsets.only(right: 12),
                          //   alignment: Alignment.centerRight,
                          //   child: Text(
                          //     (item.first.name ?? ''),
                          //     style: const TextStyle(
                          //         fontSize: 13, fontWeight: FontWeight.bold),
                          //   ),
                          // ),
                          Align(
                            alignment: Alignment.center,
                            child: Text(
                              DateCommon.dateTime(item.first.datecreate)
                                  .toString(),
                              style: const TextStyle(fontSize: 10),
                            ),
                          ),
                        ],
                        (state.canLoadmore == true)
                            ? Center(
                                child: Container(
                                margin:
                                    const EdgeInsets.symmetric(vertical: 5.0),
                                width: 20.0,
                                height: 20.0,
                                child: const CircularProgressIndicator(
                                  color: kThemeApp,
                                ),
                              ))
                            : Container(
                                alignment: Alignment.center,
                                margin:
                                    const EdgeInsets.symmetric(vertical: 8.0),
                                child: const Text(
                                  'No more chat to load ',
                                  style: TextStyle(
                                      fontStyle: FontStyle.italic,
                                      fontSize: 14.0,
                                      color: Colors.black54),
                                ),
                              )
                      ]),
                  if (state.newMess == true &&
                      (state.newListen.first.replyby !=
                          dataUser.data_user.agent_id))
                    Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 6.0),
                          decoration: const BoxDecoration(
                              color: Colors.black45,
                              borderRadius:
                                  BorderRadius.all(Radius.circular(20))),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: 2.0, horizontal: 6.0),
                            child: Text(
                              'New message',
                              style: TextStyle(
                                  fontSize: 15.0,
                                  color: Colors.white,
                                  fontStyle: FontStyle.italic),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ))
                ],
              )),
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

  AppBar buildAppBar(BuildContext context, ChatsPageState state) {
    print('[CHAT PAGE]  ${widget.chats.toString()}');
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
      title: GestureDetector(
        onTap: () {
          ArgInforContact data = ArgInforContact(id: state.chatContact.id);

          Navigator.pushNamed(context, RoutePaths.screen_inforContact,
              arguments: data);
        },
        child: Row(
          children: [
            Flexible(
                child: (widget.chats.avatar.contains('https'))
                    ? CircleAvatar(
                        backgroundImage:
                            CachedNetworkImageProvider(widget.chats.avatar),
                      )
                    : const CircleAvatar(
                        backgroundImage:
                            AssetImage('assets/images/userunknow.png'),
                      )),
            const SizedBox(width: kDefaultPadding * 0.7),
            Expanded(
              flex: 3,
              child: Text(
                widget.chats.name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14.0,
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        widget.chats.phone.isEmpty
            ? IconButton(
                //icon: const Icon(null),
                icon: const Icon(null),
                onPressed: () {
                  //customSnackBar(context);
                },
              )
            : IconButton(
                //icon: const Icon(null),
                icon: const Icon(Icons.local_phone),
                onPressed: () {
                  customSnackBar(context, widget.chats.phone);
                },
              ),
        (state.status == Status.loading)
            ? PopupMenuButton(
                padding: EdgeInsets.zero,
                itemBuilder: (context) => [],
              )
            : PopupMenuButton<int>(
                padding: EdgeInsets.zero,
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 1,
                    child: Text(
                      "Contact Profile",
                      style: TextStyle(
                          color: Colors.black, fontWeight: FontWeight.w500),
                    ),
                  ),

                  if (state.ticket != const Ticketdetail.empty())
                    const PopupMenuItem(
                      value: 2,
                      child: Text(
                        "Close Chat",
                        style: TextStyle(
                            color: Colors.black, fontWeight: FontWeight.w500),
                      ),
                    ),
                  const PopupMenuItem(
                    value: 3,
                    child: Text(
                      "Ticket History",
                      style: TextStyle(
                          color: Colors.black, fontWeight: FontWeight.w500),
                    ),
                  ),
                  // if (state.idTicket == true)
                  const PopupMenuItem(
                    value: 4,
                    child: Text(
                      "Ticket",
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
                    ArgInforContact data =
                        ArgInforContact(id: state.chatContact.id);

                    Navigator.pushNamed(context, RoutePaths.screen_inforContact,
                        arguments: data);
                  }
                  if (menu == 2) {
                    Navigator.of(context)
                        .push(CupertinoPageRoute(builder: (context) {
                      return BlocProvider.value(
                        value: _cubit,
                        // create: (context) => CloseChatCubit(TicketRepository()),
                        child: ScreenCloseChat(
                            flag: widget.flag,
                            chat: widget.chats.id.toString(),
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
                        id: state.chatContact.id, type: typeScreen.fromChat);
                    Navigator.pushNamed(context, RoutePaths.screen_inforContact,
                        arguments: data);
                  }
                  if (menu == 4) {
                    Navigator.pushNamed(context, RoutePaths.screen_ticketDetail,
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
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: kWhiteColor,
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
    if (MifoneSdkFlutter.instance
            .getRegisteredState()
            .contains("RegistrationStateEnum.REGISTRATION_FAILED") ||
        MifoneSdkFlutter.instance
            .getRegisteredState()
            .contains("RegistrationStateEnum.NONE") ||
        MifoneSdkFlutter.instance
            .getRegisteredState()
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
                MifoneSdkFlutter.instance
                    .makeCall(widget.chats.phone); // 0768673001 // 0938790617
                Navigator.push(
                    context,
                    CupertinoPageRoute(
                      builder: (context) =>
                          CallScreenWidget(widget.chats.phone),
                    ));
              }),
        ],
        cancelAction: CancelAction(title: const Text('Cancel')),
      );
    }
  }

  // customSnackBar(BuildContext context) {
  //   showAdaptiveActionSheet(
  //     context: context,
  //     title: const Text(
  //       'Would you like to call the number',
  //       textAlign: TextAlign.center,
  //       style: TextStyle(fontSize: 16.0, color: Colors.black),
  //     ),
  //     androidBorderRadius: 30,
  //     actions: <BottomSheetAction>[
  //       BottomSheetAction(
  //           title: Text(
  //             widget.chats.phone,
  //             style: const TextStyle(color: Colors.blue),
  //           ),
  //           onPressed: (context) {
  //             Navigator.of(context).pop();
  //             if (MifoneSdkFlutter.instance
  //                     .getRegisteredState()
  //                     .contains("RegistrationStateEnum.REGISTRATION_FAILED") ||
  //                 MifoneSdkFlutter.instance
  //                     .getRegisteredState()
  //                     .contains("RegistrationStateEnum.NONE") ||
  //                 MifoneSdkFlutter.instance
  //                     .getRegisteredState()
  //                     .contains("RegistrationStateEnum.UNREGISTERED")) {
  //               Fluttertoast.showToast(
  //                 msg: "User is not logged in connection!",
  //                 toastLength: Toast.LENGTH_SHORT,
  //                 gravity: ToastGravity.BOTTOM,
  //                 timeInSecForIosWeb: 1,
  //                 backgroundColor: const Color.fromARGB(255, 109, 109, 109),
  //                 textColor: Colors.white,
  //                 fontSize: 16.0,
  //               );
  //             } else if (MifoneSdkFlutter.instance
  //                 .getRegisteredState()
  //                 .contains("RegistrationStateEnum.REGISTERED")) {
  //               MifoneSdkFlutter.instance
  //                   .makeCall(widget.chats.phone); // 0768673001 // 0938790617
  //               Navigator.push(
  //                   context,
  //                   CupertinoPageRoute(
  //                     builder: (context) =>
  //                         CallScreenWidget(widget.chats.phone),
  //                   ));
  //             }
  //             // MifoneSdkFlutter.instance
  //             //     .makeCall("0938790617"); // 0768673001 // 0938790617
  //             // Navigator.push(
  //             //     context,
  //             //     CupertinoPageRoute(
  //             //       builder: (context) => CallScreenWidget("0938790617"),
  //             //     ));
  //           }),
  //     ],
  //     cancelAction: CancelAction(
  //         title: const Text(
  //             'Cancel')), // onPressed parameter is optional by default will dismiss the ActionSheet
  //   );
  // }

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
