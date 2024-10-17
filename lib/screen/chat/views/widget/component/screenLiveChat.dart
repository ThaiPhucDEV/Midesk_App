import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/utils/accessories/style/HexColor.dart';
import 'package:midesk/bloc/chat_bloc/chat_cubit.dart';
import 'package:midesk/bloc/chat_bloc/chat_state.dart';
import 'package:midesk/bloc/chat_bloc/page/chat_page_cubit.dart';
import 'package:flutter/cupertino.dart';
import 'package:midesk/repositories/chat_respository.dart';
import 'package:midesk/repositories/ticket_repository.dart';
import 'package:midesk/screen/chat/components/chat_card.dart';
import 'package:midesk/screen/chat/views/chat/chat_page.dart';
import '../../../../../service/socket/socket_service_chat.dart';

class ScreenLiveChat extends StatefulWidget {
  const ScreenLiveChat({super.key, required this.scrollController});
  final ScrollController scrollController;
  @override
  State<ScreenLiveChat> createState() => _ScreenLiveChatState();
}

class _ScreenLiveChatState extends State<ScreenLiveChat> {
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
    // _cubit.fetchChats(index: 2);
  }

  buildSuccess(ChatState state, {int? index = -1}) {
    return RefreshIndicator(
        onRefresh: () async {
          _cubit.fetchChats(index: 2, isBackChat: true, loadingShadow: true, pageChat: state.pageChat);
        },
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                physics: AlwaysScrollableScrollPhysics(),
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
                                    margin: const EdgeInsets.symmetric(vertical: 15.0),
                                    child: const CircularProgressIndicator(
                                      color: kThemeApp,
                                    ),
                                  )
                                : const Text('',
                                    // translation(context).noChatToLoad,
                                    style: TextStyle(fontSize: 14.0, color: Colors.black54))));
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 0.0),
                    child: ChatCard(
                        avatar: state.chats[index].avatar,
                        chats: state.chats[index],
                        press: () {
                          onTap(context, state, index);
                          // onTap(state.chats[index]);
                        }),
                  );
                },
                itemCount: state.chats.length + 1,
              ),
            ),
          ],
        ));
  }

  void onTap(BuildContext context, ChatState state, int index) {
    Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (context) => BlocProvider(
          create: (context) => ChatPageCubit(SocketChat(), ChatRepository(), TicketRepository()),
          child: ChatPage(
              flag: state.chats[index].flag,
              typeChat: state.chats[index].typeChat,
              idChat: state.chats[index].id,
              chats: state.chats[index],
              avatar: state.chats[index].avatarCard,
              idKey: state.chats[index].id_key.toString()),
        ),
      ),
    ).then((value) {
      // _cubit.fetchChats(index: 2, isBackChat: true);
      if (!ChatCubit.enableFilterChat) {
        _cubit.fetchChats(index: 2, pageChat: state.pageChat);
      }
      ChatCubit.isContextDetail = false;
    });
    print('idkey ${state.chats[index].id_key}');
  }
}
