import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:lottie/lottie.dart';
import 'package:midesk/components/snackCustom.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/model/chat/AgentOnline.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/model/chat/MessageDetail.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_new_ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_imagemore.dart';
import 'package:midesk/screen/home_screen/home_screen.dart';
import 'package:midesk/screen/navigation/Argument/agrument.dart';
import 'package:midesk/screen/navigation/router.dart';
import 'package:midesk/utils/accessories/size/scale_size.dart';
import 'package:mime/mime.dart';

import '../../../../bloc/chat_bloc/page/chat_page_cubit.dart';
import '../../../../model/chat/QuickChat.dart';
import '../../../../model/chat/Typing.dart';
import '../../../../model/home/ticket/ticket/tags.dart';
import '../../../../service/isar_service/isar_service.dart';
import '../../../../utils/scroll_to_index/item_positions_listener.dart';
import '../../../../utils/scroll_to_index/scroll_offset_listener.dart';
import '../../../../utils/scroll_to_index/scrollable_positioned_list.dart';
import '../../../../utils/translateError.dart';
import '../../../home_screen/bottomNav/customer/screen_profile.dart';
import '../../../home_screen/bottomNav/ticket/component/shimmer.dart';
import '../../../home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';
import '../../components/item_pinMess.dart';
import 'chat_text_input.dart';
import 'close_chat/screen_close_chat.dart';
import 'message_view.dart';

// ignore: must_be_immutable
class ChatPage extends StatefulWidget {
  ChatPage(
      {Key? key,
      this.typeChat = '',
      required this.chats,
      required this.idKey,
      required this.idChat,
      required this.avatar,
      required this.flag,
      this.countNewChat = -1,
      this.newChats = const []})
      : super(key: key);
  ChatMessage chats;
  String avatar;
  String idKey;
  String? typeChat;
  int countNewChat;
  int flag;
  int idChat;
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
  Timer? _debounce;
  var chatBackup = ChatMessage();
  final ItemScrollController itemScrollController = ItemScrollController();
  final ScrollOffsetController scrollOffsetController = ScrollOffsetController();
  final ItemPositionsListener itemPositionsListener = ItemPositionsListener.create();
  final ScrollOffsetListener scrollOffsetListener = ScrollOffsetListener.create();
  bool? chatSolved;
  @override
  void initState() {
    super.initState();
    _cubit = context.read<ChatPageCubit>();
    _cubit.chatId = widget.chats.id;
    _cubit
        .initData(widget.chats,
            dataChat: widget.newChats, countNewChat: widget.countNewChat, typeChat: widget.typeChat)
        .then((value) {
      _cubit.getTemplateMessage();
      _cubit.fetchTags();
      _cubit.getChatsPined(widget.idKey);
    });
    _cubit.changeIdKey(widget.idKey);
    scrollController.addListener(setupScrollController);
    itemPositionsListener.itemPositions.addListener(scrollListener);
    chatBackup = widget.chats;

    // _cubit.fetchTicketClose(id: widget.chats.id.toString());

    //chat solved -> hide feature forwarding chat another agent
    chatSolved = widget.flag == 0;
  }

  void scrollListener() {
    final indices = itemPositionsListener.itemPositions.value
        .map((position) => position.index)
        .toList(); //element display on screen
    log('index indices== $indices');
    log('length chat== ${_cubit.state.chatMessage.length}');
    if (indices.contains(_cubit.state.chatMessage.length - 1) && _cubit.getCurrentStateLoadMore()) {
      // Người dùng đã cuộn đến cuối danh sách noti
      if (_debounce?.isActive ?? false) _debounce?.cancel(); //delay 1 seconds
      _debounce = Timer(const Duration(milliseconds: 1000), () async {
        // do something with query
        if (widget.typeChat != 'comment') {
          print('Đã cuộn đến cuối danh sách');
          await _cubit.fetchDetailLoadMore(
              id: widget.idKey, type: widget.typeChat, channel: widget.chats.channel);
        }
        if (_cubit.state.selectedPin != 0) {
          print(
              'selectedPin ${_cubit.state.selectedPin} chatData2 ${_cubit.state.chatMessage.length}');
          Future.delayed(const Duration(milliseconds: 500), () {
            if (_cubit.state.selectedPin + 2 >= _cubit.state.chatMessage.length) {
              itemScrollController.scrollTo(
                  index: _cubit.state.chatMessage.length,
                  duration: const Duration(seconds: 1),
                  curve: Curves.easeOut);
            } else {
              itemScrollController.scrollTo(
                  index: _cubit.state.selectedPin,
                  duration: const Duration(seconds: 1),
                  curve: Curves.easeOut);
              _cubit.updateMessPins(selectPin: 0, data: BaseMessenger());
            }
          });
        }
      });
    }
  }

  @override
  void dispose() {
    super.dispose();
    _cubit.dispose();
    mountedSocket = false;
  }

  void setupScrollController() {
    print('scrooll ne');
    if (mounted) {
      print('scrooll ne');
      // if (scrollController.position.maxScrollExtent == scrollController.position.pixels) {
      //   _cubit.fetchDetailLoadMore(id: widget.idKey);
      // }
    }
  }

