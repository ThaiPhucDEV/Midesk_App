import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/utils/accessories/style/HexColor.dart';
import 'package:midesk/bloc/chat_bloc/chat_cubit.dart';
import 'package:midesk/bloc/chat_bloc/chat_state.dart';
import 'package:flutter/cupertino.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/screen/chat/components/chat_card.dart';
import '../../../../../lang/l10n/language_constant.dart';
import '../../../../../main.dart';
import '../../../../../service/status_network/network_service.dart';
import '../../../../navigation/Argument/agrument.dart';
import '../../../../navigation/router.dart';

class ScreenInbox extends StatefulWidget {
  const ScreenInbox({super.key, required this.scrollController, required this.onRefresh, required this.newChats, this.countNewChat = -1});
  final ScrollController scrollController;
  final int countNewChat;
  final List<ChatMessage> newChats;
  final VoidCallback onRefresh;
  @override
  State<ScreenInbox> createState() => _ScreenInboxState();
}

class _ScreenInboxState extends State<ScreenInbox> with TickerProviderStateMixin {
  late ChatCubit _cubit;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        body: BlocBuilder<ChatCubit, ChatState>(builder: (context, state) {
          return Container(child: buildSuccess(state, index: 0));
        }));
  }

  @override
  void initState() {
    super.initState();
    _cubit = context.read<ChatCubit>();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // _cubit.fetchChats(index: 0, first: false);
  }

  final List<String> popupRoutes = <String>["My Home", "Favorite Room 1", "Favorite Room 2"];
  Widget buildSuccess(ChatState state, {int? index = -1}) {
    return RefreshIndicator(
        onRefresh: () async {
          widget.onRefresh();
          _cubit.fetchChats(index: state.indexFacebook, first: true, isBackChat: true, loadingShadow: true, pageChat: state.pageChat);
        },
        child: Column(children: [
          Expanded(
              child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(top: 14.0),
                  shrinkWrap: true,
                  controller: widget.scrollController,
                  itemBuilder: (context, index) {
                    if (index == state.chats.length) {
                      return Container(
                        color: Colors.white,
                        child: Align(
                            alignment: Alignment.center,
                            child: (state.canLoadmore == true)
                                ? Container(
                                    margin: const EdgeInsets.symmetric(vertical: 15.0), child: const CircularProgressIndicator(color: kThemeApp))
                                : const Text('',
                                    // translation(context).noChatToLoad,
                                    style: TextStyle(fontSize: 14.0, color: Colors.black54))),
                      );
                    }
                    return ChatCard(
                        avatar: state.chats[index].avatar,
                        chats: state.chats[index],
                        press: () {
                          onTap(context, state, index);
                          // onTap(state.chats[index]);
                        });
                  },
                  itemCount: state.chats.length + 1))
        ]));
  }

  void onTap(BuildContext context, ChatState state, int index) {
    // Navigator.push (
    //   context,
    //   CupertinoPageRoute(
    //     builder: (context) => BlocProvider(
    //       create: (context) => ChatPageCubit(SocketChat(), ChatRepository(), TicketRepository()),
    //       child: ChatPage(
    //           flag: state.chats[index].flag,
    //           newChats: widget.newChats,
    //           avatar: state.chats[index].avatar,
    //           countNewChat: widget.countNewChat,
    //           chats: state.chats[index],
    //           idKey: state.chats[index].id_key.toString()),
    //     ),
    //   ),
    // )
    Navigator.pushNamed(context, RoutePaths.screen_chatDetail,
            arguments: ArgChatDetail(
                flag: state.chats[index].flag,
                newChats: widget.newChats,
                avatar: state.chats[index].avatar,
                countNewChat: widget.countNewChat,
                idChat: state.chats[index].id,
                chats: state.chats[index],
                typeChat: state.chats[index].type,
                idKey: state.chats[index].id_key.toString()))
        .then((value) {
      ChatCubit.isContextDetail = false;
      print("current currentDetailChat ${ChatCubit.isContextDetail}");
      if (MyApp.network == NetworkStatus.connect) {
        // _cubit.fetchChats(index: 0, isBackChat: true, first: true);
        //Call local data to update when notified
        if (!ChatCubit.enableFilterChat) {
          _cubit.fetchChats(index: state.indexFacebook, pageChat: state.pageChat);
          print("back from screen::  ${state.pageChat} current index :${state.indexFacebook} ");
        }
      }
      // else {
      //   _cubit.fetchChats(index: 0, pageChat: state.pageChat);
      // }
    });
  }
}
