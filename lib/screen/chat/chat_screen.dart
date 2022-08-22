import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:intl/intl.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:flutter/material.dart';
import 'package:midesk/bloc/chat_bloc/chat_cubit.dart';
import 'package:midesk/bloc/chat_bloc/chat_state.dart';
import 'package:midesk/libs/sip_ua.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/screen/chat/call/call_stable.dart';
import 'package:midesk/screen/chat/call/dialpad.dart';
import 'package:midesk/screen/chat/components/chat_card.dart';
import 'package:midesk/screen/chat/views/chat/chat_page.dart';
import 'package:midesk/screen/chat/views/widget/bottom_loader.dart';
import 'package:midesk/screen/chat/views/widget/chat_list_item.dart';
import 'package:midesk/service/socket/socket_service.dart';
import 'package:midesk/theme/avatar.dart';
import '../../model/chat/Chat.dart';

class ChatsScreen extends StatefulWidget {
  final SIPUAHelper? _helper;
  const ChatsScreen(this._helper, {Key? key}) : super(key: key);

  @override
  _ChatsScreenState createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> implements SipUaHelperListener{
  final int _selectedIndex = 1;
  bool extend = false;
  bool rmIcons = false;
  Color colors = const Color.fromARGB(255, 223, 221, 221);
  SIPUAHelper? get helper => widget._helper;
  late RegistrationState _registerState;

  final scrollController = ScrollController();

  void setupScrollController(context) {
    scrollController.addListener(() {
      if (scrollController.position.atEdge) {
        if (scrollController.position.pixels != 0) {
          BlocProvider.of<ChatCubit>(context).loadPosts();
        }
      }
    });
  }

  @override
  void initState() {
    super.initState();
    helper!.addSipUaHelperListener(this);
    register();
  }

  void register() {
    final Map<String, String> _wsExtraHeaders = {
    'Origin': ' https://sipproxy02-2020.mipbx.vn',
    'Host': 'sipproxy02-2020.mipbx.vn:4533'
  };
    UaSettings settings = UaSettings();

    settings.webSocketUrl = "wss://sipproxy03-2020.mipbx.vn:4533/ws";
    settings.webSocketSettings.extraHeaders = _wsExtraHeaders;
    settings.webSocketSettings.allowBadCertificate = true;

    settings.uri = "sip:1223@pbx57.mipbx.vn";
    settings.authorizationUser = "1223";
    settings.password = "5353bc6962959e2a10e449ca642a5ac";
    settings.displayName = "1223";
    settings.userAgent = 'Sip Client';
    settings.dtmfMode = DtmfMode.RFC2833;

    helper!.start(settings);
  }

  @override
  deactivate() {
    super.deactivate();
    helper!.removeSipUaHelperListener(this);
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  void registrationStateChanged(RegistrationState state) {
    setState(() {
      _registerState = state;
    });
  }

  @override
  Widget build(BuildContext context) {
    SizeExtension().init(context);
    setupScrollController(context);
    BlocProvider.of<ChatCubit>(context).loadPosts();
    return Scaffold(
      appBar: AppBar(
        title: const Text("Messenger"),
        leadingWidth: 54,
        leading: const Align(
            alignment: Alignment.centerRight, child: Icon(Icons.search)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 24.0),
            child: Hero(
              tag: 'hero-profile-picture',
              child: Avatar.small(
                url:
                    "https://vcdn-giaitri.vnecdn.net/2022/04/28/Avatar-2-James-Cameron-5081-1651112580.jpg",
                onTap: () {},
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
          child: Container(
        margin: const EdgeInsets.only(top: 8.0),
        child: Stack(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: SafeArea(child: _buildBody(context)),
            ),
          ]),
        ]),
      )),
      floatingActionButton: SpeedDial(
        icon: Icons.add,
        spacing: 3,
        overlayColor: Colors.white,
        backgroundColor: Colors.green,
        animatedIconTheme: const IconThemeData.fallback(),
        shape: const CircleBorder(),
        children: [
          SpeedDialChild(
            child: !rmIcons ? const Icon(Icons.call) : null,
            backgroundColor: const Color.fromARGB(255, 98, 59, 241),
            foregroundColor: Colors.white,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CallContent(helper),
              ),
            ),
            onLongPress: () => debugPrint('FIRST CHILD LONG PRESS'),
          ),
          SpeedDialChild(
            child: !rmIcons ? const Icon(Icons.account_circle) : null,
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            //label: 'First',
            onTap: () => setState(() => rmIcons = !rmIcons),
            onLongPress: () => debugPrint('FIRST CHILD LONG PRESS'),
          ),
          SpeedDialChild(
            child: !rmIcons ? const Icon(Icons.brush) : null,
            backgroundColor: Colors.deepOrange,
            foregroundColor: Colors.white,
            onTap: () => debugPrint('SECOND CHILD'),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext ctt) {
    proceed(ChatMessage chats) {
      //SocketService.connectAndListen();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ChatPage(chats: chats),
        ),
      );
    }

    return BlocBuilder<ChatCubit, ChatState>(builder: (context, state) {
      if (state is ChatLoading && state.isFirstFetch) {
        return _loadingIndicator();
      }

      List<ChatMessage> posts = [];
      bool isLoading = false;

      if (state is ChatLoading) {
        posts = state.oldChat;
        isLoading = true;
      } else if (state is ChatLoaded) {
        posts = state.chats;
      }

      return ListView.builder(
        controller: scrollController,
        itemBuilder: (context, index) {
          if (index < posts.length) {
            return index >= posts.length
                ? BottomLoader()
                : ChatCard(
                    chats: posts[index], press: () => {proceed(posts[index])});
          } else {
            Timer(const Duration(milliseconds: 30), () {
              scrollController
                  .jumpTo(scrollController.position.maxScrollExtent);
            });

            return _loadingIndicator();
          }
        },
        // separatorBuilder: (context, index) {
        //   return Divider(
        //     color: Colors.grey[400],
        //   );
        // },
        itemCount: posts.length + (isLoading ? 1 : 0),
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
  
  @override
  void callStateChanged(Call call, CallState state) {
    // TODO: implement callStateChanged
  }
  
  @override
  void onNewMessage(SIPMessageRequest msg) {
    // TODO: implement onNewMessage
  }
  
  @override
  void onNewNotify(Notify ntf) {
    // TODO: implement onNewNotify
  }
  
  @override
  void transportStateChanged(TransportState state) {
    // TODO: implement transportStateChanged
  }
}

Widget _post(ChatMessage chat, BuildContext context) {
  return Container(
    width: MediaQuery.of(context).size.width,
    margin: const EdgeInsets.all(10.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text(
          "a",
          style: TextStyle(
              fontSize: 18.0, color: Colors.black, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 10.0),
        Text("b")
      ],
    ),
  );
}