  // ignore: unused_field
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: BlocConsumer<ChatPageCubit, ChatsPageState>(listener: (ctt, state) {
          print("current mess ${state.mess}");
          if (state.status == Status.handleByStatusCode || state.status == Status.noInternet) {
            FunctionCommon().dialogHandleByStatusCode(state.mess, state.mess, () {
              Navigator.pop(context);
            });
          }
          if (state.mess == 'Reconnect OA' || state.mess == 'DisconnectZalo') {
            // ScaffoldMessenger.of(ctt).showSnackBar(SnackBar(backgroundColor: Colors.redAccent, content: Text("${state.mess}")));
            MySnackBar.showSnackBar(context,
                title: TranslateError.changeLanguageError(state.mess), color: kredAccent);
          }
          // if (state.status == Status.handleByStatusCode && state.mess == 'ExistMess') {
          //   ScaffoldMessenger.of(ctt).showSnackBar(const SnackBar(content: Text('Tin nhắn này đã được ghim')));
          // }
          log('STATUS ${state.status}');
          if (state.status == Status.loadFileFail) {
            ScaffoldMessenger.of(ctt).showSnackBar(const SnackBar(
                backgroundColor: Colors.redAccent,
                content: Text('Cant load file ,because file more than 1MB')));
          }
          if (state.mess == 'You can not send this file') {
            MySnackBar.showSnackBar(ctt,
                title: 'This file type is not supported, please choose another file',
                color: kredAccent);
          }
          // if (state.mess == "ExistMess" || state.mess == "PinedMess") {
          //   bool existMess = state.mess == "ExistMess";
          //   MySnackBar.showSnackBar(context,
          //       title: existMess ? translation(context).existMessPin : translation(context).success,
          //       color: existMess ? Colors.red : kThemeApp,
          //       icon: existMess ? Icon(null) : Icon(Icons.close));
          //   // ScaffoldMessenger.of(ctt)
          //   //     .showSnackBar(SnackBar(backgroundColor: Colors.redAccent, content: Text(translation(context).existMessPin)));
          // }
          if (state.mess == 'add tag success' || state.mess == 'add tag fail') {
            ScaffoldMessenger.of(ctt).showSnackBar(SnackBar(
                padding: const EdgeInsets.all(6.0),
                backgroundColor: state.mess == 'add tag success' ? kThemeApp : kredAccent,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
                content: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    (state.mess == 'add tag success')
                        ? SizedBox(
                            height: 30.0,
                            width: 30.0,
                            child: Lottie.asset('assets/lottie/checked.json',
                                animate: true, height: 35.0, width: 35.0))
                        : const SizedBox(height: 30.0),
                    const SizedBox(width: 5.0),
                    Text(
                        state.mess == 'add tag success'
                            ? translation(context).success
                            : translation(context).existsData,
                        textAlign: TextAlign.center),
                  ],
                )));
          }
        }, builder: (context, state) {
          String timeCreate = (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString();
          print("State screen: ${state.status}");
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
              body: LoadingShimmer.loadingShimmer(type: TypeLoading.chatdetail),
            );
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
              // floatingActionButton: ,
              appBar: buildAppBar(context, state),
              body: NotificationListener<UserScrollNotification>(
                  onNotification: (notification) {
                    if (notification.direction == ScrollDirection.forward ||
                        notification.direction == ScrollDirection.idle) {
                      final indices = itemPositionsListener.itemPositions.value
                          .map((position) => position.index)
                          .toList();
                      if (indices.contains(0)) {
                        if (state.chatMessage.first.reply == 0) {
                          _cubit.resetSentWidget(0, null);
                        } else {
                          _cubit.resetSentWidget(1, null);
                        }

                        print('Đã cuộn đến đầu danh sách');
                      }
                    } else if (notification.direction == ScrollDirection.reverse) {
                      print("REVERSE");
                      setState(() => onScrollController = true);
                      _cubit.resetSentWidget(0, false);
                    }
                    return true;
                  },
                  child: Stack(children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(
                          child: Stack(
                        children: [
                          Container(
                            color: kThemeApp.withOpacity(0.15),
                            child: Column(
                              children: [
                                if (widget.chats.tags.isNotEmpty)
                                  Row(children: [
                                    //build tag chat
                                    Expanded(
                                        child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                            color: chatBackup.tags.isNotEmpty ? Colors.white : null,
                                            margin: const EdgeInsets.only(bottom: 0),
                                            height: 36.0,
                                            width: SizeExtension.maxWidth * 0.9,
                                            child: SingleChildScrollView(
                                                scrollDirection: Axis.horizontal,
                                                padding: EdgeInsets.zero,
                                                child: Row(
                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                    // direction: Axis.horizontal,
                                                    children: chatBackup.tags.map((e) {
                                                      return Container(
                                                          margin:
                                                              const EdgeInsets.only(right: 10.0),
                                                          decoration: BoxDecoration(
                                                              borderRadius:
                                                                  BorderRadius.circular(8),
                                                              color: e.color.HexToColor()),
                                                          padding:
                                                              const EdgeInsets.only(right: 0.0),
                                                          height: 16.0,
                                                          child: Row(children: [
                                                            GestureDetector(
                                                                child: Padding(
                                                                  padding:
                                                                      const EdgeInsets.fromLTRB(
                                                                          10.0, 0, 5.0, 2.0),
                                                                  child: Text(e.name,
                                                                      style: const TextStyle(
                                                                          fontSize: 10.0,
                                                                          color: Colors.white)),
                                                                ),
                                                                onTap: () {
                                                                  showDialog(
                                                                      context: context,
                                                                      builder: (context) {
                                                                        return BlocProvider.value(
                                                                            value: _cubit,
                                                                            child:
                                                                                buildDialogTag());
                                                                      });
                                                                }),
                                                            InkResponse(
                                                                onTap: () {
                                                                  for (var item in state.tags) {
                                                                    if (item.name
                                                                        .contains(e.name)) {
                                                                      var data =
                                                                          chatBackup.tags.toList();
                                                                      data.remove(e);
                                                                      setState(() {
                                                                        chatBackup.tags = data;
                                                                      });
                                                                    }
                                                                  }
                                                                  _cubit.addRemoveTagToChat(
                                                                      idTag: e.idTag,
                                                                      idChat: widget.idChat,
                                                                      remove: true);
                                                                },
                                                                radius: 20,
                                                                child: const Icon(
                                                                    Icons.highlight_remove_sharp,
                                                                    size: 16.0,
                                                                    color: Colors.white))
                                                          ]));
                                                    }).toList()))))
                                  ]),
                                Expanded(
                                  child: ScrollablePositionedList.builder(
                                    itemScrollController: itemScrollController,
                                    scrollOffsetController: scrollOffsetController,
                                    itemPositionsListener: itemPositionsListener,
                                    scrollOffsetListener: scrollOffsetListener,
                                    itemBuilder: (context, item) {
                                      if (item == state.chatMessage.length) {
                                        return (state.canLoadmore == true)
                                            ? itemLoading()
                                            : (widget.typeChat == 'comment' &&
                                                    state.postFb.photo != '')
                                                ? handleImageFB(state, context)
                                                : Container(
                                                    alignment: Alignment.center,
                                                    margin:
                                                        const EdgeInsets.symmetric(vertical: 8.0),
                                                    child: Text(translation(context).noChatToLoad,
                                                        style: const TextStyle(
                                                            fontStyle: FontStyle.italic,
                                                            fontSize: 14.0,
                                                            color: Colors.black54)));
                                      } else {
                                        BaseMessenger element = state.chatMessage[item];
                                        return BlocProvider.value(
                                          value: _cubit,
                                          child: MessageView(
                                              onTap: () {
                                                _cubit
                                                    .updateMessPins(index: item, data: element)
                                                    .whenComplete(() {
                                                  if (state.pinedList.isEmpty) {
                                                    _cubit.getChatsPined(widget.idKey);
                                                  }
                                                });
                                              },
                                              onDelete: () {
                                                _cubit.handleRemoveElementChat(item, element);
                                              },
                                              index: item,
                                              chat: element,
                                              datetime: "${element.datecreate}",
                                              idKey: widget.idKey,
                                              id: state.idContact,
                                              onLike: (p0) {
                                                var data = p0 ? 0 : 1;
                                                return _cubit.handleLikeComment(
                                                    element.idKey, data);
                                              }),
                                        );
                                      }
                                    },
                                    itemCount: state.chatMessage.length + 1,
                                    reverse: true,
                                    padding: const EdgeInsets.only(bottom: 10.0), //20.0),
                                    physics: const BouncingScrollPhysics(),
                                  ),
                                ),
                                if (state.isSended!) sendingWidget(state, timeCreate, context),
                                // //button alert newmess
                                // if (state.newMess == true)
                                //   Align(
                                //       alignment: Alignment.bottomCenter,
                                //       child: Container(
                                //           margin: const EdgeInsets.only(bottom: 6.0),
                                //           decoration: const BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.all(Radius.circular(20))),
                                //           child: const Padding(
                                //               padding: EdgeInsets.symmetric(vertical: 2.0, horizontal: 6.0),
                                //               child: Text('New message',
                                //                   style: TextStyle(fontSize: 15.0, color: Colors.white, fontStyle: FontStyle.italic),
                                //                   maxLines: 1,
                                //                   overflow: TextOverflow.ellipsis)))),
                              ],
                            ),
                          ),
                          // if (widget.typeChat != 'comment')
                          // if (widget.typeChat != 'comment' && state.sendByMe == 1 && !state.isSended!)
                          //   Positioned(
                          //       bottom: 0,
                          //       right: 10,
                          //       child: Padding(
                          //           padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 4.0),
                          //           child: Row(mainAxisSize: MainAxisSize.min, children: [
                          //             Text(translation(context).sent, style: const TextStyle(fontSize: 9.0)),
                          //             const SizedBox(width: 2.0),
                          //             Icon(Icons.check_circle, color: kThemeApp.withOpacity(0.8), size: 10.0)
                          //           ]))),
                          Container(
                              alignment: Alignment.bottomCenter,
                              padding: const EdgeInsets.only(
                                left: 10.0,
                              ),
                              child: !state.typing
                                  ? null
                                  : Stack(children: [
                                      const TypingIndicator(showIndicator: true),
                                      Positioned(
                                          top: 12,
                                          left: 15.0,
                                          child: Text('${state.fullname} is typing...',
                                              style: const TextStyle(
                                                  fontSize: 9.0,
                                                  color: Colors.green,
                                                  fontStyle: FontStyle.normal),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis)),
                                    ])),
                          if (onScrollController)
                            Positioned(
                              bottom: 40,
                              right: 20.0,
                              child: Padding(
                                  padding:
                                      // Platform.isAndroid
                                      //     ? EdgeInsets.only(bottom: state.countNewMess != 0 ? 20.0 : 120.0)
                                      //     :
                                      const EdgeInsets.only(bottom: 20.0),
                                  child: SizedBox(
                                      height: 40.0,
                                      width: 40.0,
                                      child: Tooltip(
                                        message: "Jump to bottom",
                                        child: FloatingActionButton(
                                                backgroundColor: Colors.grey,
                                                onPressed: () {
                                                  _onScrollHiden(state);
                                                },
                                                child: const Icon(Icons.keyboard_double_arrow_down,
                                                    size: 16))
                                            .animate(effects: [FadeEffect(duration: 1.0.seconds)]),
                                      ))),
                            ),
                          Positioned(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (state.countNewMess != 0)
                                      Padding(
                                        padding:
                                            // Platform.isAndroid
                                            //     ? const EdgeInsets.only(bottom: 20.0)
                                            //     :
                                            const EdgeInsets.only(bottom: 0.0),
                                        child: Stack(
                                            alignment: AlignmentDirectional.topEnd,
                                            children: [
                                              GestureDetector(
                                                onTap: () async {
                                                  _cubit.addNewChat(widget.idKey);
                                                  await IsarService()
                                                      .changeSeenChatMessage(widget.idKey);

                                                  itemScrollController.scrollTo(
                                                      index: 0,
                                                      duration: const Duration(milliseconds: 500),
                                                      curve: Curves.easeInOut);
                                                },
                                                child: Container(
                                                    padding: const EdgeInsets.all(3.0),
                                                    decoration: BoxDecoration(
                                                        color: Colors.blueAccent,
                                                        borderRadius: BorderRadius.circular(12.0)),
                                                    margin: const EdgeInsets.only(bottom: 10.0),
                                                    child: Row(
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        Padding(
                                                            padding:
                                                                const EdgeInsets.only(bottom: 2.0),
                                                            child: Lottie.asset(
                                                                'assets/lottie/dropdown-arrows.json',
                                                                animate: true,
                                                                height: 22.0,
                                                                width: 22.0)),
                                                        Text(translation(context).addNewChat,
                                                            style: const TextStyle(
                                                                fontSize: 12.0,
                                                                color: kWhiteColor)),
                                                        const SizedBox(width: 4.0)
                                                      ],
                                                    )),
                                              ),
                                              // child: const Icon(Icons.maps_ugc_outlined))),
                                              Positioned(
                                                  top: 0.0,
                                                  child: Container(
                                                      decoration: const BoxDecoration(
                                                          borderRadius: BorderRadius.all(
                                                              Radius.circular(10.0)),
                                                          color: Colors.red),
                                                      height: 8.0,
                                                      width: 8.0))
                                            ]),
                                      )
                                  ]),
                            ),
                          ),
                        ],
                      )),
                      if (state.loadChatCheckTime)
                        ColoredBox(
                            color: kThemeApp.withOpacity(0.15),
                            child:
                                Column(mainAxisSize: MainAxisSize.min, children: [itemLoading()])),
                      if (state.isBlockSendMessFB)
                        Container(
                          color: kThemeApp.withOpacity(0.2),
                          child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              color: '#FFEEC7'.HexToColor(),
                              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                const Padding(
                                  padding: EdgeInsets.only(right: 4.0),
                                  child:
                                      Icon(Icons.info_outline, color: Colors.redAccent, size: 18),
                                ),
                                Expanded(
                                    child: Text(translation(context).alertBlockSendFB,
                                        style: TextStyle(fontSize: 12.0)))
                              ])),
                        ),
                      BlocProvider.value(
                          value: _cubit,
                          child: Container(
                              color: Colors.white,
                              padding: const EdgeInsets.only(bottom: 30),
                              child: ChatTextInput(
                                  isBlockSendFB: state.isBlockSendMessFB,
                                  typeChat: '${widget.typeChat}',
                                  idChat: widget.idChat,
                                  onChatSubmitted: (value) {
                                    if (widget.typeChat == "comment") {
                                      _cubit.handleReplyComment(content: value);
                                    } else {
                                      print('submit on chat page $value');
                                      // if (value  && value.isNotEmpty) {
                                      itemScrollController.scrollTo(
                                          index: 0,
                                          duration: const Duration(milliseconds: 1),
                                          curve: Curves.easeInOut);
                                      _cubit.sendMessage(
                                          widget.chats, value, widget.typeChat ?? "");

                                      // }
                                    }
                                  },
                                  chats: widget.chats)))
                    ]),
                    // Row(children: [
                    //   //build tag chat
                    //   Expanded(
                    //       child: Container(
                    //           padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    //           color: chatBackup.tags.isNotEmpty ? Colors.white : null,
                    //           margin: const EdgeInsets.only(bottom: 10),
                    //           height: 36.0,
                    //           width: SizeExtension.maxWidth * 0.9,
                    //           child: SingleChildScrollView(
                    //               scrollDirection: Axis.horizontal,
                    //               padding: EdgeInsets.zero,
                    //               child: Row(
                    //                   mainAxisAlignment: MainAxisAlignment.start,
                    //                   // direction: Axis.horizontal,
                    //                   children: chatBackup.tags.map((e) {
                    //                     return Container(
                    //                         margin: const EdgeInsets.only(right: 10.0),
                    //                         decoration: BoxDecoration(
                    //                             borderRadius: BorderRadius.circular(8), color: e.color.HexToColor()),
                    //                         padding: const EdgeInsets.only(right: 8.0),
                    //                         height: 16.0,
                    //                         child: Row(children: [
                    //                           GestureDetector(
                    //                             child: Padding(
                    //                               padding: const EdgeInsets.fromLTRB(10.0, 0, 5.0, 2.0),
                    //                               child:
                    //                                   Text(e.name, style: const TextStyle(fontSize: 10.0, color: Colors.white)),
                    //                             ),
                    //                             onTap: () {
                    //                               showDialog(
                    //                                   context: context,
                    //                                   builder: (context) {
                    //                                     return buildDialogTag(context, state);
                    //                                   });
                    //                             },
                    //                           ),
                    //                           InkResponse(
                    //                               onTap: () {
                    //                                 for (var item in state.tags) {
                    //                                   if (item.name.contains(e.name)) {
                    //                                     var data = chatBackup.tags.toList();
                    //                                     data.remove(e);
                    //                                     setState(() {
                    //                                       chatBackup.tags = data;
                    //                                     });
                    //                                   }
                    //                                 }
                    //                                 _cubit.addRemoveTagToChat(
                    //                                     idTag: e.idTag, idChat: widget.idChat, remove: true);
                    //                               },
                    //                               radius: 15,
                    //                               child: const Icon(Icons.highlight_remove_sharp, size: 16, color: Colors.white))
                    //                         ]));
                    //                   }).toList()))))
                    // ]),
                    if (state.status == Status.loadingBlur)
                      LoadingWidget(title: translation(context).loading)
                    // return Scaffold(
                    //   appBar: buildAppBar(context, state),
                    //   body: loadingInprocess(),
                    // );
                  ])));
        }));
  }

  Column handleImageFB(ChatsPageState state, BuildContext context) {
    return Column(children: [
      if ("${state.postFb.message}" != '')
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text("${state.postFb.message}", style: TextStyle(fontWeight: FontWeight.w600)),
        ),
      Hero(
        tag: "${state.postFb.photo}",
        child: GestureDetector(
          onTap: () {
            Navigator.push(context,
                CupertinoPageRoute(builder: (context) => ImageMore(src: '${state.postFb.photo}')));
          },
          child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              child: state.postFb.photo == ''
                  ? const SizedBox()
                  : SizedBox(
                      width: 150,
                      height: 200,
                      child: Image.network('${state.postFb.photo}', fit: BoxFit.cover))),
        ),
      ),
      const SizedBox(height: 8),
      const Divider(thickness: 0.5)
    ]);
  }

  buildDialogTag() {
    return Center(
      child: BlocBuilder<ChatPageCubit, ChatsPageState>(
        builder: (context, state) {
          return SizedBox(
              height: 350,
              width: SizeExtension.maxWidth * 0.9,
              child: Material(
                  color: kF4F4F4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Padding(
                        padding: const EdgeInsets.only(top: 20.0, bottom: 15.0),
                        child: Text('${translation(context).add}\tTag',
                            style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold))),
                    Expanded(
                        child: state.tags.isNotEmpty
                            ? ListView(
                                children: state.tags
                                    .map((item) => InkWell(
                                        onTap: () {
                                          //add tag
                                          print(item.name);
                                          var data = chatBackup.tags.toList();
                                          if (!data.any((element) => element.name == item.name)) {
                                            data.insert(0, Tags().convertTagsChatToTag(item));
                                            setState(() {
                                              chatBackup.tags = data;
                                            });
                                            _cubit.addRemoveTagToChat(
                                                idTag: item.idTag, idChat: widget.idChat);
                                            Navigator.of(context).pop();
                                          } else {
                                            Navigator.of(context).pop();
                                            //   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                                            //       content: Text('Cant load file ,because file more than 1MB')));
                                            _cubit.eventAddTagFail();
                                          }
                                        },
                                        child: Container(
                                            color: Colors.white,
                                            margin: const EdgeInsets.symmetric(
                                                horizontal: 20.0, vertical: 5.0),
                                            padding: const EdgeInsets.all(10.0),
                                            child: Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text(item.name.toString()),
                                                  Container(
                                                      color: item.color.HexToColor(),
                                                      height: 20.0,
                                                      width: 20.0)
                                                ]))))
                                    .toList())
                            : ItemLoading(title: "${translation(context).loading}...")),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 12.0),
                        child: TextButton(
                          child: Text(translation(context).cancel),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                        ),
                      ),
                    )
                  ])));
        },
      ),
    );
  }

