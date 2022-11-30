import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:jwt_decode/jwt_decode.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:flutter/material.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/auth_bloc/auth_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
import 'package:midesk/bloc/chat_bloc/chat_cubit.dart';
import 'package:midesk/bloc/chat_bloc/chat_state.dart';
import 'package:midesk/bloc/chat_bloc/page/chat_page_cubit.dart';
import 'package:midesk/libs/sip_ua.dart';
import 'package:midesk/libs/src/auths/authorize.dart';
import 'package:flutter/cupertino.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/respository/chat_respository.dart';
import 'package:midesk/screen/chat/call/call_stable.dart';
import 'package:midesk/screen/chat/components/chat_card.dart';
import 'package:midesk/screen/chat/views/chat/chat_page.dart';
import 'package:midesk/screen/chat/views/widget/bottom_loader.dart';
import 'package:midesk/service/service_location.dart';
import 'package:midesk/theme/avatar.dart';
import 'package:midesk/theme/image.dart';
import 'package:midesk/utils/magic_search.dart';
import 'package:midesk/utils/preference_utils.dart';

import '../../utils/app_string.dart';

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
  late ChatCubit _cubit;

  String? receivedState;

  Widget appBarTitle = const Text(
    AppString.textMessage,
    style: TextStyle(color: Colors.white),
  );
  Icon actionIcon = const Icon(Icons.search, color: Colors.white);

  void setupScrollController(context) {
    scrollController.addListener(() {
      if (scrollController.position.atEdge) {
        if (scrollController.position.pixels != 0) {
          _cubit.loadPosts();
        }
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _cubit = context.read<ChatCubit>();
    _cubit.loadPosts();

    setupScrollController(context);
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
    print(
        '-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*--*-*-*-*-*-*-*-*-*---*-*-*-*-*-**-*-*-*--*-*-*-*-*-*-*');
    print(state.state.runtimeType);
    if (state.state.toString().contains('RegistrationState.REGISTERED')) {
      // ignore: unnecessary_this
      setState(() {
        receivedState = 'Registered';
      });
    } else {
      setState(() {
        receivedState = state.state.toString();
      });
    }
    setState(() {
      _registerState = state;
    });
  }

  String? stated(String? states) {
    if (states == 'Registered') return 'Registered';
    return 'ABC';
  }

  @override
  Widget build(BuildContext context) {
    SizeExtension().init(context);

    //final authorize = Authorize();
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: kAppBar,
        title: appBarTitle,
        centerTitle: true,
        leadingWidth: 54,
        leading: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(left: 15.0),
            child: Hero(
              tag: 'hero-profile-picture',
              child: Avatar.small(
                url:
                    "https://cdn3.iconfinder.com/data/icons/vector-icons-6/96/256-512.png",
                state: stated(EnumHelper.getName(helper!.registerState.state)),
                onTap: () {
                  _refreshRegister();
                },
              ),
            ),
          ),
        ),
        actions: <Widget>[
          IconButton(
              icon: actionIcon,
              onPressed: () {
                showSearch(context: context, delegate: MagicSearch(data: []));
                // setState(() {
                //   if (actionIcon.icon == Icons.search) {
                //     actionIcon = const Icon(Icons.close, color: Colors.white);
                //     // appBarTitle = const TextField(
                //     //   style: TextStyle(color: Colors.white),
                //     //   decoration: InputDecoration(
                //     //       prefix: Icon(Icons.search, color: Colors.white),
                //     //       hintText: "Search..."),
                //     // );
                //     appBarTitle = TextFormField(
                //         cursorColor: Colors.black,
                //         decoration: InputDecoration(
                //           hintText: 'Search',
                //           hintStyle:
                //               TextStyle(color: '#CFCFCF'.ConvertHextoColor()),
                //           // suffixIcon: InkWell(
                //           //   child: Icon(
                //           //     Icons.search,
                //           //     color: Colors.black,
                //           //   ),
                //           //   onTap: () {
                //           //     ScaffoldMessenger.of(context).showSnackBar(
                //           //         SnackBar(content: Text('content')));
                //           //   },
                //           // ),
                //         ));
                //   } else {
                //     actionIcon = const Icon(Icons.search, color: Colors.white);
                //     appBarTitle = const Text("Messenger");
                //   }
                // });
              })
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
        // visible: authorize.IsView(
        //     'dashboard_cskh'), // Check isView not show floating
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
              CupertinoPageRoute(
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

  void _refreshRegister() {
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

  Widget _buildBody(BuildContext ctt) {
    proceed(ChatMessage chats) {
      Navigator.push(
        context,
        CupertinoPageRoute(
          builder: (context) => BlocProvider(
            create: (context) => ChatPageCubit(ChatRepository()),
            child: ChatPage(widget._helper, chats: chats),
          ),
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
      }
      if (state is ChatLoaded) {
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
