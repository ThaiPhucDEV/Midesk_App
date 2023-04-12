import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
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
import 'package:midesk/libs/item_loading.dart';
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

import '../../components/text_customize.dart';
import '../../service/socket/socket_service.dart';
import '../../utils/app_string.dart';

class ChatsScreen extends StatefulWidget {
  // final SIPUAHelper? _helper;
  const ChatsScreen({Key? key}) : super(key: key);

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
  //SIPUAHelper? get helper => widget._helper;
  late RegistrationState _registerState;
  ScrollController scrollController = ScrollController();
  final NavigationService navigationService = locator<NavigationService>();
  Timer? timer;
  late ChatCubit _cubit;
  var refreshKey = GlobalKey<RefreshIndicatorState>();
  String? receivedState;
  TextEditingController _controller = TextEditingController();
  Widget appBarTitle = const Text(
    strings.textMessage,
    style: TextStyle(color: Colors.white),
  );
  Icon actionIcon = const Icon(Icons.search, color: Colors.white);

  void setupScrollController() {
    print(scrollController.position.extentAfter);
    if (scrollController.position.pixels ==
        scrollController.position.maxScrollExtent) {
      _cubit.loadMoreChats();
    }
  }

  @override
  void initState() {
    super.initState();
    _cubit = context.read<ChatCubit>();
    _cubit.fetchChats(refresh: true);
    _controller = TextEditingController();
    // _controller.addListener(_onSearchChange);
    // setupScrollController(context);
    scrollController = ScrollController()..addListener(setupScrollController);
    //helper!.addSipUaHelperListener(this);
    //register();
  }

  void debouncing({required Function() function, int waitForMs = 1000}) {
    timer?.cancel();
    timer = Timer(Duration(milliseconds: waitForMs), function);
  }

  void _onSearchChange() {
    debouncing(
      function: () {
        print('get search from keyword: ${_controller.text}');
        _cubit.searchContactsCubit(data: _controller.text);
      },
    );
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
    //helper!.start(settings);
  }

  @override
  deactivate() {
    super.deactivate();
    //helper!.removeSipUaHelperListener(this);
  }

  @override
  void dispose() {
    _controller.removeListener(_onSearchChange);
    super.dispose();
  }

