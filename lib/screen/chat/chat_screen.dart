import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:intl/intl.dart';
import 'package:jwt_decode/jwt_decode.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:flutter/material.dart';
import 'package:midesk/bloc/auth_bloc/auth_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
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
import 'package:midesk/service/service_location.dart';
import 'package:midesk/service/socket/socket_service.dart';
import 'package:midesk/theme/avatar.dart';
import 'package:midesk/theme/image.dart';
import 'package:midesk/util/preference_utils.dart';
import '../../model/chat/Chat.dart';

class ChatsScreen extends StatefulWidget {
  final SIPUAHelper? _helper;
  const ChatsScreen(this._helper, {Key? key}) : super(key: key);

  @override
  _ChatsScreenState createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen>
    implements SipUaHelperListener {
  final int _selectedIndex = 1;
  bool extend = false;
  bool tokenExpired = false;
  bool rmIcons = false;
  Color colors = const Color.fromARGB(255, 223, 221, 221);
  SIPUAHelper? get helper => widget._helper;
  late RegistrationState _registerState;
  final _storage = const FlutterSecureStorage();
  final scrollController = ScrollController();
  final NavigationService navigationService = locator<NavigationService>();
  late Timer _timer;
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
    //checkTokenExpire();
  }

  // void checkTokenExpire() async {
  //   var token = await _storage.read(key: 'token');
  //   // tokenExpired = isTokenExpired(
  //   //     'eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpc3MiOiJodHRwOlwvXC9hcGktZGV2MjAyMS5taWRlc2sudm5cL2FwaVwvdjNcL2F1dGhcL2xvZ2luIiwiaWF0IjoxNjYxMTM1NDY0LCJleHAiOjE2NjExNTM0NjQsIm5iZiI6MTY2MTEzNTQ2NCwianRpIjoiR0pvcElqMlJWZE9CT0ZpWiIsInN1YiI6MTMsInBydiI6IjIzYmQ1Yzg5NDlmNjAwYWRiMzllNzAxYzQwMDg3MmRiN2E1OTc2ZjcifQ.TVTcowPk6CyCHIll1Ifcf5Svy2-VXFX5zvx5JC408tU');
  //   tokenExpired = isTokenExpired(token);
  //   if (!tokenExpired) {
  //     BlocProvider.of<ChatCubit>(context).loadPosts();
  //   } else {
  //     Future.delayed(Duration.zero, () {
  //       showMyDialog();
  //     });
  //   }
  // }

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
    BlocProvider.of<ChatCubit>(context).loadPosts();
    setupScrollController(context);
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

      if (posts.isEmpty) {
        return const Text("Nothing in data");
      } else {
        return ListView.builder(
          controller: scrollController,
          itemBuilder: (context, index) {
            if (index < posts.length) {
              return index >= posts.length
                  ? BottomLoader()
                  : ChatCard(
                      chats: posts[index],
                      press: () => {proceed(posts[index])});
            } else {
              Timer(const Duration(milliseconds: 30), () {
                scrollController
                    .jumpTo(scrollController.position.maxScrollExtent);
              });

              return _loadingIndicator();
            }
          },
          itemCount: posts.length + (isLoading ? 1 : 0),
        );
      }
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

  bool isTokenExpired(String? token) {
    DateTime? expiryDate = Jwt.getExpiryDate(token!);
    bool isExpired = expiryDate!.compareTo(DateTime.now()) < 0;
    return isExpired;
  }

  void showMyDialog() {
    showDialog(
        barrierDismissible: false,
        context: navigationService.navigatorKey.currentContext!,
        builder: (_) {
          _timer = Timer(const Duration(seconds: 5), () {
            BlocProvider.of<AuthenticationBloc>(context).add(LoggedOut());
            PreferenceUtils.remove("profile");
            Navigator.pop(navigationService.navigatorKey.currentContext!);
          });
          return Dialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 0,
            backgroundColor: Colors.transparent,
            child: _buildChild(navigationService.navigatorKey.currentContext!),
          );
        }).then((value) => {
          if (_timer.isActive) {_timer.cancel()}
        });
  }

  _buildChild(BuildContext context) {
    return Container(
      height: 150,
      decoration: const BoxDecoration(
          color: Colors.redAccent,
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.all(Radius.circular(12))),
      child: Column(
        children: <Widget>[
          Container(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Image.asset(
                dialogImage,
                height: 40,
                width: 40,
              ),
            ),
            width: double.infinity,
            decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.rectangle,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12))),
          ),
          const SizedBox(
            height: 20,
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 5.0),
            child: Text(
              'Login Expired',
              style: TextStyle(
                  fontSize: 20,
                  color: Colors.white,
                  fontWeight: FontWeight.bold),
            ),
          ),
          Container(
            alignment: Alignment.center,
            child: const Padding(
              padding: EdgeInsets.only(right: 16, left: 16),
              child: Text(
                'Log back into the app',
                style: TextStyle(color: Colors.white, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