//show hide jumtoBottom
  void _onScrollHiden(ChatsPageState state) {
    setState(() {
      onScrollController = false;
    });
    itemScrollController.scrollTo(
        index: 0, duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
  }

  itemLoading() {
    return Center(
        child: Container(
            margin: const EdgeInsets.symmetric(vertical: 5.0),
            width: 20.0,
            height: 20.0,
            child: const CircularProgressIndicator(color: kThemeApp)));
  }

  bool _isImage(String path) {
    final mimeType = lookupMimeType(path);

    return mimeType!.startsWith('image/');
  }

  sendingWidget(ChatsPageState state, String timeCreate, BuildContext context) {
    print('SENDING WIDGET CALLED');
    bool isImg = false;
    if (ChatPageCubit.imagesSending.isNotEmpty && state.isSended!) {
      isImg = _isImage(ChatPageCubit.imagesSending[0].path);
    }
    return Padding(
      padding: const EdgeInsets.only(right: 10.0),
      child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            MessageView(
                index: 0,
                chat: BaseMessenger().copyWith(
                    message: state.content,
                    reply: 1,
                    name: locator.get<UserLocator>().getUser().data_user.fullname),
                datetime: timeCreate,
                idKey: widget.idKey,
                id: state.idContact),
            if (ChatPageCubit.imagesSending.isNotEmpty && state.isSended!)
              Container(
                width: (isImg) ? 100 : 350,
                height: isImg ? 100 : null,
                alignment: Alignment.bottomRight,

                ///data/user/0/mitek.midesk.omi.build/cache/scaled_1000006511.jpg
                decoration: BoxDecoration(
                    borderRadius: const BorderRadius.all(Radius.circular(15.0)),
                    image: DecorationImage(
                        fit: BoxFit.cover,
                        image: FileImage(
                          File(ChatPageCubit.imagesSending[0].path),
                        ))),
                child: isImg
                    ? null
                    : DocsMessage(
                        message: BaseMessenger().copyWith(
                          message: state.content,
                          reply: 1,
                          datecreate: int.parse(timeCreate),
                          name: locator.get<UserLocator>().getUser().data_user.fullname,
                        ),
                        isSender: true,
                        fileName: ChatPageCubit.imagesSending[0].path.split('/').last,
                      ),
              ),
            // const SizedBox(height: 8),
            Container(
                alignment: Alignment.centerRight,
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const SizedBox(),
                  Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 4.0),
                      // child: Text('Sending', style: const TextStyle(fontSize: 9.0)),
                      child: Row(
                        children: [
                          Text(
                            translation(context).sending,
                            style: const TextStyle(fontSize: 9.0),
                          ),
                          const SizedBox(width: 2.0),
                          Icon(Icons.check_circle_outline,
                              color: kThemeApp.withOpacity(0.8), size: 10.0)
                        ],
                      )
                      // AnimatedTextKit(animatedTexts: [
                      //   TyperAnimatedText(
                      //     translation(context).sending,
                      //     textStyle: const TextStyle(fontSize: 9.0),
                      //   )
                      // ])
                      )
                ]))
          ]),
    );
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
        title: BlocBuilder<ChatPageCubit, ChatsPageState>(builder: (context, state) {
          return GestureDetector(
              onTap: () {
                // ArgInforContact data =
                //     ArgInforContact(id: state.chatContact.id, tContact: TypeContact.fromChat, idKey: widget.idKey);
                // Navigator.pushNamed(context, RoutePaths.screen_inforContact, arguments: data).whenComplete(() {
                // _cubit.initData(widget.chats.id_key, true);
                // });
              },
              child: Row(children: [
                Flexible(
                    child: (widget.avatar.contains('https'))
                        ? CircleAvatar(backgroundImage: CachedNetworkImageProvider(widget.avatar))
                        : const CircleAvatar(
                            backgroundImage: AssetImage('assets/images/userunknow.png'))),
                const SizedBox(width: kDefaultPadding * 0.7),
                Expanded(
                    flex: 3,
                    child: Text(widget.chats.name,
                        overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14.0))),
                if (state.pinedList.isNotEmpty)
                  RotationTransition(
                    turns: const AlwaysStoppedAnimation(45 / 360),
                    child: IconButton(
                        onPressed: () {
                          _cubit.getChatsPined(widget.idKey);
                          // _cubit.updateMessPins(index: 30, data: BaseMessenger());
                          if (mounted) {
                            showDialog(
                                context: context,
                                builder: (context) => BlocProvider.value(
                                      value: _cubit,
                                      child: Dialog(
                                          shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12)),
                                          child: BlocBuilder<ChatPageCubit, ChatsPageState>(
                                              builder: (context, state) => SizedBox(
                                                      // height: 450.0,
                                                      // width: SizeExtension.maxWidth * 0.9,
                                                      child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment.end,
                                                          mainAxisSize: MainAxisSize.min,
                                                          children: [
                                                        Container(
                                                            padding: const EdgeInsets.symmetric(
                                                                vertical: 20),
                                                            alignment: Alignment.center,
                                                            child: Text(
                                                                translation(context).listChatPined,
                                                                style: TextStyleCustom
                                                                    .dynamicBoldTextStyle(
                                                                        fontSize: 18))),
                                                        !state.loadedPin //false
                                                            ? const SizedBox(
                                                                height: 300,
                                                                child: Center(
                                                                    child:
                                                                        CircularProgressIndicator(
                                                                            color: kThemeApp)))
                                                            : Flexible(
                                                                child: ListView(
                                                                    shrinkWrap: true,
                                                                    children: [
                                                                    for (int i = 0;
                                                                        i < state.pinedList.length;
                                                                        i++)
                                                                      GestureDetector(
                                                                          child: ItemPinMessage(
                                                                            onTap: () => _cubit
                                                                                .removeMessPined(
                                                                                    '${state.pinedList[i].messenger.userId}'),
                                                                            idMess:
                                                                                '${state.pinedList[i].messenger.userId}',
                                                                            data: state.pinedList[i]
                                                                                .messenger,
                                                                            // datetime: '1716532639',
                                                                            // name: state.pinedList[i].messenger.name,
                                                                          ),
                                                                          onTap: () {
                                                                            _cubit.updateMessPins(
                                                                                selectPin: state
                                                                                    .pinedList[i]
                                                                                    .index,
                                                                                data:
                                                                                    BaseMessenger());
                                                                            if (state.pinedList[i]
                                                                                    .index <=
                                                                                state.chatMessage
                                                                                    .length) {
                                                                              itemScrollController.scrollTo(
                                                                                  index: state
                                                                                      .pinedList[i]
                                                                                      .index,
                                                                                  duration:
                                                                                      const Duration(
                                                                                          seconds:
                                                                                              1),
                                                                                  curve: Curves
                                                                                      .easeOut);
                                                                              _cubit.updateMessPins(
                                                                                  selectPin: 0,
                                                                                  data:
                                                                                      BaseMessenger());
                                                                              Navigator.pop(
                                                                                  context);
                                                                            } else {
                                                                              itemScrollController.scrollTo(
                                                                                  index: state
                                                                                      .chatMessage
                                                                                      .length,
                                                                                  duration:
                                                                                      const Duration(
                                                                                          seconds:
                                                                                              1),
                                                                                  curve: Curves
                                                                                      .easeOut);
                                                                              Navigator.pop(
                                                                                  context);
                                                                            }
                                                                            _cubit.resetSentWidget(
                                                                                0, false);
                                                                          })
                                                                  ])),
                                                        Container(height: 20)
                                                      ])))),
                                    )).whenComplete(() {
                              if (state.pinedList.length == 1) {
                                _cubit.getChatsPined(widget.idKey);
                              }
                            });
                          }
                        },
                        icon: const Icon(FontAwesomeIcons.thumbtack, color: Colors.redAccent),
                        iconSize: 18.0),
                  ).animate(effects: [FadeEffect(duration: 350.ms)]),
              ]));
        }),
        actions: [
          if (!state.isHideMoreAction)
            SizedBox(
                child:
                    // state.idTicket
                    //     ?
                    BlocProvider.value(
                        value: _cubit,
                        child: PopupMenuButton<int>(
                            shape:
                                RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
                            // padding: EdgeInsets.zero,
                            itemBuilder: (context) {
                              state.chatMessage.first;
                              return [
                                PopupMenuItem(
                                    value: 1,
                                    child: Text(translation(context).contactProfile,
                                        style:
                                            TextStyle(fontWeight: FontWeight.w500, fontSize: 14))),
                                if (!state.chatSolved)
                                  PopupMenuItem(
                                      value: 2,
                                      child: Text(translation(context).closeChat,
                                          style: TextStyle(
                                              fontWeight: FontWeight.w500, fontSize: 14))),
                                PopupMenuItem(
                                    value: 3,
                                    child: Text(translation(context).ticketHistory,
                                        style:
                                            TextStyle(fontWeight: FontWeight.w500, fontSize: 14))),
                                // state.idTicket == true
                                //     ?
                                PopupMenuItem(
                                    value: 4,
                                    child: Text(translation(context).ticket,
                                        style:
                                            TextStyle(fontWeight: FontWeight.w500, fontSize: 14)))
                                // : const PopupMenuItem(child: CircularProgressIndicator()
                                // )
                                ,
                                if (chatSolved!)
                                  PopupMenuItem(
                                      padding: EdgeInsets.only(left: 14),
                                      value: 5,
                                      child: Text(translation(context).transferChat,
                                          style: TextStyle(
                                              fontWeight: FontWeight.w500, fontSize: 14))),
                              ];
                            },
                            onSelected: (int menu) {
                              if (menu == 1) {
                                ArgInforContact data = ArgInforContact(
                                    id: state.idContact,
                                    idKey: widget.idKey,
                                    tContact: TypeContact.fromChat);
                                Navigator.pushNamed(context, RoutePaths.screen_inforContact,
                                        arguments: data)
                                    .whenComplete(() {
                                  _cubit.initData(widget.chats, typeChat: widget.typeChat);
                                });
                              } else if (menu == 2) {
                                Navigator.of(context).push(CupertinoPageRoute(builder: (context) {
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
                              } else if (menu == 3) {
                                ArgInforContact data = ArgInforContact(
                                    tContact: TypeContact.fromChat,
                                    id: state.idContact,
                                    type: TypeScreen.fromChat,
                                    idKey: widget.idKey);
                                Navigator.pushNamed(context, RoutePaths.screen_inforContact,
                                    arguments: data);
                              } else if (menu == 4) {
                                Navigator.pushNamed(context, RoutePaths.screen_ticketDetail,
                                    arguments: ArgDetailTicket(id: state.ticket.id));
                              } else if (menu == 5) {
                                _cubit.getUsersOnline();
                                showDialog(
                                    context: context,
                                    builder: (context) {
                                      String title = '';
                                      getLocale().then((value) {
                                        if (value.languageCode == 'vi') {
                                          title = 'Chuyển chat';
                                        } else {
                                          title = 'Transfer chat';
                                        }
                                      });
                                      return BlocProvider.value(
                                          value: _cubit,
                                          child: AlertDialog(
                                              shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(15)),
                                              title: Text(
                                                translation(context).listAgents,
                                                style: TextStyle(fontWeight: FontWeight.w500),
                                              ),
                                              content: SizedBox(
                                                  height: 300,
                                                  width: 350,
                                                  child: BlocBuilder<ChatPageCubit, ChatsPageState>(
                                                      builder: (context, state) {
                                                    return Scrollbar(
                                                        child: ListView(
                                                            // crossAxisAlignment: CrossAxisAlignment.start,
                                                            // mainAxisSize: MainAxisSize.min,
                                                            children: [
                                                          if (state.agentsOnline.isEmpty)
                                                            Center(child: EmptyData()),
                                                          if (state.agentsOnline.isNotEmpty)
                                                            for (var item in state.agentsOnline)
                                                              InkWell(
                                                                  onTap: () {
                                                                    Navigator.pop(context);
                                                                    showDialog(
                                                                        context: context,
                                                                        builder: (context) =>
                                                                            AlertDialog(
                                                                              shape: RoundedRectangleBorder(
                                                                                  borderRadius:
                                                                                      BorderRadius
                                                                                          .circular(
                                                                                              12)),
                                                                              title: Text(title),
                                                                              content: Column(
                                                                                  mainAxisSize:
                                                                                      MainAxisSize
                                                                                          .min,
                                                                                  children: [
                                                                                    Text(translation(
                                                                                            context)
                                                                                        .alertTransferChat),
                                                                                    Text(
                                                                                        item.fullname ??
                                                                                            "Unknown",
                                                                                        style: const TextStyle(
                                                                                            fontWeight:
                                                                                                FontWeight.w600))
                                                                                  ]),
                                                                              actions: [
                                                                                TextButton(
                                                                                    onPressed:
                                                                                        () async {
                                                                                      await _cubit.onForWardChat(
                                                                                          channel: widget
                                                                                              .chats
                                                                                              .channel,
                                                                                          idChat: widget
                                                                                              .idKey,
                                                                                          idUser:
                                                                                              "${item.id}");
                                                                                      await _cubit.onForWardLayout(
                                                                                          name: item
                                                                                              .fullname);
                                                                                      if (mounted) {
                                                                                        handleAcceptTransferChat(
                                                                                            context,
                                                                                            item);
                                                                                        Navigator.pop(
                                                                                            context);
                                                                                      }
                                                                                    },
                                                                                    child:
                                                                                        const Text(
                                                                                            "OK")),
                                                                                TextButton(
                                                                                    onPressed: () {
                                                                                      Navigator.pop(
                                                                                          context);
                                                                                    },
                                                                                    child: const Text(
                                                                                        "Cancel")),
                                                                              ],
                                                                            ));
                                                                  },
                                                                  child: Container(
                                                                      decoration: BoxDecoration(
                                                                        borderRadius:
                                                                            BorderRadius.circular(
                                                                                6),
                                                                        color: Colors.grey.shade200,
                                                                      ),
                                                                      padding:
                                                                          const EdgeInsets.all(8),
                                                                      margin:
                                                                          const EdgeInsets.all(6),
                                                                      child: Row(children: [
                                                                        CircleAvatar(
                                                                            radius: 14,
                                                                            backgroundColor: ItemTicket
                                                                                .renderColorAvatar(
                                                                                    item.fullname
                                                                                        .toString()
                                                                                        .length),
                                                                            child: Text(
                                                                                item.fullname![0])),
                                                                        const SizedBox(width: 6.0),
                                                                        Text(item.fullname ?? "",
                                                                            style: const TextStyle(
                                                                                fontSize: 15))
                                                                      ])))
                                                        ]));
                                                  })),
                                              actions: [
                                                TextButton(
                                                    onPressed: () => Navigator.pop(context),
                                                    child: const Text("Cancel"))
                                              ]));
                                    });
                              }
                            },
                            icon: const Icon(Icons.more_vert_rounded, color: kWhiteColor),
                            offset: const Offset(0, 55.0)))
                // : const CircularProgressIndicator()
                )
        ]);
  }

  void handleAcceptTransferChat(BuildContext context, AgentOnline item) {
    String fullName = locator.get<UserLocator>().getUser().data_user.fullname;
    final forward = BaseMessenger(
        reply: 2,
        message:
            "<b>$fullName </b> ${translation(context).transferredChat} <b>${item.fullname}</b>");
    _cubit.onForWardLayout(name: item.fullname, forward: forward);
  }

  Contact convertModel(ChatContact chat) {
    List<String> listAddress = [];
    List<String> listRelationTitle = [];
    List<String> listRelationColor = [];

    for (int i = 0; i < chat.address.length; i++) {
      listAddress.add(chat.address[i]);
    } //same   reduce
    String? resultAddress;
    resultAddress =
        listAddress.fold<String>('', (previousValue, element) => previousValue + element);

    for (int i = 0; i < chat.relationTitle.length; i++) {
      listRelationTitle.add(chat.relationTitle[i]);
    }
    String resultRelationTitle = '';
    resultRelationTitle =
        listRelationTitle.fold<String>('', (previousValue, element) => previousValue + element);

    for (int i = 0; i < chat.relationColor.length; i++) {
      listRelationColor.add(chat.relationColor[i]);
    }
    String resultRelationColor = '';
    resultRelationColor =
        listRelationColor.fold<String>('', (previousValue, element) => previousValue + element);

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
}

final ButtonStyle raisedButtonStyle = ElevatedButton.styleFrom(
    foregroundColor: Colors.black87,
    primary: const Color.fromARGB(255, 11, 147, 115),
    minimumSize: const Size(88, 36),
    padding: const EdgeInsets.symmetric(horizontal: 16),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(2))));