  @override
  void registrationStateChanged(RegistrationState state) {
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
        // leading: Align(
        //   alignment: Alignment.centerRight,
        //   child: Padding(
        //     padding: const EdgeInsets.only(left: 15.0),
        //     child: Hero(
        //       tag: 'hero-profile-picture',
        //       child: Avatar.small(
        //         url:
        //             "https://cdn3.iconfinder.com/data/icons/vector-icons-6/96/256-512.png",
        //         state:
        //             stated(EnumHelper.getName(helper!.registerState.state)),
        //         onTap: () {
        //           _refreshRegister();
        //         },
        //       ),
        //     ),
        //   ),
        // ),
        actions: <Widget>[
          IconButton(
              icon: actionIcon,
              onPressed: () {
                setState(() {
                  if (this.actionIcon.icon == Icons.search) {
                    this.actionIcon = const Icon(Icons.close);
                    this.appBarTitle = TextField(
                      controller: _controller,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        prefixIcon: IconButton(
                          icon: const Icon(Icons.search),
                          onPressed: () {
                            debouncing(
                              function: () {
                                print(
                                    'get search from keyword: ${_controller.text}');
                                _cubit.searchContactsCubit(
                                    data: _controller.text);
                              },
                            );
                          },
                          color: Colors.white,
                        ),
                        hintText: "Search...",
                        contentPadding: EdgeInsets.fromLTRB(0, 15.0, 0, 0),
                        hintStyle: TextStyle(color: Colors.white),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.white),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.white),
                        ),
                      ),
                    );
                  } else {
                    this.actionIcon = const Icon(Icons.search);
                    this.appBarTitle = const Text("Messenger");
                    _controller.text = "";
                    _cubit.fetchChats(refresh: false);
                  }
                });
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
      // floatingActionButton: SpeedDial(
      //   // visible: authorize.IsView(
      //   //     'dashboard_cskh'), // Check isView not show floating
      //   icon: Icons.add,
      //   spacing: 3,
      //   overlayColor: Colors.white,
      //   backgroundColor: Colors.green,
      //   animatedIconTheme: const IconThemeData.fallback(),
      //   shape: const CircleBorder(),
      //   children: [
      //     SpeedDialChild(
      //       child: !rmIcons ? const Icon(Icons.call) : null,
      //       backgroundColor: const Color.fromARGB(255, 98, 59, 241),
      //       foregroundColor: Colors.white,
      //       // onTap: () => Navigator.push(
      //       //   context,
      //       //   CupertinoPageRoute(
      //       //     builder: (context) => CallContent(helper),
      //       //   ),
      //       // ),
      //       onLongPress: () => debugPrint('FIRST CHILD LONG PRESS'),
      //     ),
      //     SpeedDialChild(
      //       child: !rmIcons ? const Icon(Icons.account_circle) : null,
      //       backgroundColor: Colors.red,
      //       foregroundColor: Colors.white,
      //       //label: 'First',
      //       onTap: () => setState(() => rmIcons = !rmIcons),
      //       onLongPress: () => debugPrint('FIRST CHILD LONG PRESS'),
      //     ),
      //     SpeedDialChild(
      //       child: !rmIcons ? const Icon(Icons.brush) : null,
      //       backgroundColor: Colors.deepOrange,
      //       foregroundColor: Colors.white,
      //       onTap: () => debugPrint('SECOND CHILD'),
      //     ),
      //   ],
      // ),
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
    //helper!.start(settings);
  }

  Widget _buildBody(BuildContext ctt) {
    void onTap(ChatMessage chats) {
      Navigator.push(
        context,
        CupertinoPageRoute(
          builder: (context) => BlocProvider(
            create: (context) =>
                ChatPageCubit(SocketService(), ChatRepository()),
            child: ChatPage(chats: chats, idKey: chats.id_key),
          ),
        ),
      ).then((value) {
        _cubit.fetchChats(refresh: false);
      });
    }

    return RefreshIndicator(onRefresh: () async {
      BlocProvider.of<ChatCubit>(context).fetchChats(
        refresh: true,
      );
    }, child: BlocBuilder<ChatCubit, ChatState>(builder: (context, state) {
      List<ChatMessage> posts = [];
      bool isLoading = false;
      if (state.status == StateStatus.loading) {
        posts = state.chats;
        return _loadingIndicator();
      }
      isLoading = true;
      if (state.status == StateStatus.loaded) {
        posts = state.chats;
      }
      if (state.status == StateStatus.failure) {
        return Center(
          child: Text(state.mess),
        );
      }
      if (state.status == StateStatus.searchFailure) {
        return Center(
          child: Text(
            state.mess,
            style: TextStyleCustom.dynamicLightTextStyle(
                fontStyle: FontStyle.italic,
                fontSize: 13,
                fontWeight: FontWeight.w300),
          ),
        );
      }

      return ListView.builder(
        key: refreshKey,
        shrinkWrap: true,
        controller: scrollController,
        itemBuilder: (context, index) {
          if (index == posts.length) {
            if (state.canLoadmore == true) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: Align(
                    alignment: Alignment.center,
                    child: CircularProgressIndicator(
                      color: kThemeApp,
                    )),
              );
            } else {
              return Container(
                  padding: const EdgeInsets.all(10.0),
                  alignment: Alignment.center,
                  child: const Text(
                    'No chat to load!',
                    style: TextStyle(fontSize: 14.0, color: Colors.black54),
                  ));
            }
          }
          return ChatCard(
              chats: posts[index],
              press: () {
                onTap(posts[index]);
              });
        },
        itemCount: posts.length + 1,
      );
    }));
  }

  Widget _loadingIndicator() {
    return Padding(
      padding: EdgeInsets.all(8.0),
      child: Center(
          child: ItemLoading(
        title: strings.textLoadingWait,
      )),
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

  // void showMyDialog() {
  //   showDialog(
  //       barrierDismissible: false,
  //       context: navigationService.navigatorKey.currentContext!,
  //       builder: (_) {
  //         timer = Timer(const Duration(seconds: 5), () {
  //           BlocProvider.of<AuthenticationBloc>(context)
  //               .add(AuthenticationLoggedOut());
  //           PreferenceUtils.remove("profile");
  //           Navigator.pop(navigationService.navigatorKey.currentContext!);
  //         });
  //         return Dialog(
  //           shape:
  //               RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  //           elevation: 0,
  //           backgroundColor: Colors.transparent,
  //           child: _buildChild(navigationService.navigatorKey.currentContext!),
  //         );
  //       }).then((value) => {
  //         if (timer!.isActive) {timer!.cancel()}
  //       });
  // }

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
            // ignore: sort_child_properties_last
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
