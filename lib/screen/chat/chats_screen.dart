import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:intl/intl.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:flutter/material.dart';
import 'package:midesk/bloc/chat_bloc/chat_bloc.dart';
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
  const ChatsScreen( this._helper,{Key? key}) : super(key: key);

  @override
  _ChatsScreenState createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen>
    implements SipUaHelperListener {
  final int _selectedIndex = 1;
  bool extend = false;
  bool rmIcons = false;
  Color colors = const Color.fromARGB(255, 223, 221, 221);
  final _scrollController = ScrollController();
  SIPUAHelper? get helper => widget._helper;
  late RegistrationState _registerState;
  @override
  void initState() {
    super.initState();
    BlocProvider.of<ChatBloc>(context).add(onLoadingChat());
    _scrollController.addListener(_onScroll);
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
    //_saveSettings();
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) context.read<ChatBloc>().add(onLoadingChat());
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
            backgroundColor: Color.fromARGB(255, 98, 59, 241),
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
      SocketService.connectAndListen();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ChatPage(chats: chats),
        ),
      );
    }

    return BlocBuilder<ChatBloc, ChatState>(
      builder: (context, state) {
        switch (state.status) {
          case ChatStatus.failure:
            return const Center(child: Text('failed to fetch posts'));
          case ChatStatus.success:
            if (state.chats.data.isEmpty) {
              return const Center(child: Text('no posts'));
            }
            return ListView.builder(
              itemBuilder: (BuildContext context, int index) {
                return index >= state.chats.data.length
                    ? BottomLoader()
                    : ChatCard(
                        chats: state.chats.data[index],
                        press: () => {proceed(state.chats.data[index])});
              },
              itemCount: state.hasReachedMax
                  ? state.chats.data.length
                  : state.chats.data.length + 1,
              controller: _scrollController,
            );
          default:
            return const Center(child: CircularProgressIndicator());
        }
      },
    );
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  void callStateChanged(Call call, CallState state) {}

  @override
  void transportStateChanged(TransportState state) {}

  @override
  void onNewMessage(SIPMessageRequest msg) {}

  @override
  void onNewNotify(Notify ntf) {}
}
