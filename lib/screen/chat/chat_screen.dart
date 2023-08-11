import 'dart:async';
import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:flutter/material.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/chat_bloc/chat_cubit.dart';
import 'package:midesk/bloc/chat_bloc/chat_state.dart';
import 'package:midesk/bloc/chat_bloc/page/chat_page_cubit.dart';
import 'package:flutter/cupertino.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/respository/chat_respository.dart';
import 'package:midesk/respository/ticket_repository.dart';
import 'package:midesk/screen/chat/components/chat_card.dart';
import 'package:midesk/screen/chat/views/chat/chat_page.dart';
import 'package:midesk/service/service_location.dart';
import 'package:midesk/theme/image.dart';

import '../../components/text_customize.dart';
import '../../libs/src/sip_ua_helper.dart';
import '../../libs/widgets/empty_data_widget.dart';
import '../../service/socket/socket_service_chat.dart';
import '../../utils/app_string.dart';
import '../home_screen/bottomNav/ticket/component/shimmer.dart';

class ChatsScreen extends StatefulWidget {
  final SIPUAHelper? _helper;
  ScrollController? scrollController;
  ChatsScreen(
    this._helper, {
    this.scrollController,
    Key? key,
  }) : super(key: key);
  @override
  _ChatsScreenState createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen>
    with TickerProviderStateMixin
    implements SipUaHelperListener {
  late TabController _tabbarController;
  final int _selectedIndex = 1;
  bool extend = false;
  bool tokenExpired = false;
  bool rmIcons = false;
  Color colors = const Color.fromARGB(255, 223, 221, 221);
  SIPUAHelper? get helper => widget._helper;
  late RegistrationState registerState;
  final NavigationService navigationService = locator<NavigationService>();
  Timer? timer;
  late ChatCubit _cubit;
  String? receivedState;
  TextEditingController _controller = TextEditingController();
  Widget appBarTitle = const Text(
    AppString.textMessage,
    style: TextStyle(color: Colors.white),
  );
  Icon actionIcon = const Icon(Icons.search, color: Colors.white);

  void setupScrollController() {
    if (mounted) {
      print(widget.scrollController?.position.extentAfter);
      if (widget.scrollController?.position.pixels ==
          widget.scrollController?.position.maxScrollExtent) {
        _cubit.loadMoreChats();
      }
    }
  }

  @override
  void registrationStateChanged(RegistrationState state) {
    print("[TAG] + $state");
    setState(() {
      registerState = state;
    });
  }

  @override
  void initState() {
    super.initState();
    _cubit = context.read<ChatCubit>();
    _cubit.fetchChats(refresh: true);
    _controller = TextEditingController();
    widget.scrollController?.addListener(setupScrollController);
    _tabbarController = TabController(
      length: 4,
      vsync: this,
      initialIndex: 0,
    );
    // _tabbarController.addListener(addListenertabController);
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

  @override
  deactivate() {
    super.deactivate();
    helper!.removeSipUaHelperListener(this);
  }

  @override
  void dispose() {
    _controller.removeListener(_onSearchChange);
    // widget.scrollController?.dispose();
    _tabbarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SizeExtension().init(context);
    return BlocBuilder<ChatCubit, ChatState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            elevation: 0,
            backgroundColor: kAppBar,
            title: appBarTitle,
            centerTitle: true,
            leadingWidth: 54,
            actions: <Widget>[
              IconButton(
                  icon: actionIcon,
                  onPressed: () {
                    setState(() {
                      if (this.actionIcon.icon == Icons.search) {
                        this.actionIcon = const Icon(Icons.close);
                        this.appBarTitle = TextField(
                          onChanged: (value) {
                            if (value.isEmpty) {
                              _cubit.searchContactsCubit(
                                  data: _controller.text);
                            }
                          },
                          controller: _controller,
                          style: const TextStyle(color: Colors.white),
                          onSubmitted: (value) {
                            _cubit.searchContactsCubit(data: _controller.text);
                          },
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
                            contentPadding:
                                const EdgeInsets.fromLTRB(0, 15.0, 0, 0),
                            hintStyle: const TextStyle(color: Colors.white),
                            enabledBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: Colors.white),
                            ),
                            focusedBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: Colors.white),
                            ),
                          ),
                        );
                      } else {
                        actionIcon = const Icon(Icons.search);
                        appBarTitle = const Text("Messenger");
                        _controller.text = "";
                        _cubit.fetchChats(refresh: true, index: state.index);
                      }
                    });
                  })
            ],
          ),
          body: SafeArea(
              child: Stack(children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: SafeArea(child: _buildBody(context)),
              ),
            ]),
          ])),
          // floatingActionButton: SpeedDial(
          //   // visible: authorize.IsView(
          //   //     'dashboard_cskh'), // Check isView not show floating
          //   icon: Icons.call,
          //   spacing: 3,
          //   overlayColor: Colors.white,
          //   backgroundColor: Colors.green,
          //   animatedIconTheme: const IconThemeData.fallback(),
          //   shape: const CircleBorder(),
          //   onPress: () => Navigator.push(
          //     context,
          //     CupertinoPageRoute(
          //       builder: (context) => CallContent(helper),
          //     ),
          //   ),
          //   // children: [
          //   //   SpeedDialChild(
          //   //     child: !rmIcons ? const Icon(Icons.call) : null,
          //   //     backgroundColor: const Color.fromARGB(255, 98, 59, 241),
          //   //     foregroundColor: Colors.white,
          //   //     onTap: () => Navigator.push(
          //   //       context,
          //   //       CupertinoPageRoute(
          //   //         builder: (context) => CallContent(helper),
          //   //       ),
          //   //     ),
          //   //     onLongPress: () => debugPrint('FIRST CHILD LONG PRESS'),
          //   //   ),
          //   //   SpeedDialChild(
          //   //     child: !rmIcons ? const Icon(Icons.account_circle) : null,
          //   //     backgroundColor: Colors.red,
          //   //     foregroundColor: Colors.white,
          //   //     //label: 'First',
          //   //     onTap: () => setState(() => rmIcons = !rmIcons),
          //   //     onLongPress: () => debugPrint('FIRST CHILD LONG PRESS'),
          //   //   ),
          //   //   SpeedDialChild(
          //   //     child: !rmIcons ? const Icon(Icons.brush) : null,
          //   //     backgroundColor: Colors.deepOrange,
          //   //     foregroundColor: Colors.white,
          //   //     onTap: () => debugPrint('SECOND CHILD'),
          //   //   ),
          //   // ],
          // ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext ctt) {
    // void onTap(ChatMessage chats) {
    //   Navigator.push(
    //     context,
    //     CupertinoPageRoute(
    //       builder: (context) => BlocProvider(
    //         create: (context) => ChatPageCubit(
    //             SocketChat(), ChatRepository(), TicketRepository()),
    //         child: ChatPage(chats: chats, idKey: chats.id_key),
    //       ),
    //     ),
    //   ).then((value) {
    //     _cubit.fetchChats(refresh: false);
    //   });
    // }

    return RefreshIndicator(onRefresh: () async {
      _cubit.fetchChats(refresh: true);
    }, child: BlocBuilder<ChatCubit, ChatState>(builder: (context, state) {
      bool isLoading = false;
      if (state.status == StateStatus.loading) {
        return LoadingShimmer.loadingShimmer(type: TypeLoading.chat);
      }
      isLoading = true;

      if (state.status == StateStatus.loadingShadow) {
        return Stack(
          children: [
            // posts = state.chats;
            AbsorbPointer(
              absorbing: true,
              child: Container(
                color: Colors.white,
                child: Column(
                  children: [
                    Material(
                      color: Colors.grey[200],
                      child: SizedBox(
                        height: 30,
                        child: TabBar(
                          indicatorColor: kThemeApp,
                          labelColor: Colors.black,
                          tabs: const <Widget>[
                            Tab(text: "Inbox"),
                            Tab(text: "Comment"),
                            Tab(text: "Live Chat"),
                            Tab(text: "Solved"),
                          ],
                          controller: _tabbarController,
                        ),
                      ),
                    ),
                    Expanded(
                      child: (state.chats.isEmpty)
                          ? EmptyDataWidget()
                          : TabBarView(
                              physics: const NeverScrollableScrollPhysics(),
                              controller: _tabbarController,
                              children: [
                                buildSuccess(state, index: state.index),
                                buildSuccess(state, index: state.index),
                                buildSuccess(state, index: state.index),
                                buildSuccess(state, index: state.index),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
            loadingWidget(title: 'Loading...')
          ],
        );
      }

      if (state.status == StateStatus.loaded) {
        print('SUCCESSSSS Chat');
        return Container(
          color: Colors.white,
          child: Column(
            children: [
              Material(
                color: Colors.grey[200],
                child: SizedBox(
                  height: 30,
                  child: TabBar(
                    onTap: (index) {
                      switch (index) {
                        case 0:
                          _cubit.fetchChats(index: 0, shadow: true);
                        case 1:
                          _cubit.fetchChats(index: 1, shadow: true);
                        case 2:
                          _cubit.fetchChats(index: 2, shadow: true);
                        case 3:
                          _cubit.fetchChats(index: 3, shadow: true);
                      }
                      _cubit.changeIndex(index);
                    },
                    indicatorColor: kThemeApp,
                    labelColor: Colors.black,
                    tabs: const <Widget>[
                      Tab(text: "Inbox"),
                      Tab(text: "Comment"),
                      Tab(text: "Live Chat"),
                      Tab(text: "Solved"),
                    ],
                    controller: _tabbarController,
                  ),
                ),
              ),
              Expanded(
                child: (state.chats.isEmpty)
                    ? EmptyDataWidget()
                    : TabBarView(
                        physics: const NeverScrollableScrollPhysics(),
                        controller: _tabbarController,
                        children: [
                          buildSuccess(state, index: state.index),
                          buildSuccess(state, index: state.index),
                          buildSuccess(state, index: state.index),
                          buildSuccess(state, index: state.index),
                        ],
                      ),
              ),
            ],
          ),
        );
      }
      if (state.status == StateStatus.failure) {
        return Center(
            child: Text(
          state.mess,
          style: TextStyleCustom.dynamicLightTextStyle(
              fontStyle: FontStyle.italic,
              fontSize: 13,
              fontWeight: FontWeight.w300),
        ));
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
      return LoadingShimmer.loadingShimmer(type: TypeLoading.chat);
    }));
  }

  buildSuccess(ChatState state, {int? index = -1}) {
    return RefreshIndicator(
      onRefresh: () async {
        _cubit.fetchChats(refresh: true, index: index ?? 0);
      },
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 16.0),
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
                      : const Text(
                          'No chat to load!',
                          style:
                              TextStyle(fontSize: 14.0, color: Colors.black54),
                        )),
            );
          }
          return Padding(
            padding: const EdgeInsets.only(top: 0.0),
            child: ChatCard(
                chats: state.chats[index],
                press: () {
                  onTap(context, state, index);
                  // onTap(state.chats[index]);
                }),
          );
        },
        itemCount: state.chats.length + 1,
      ),
    );
  }

  void onTap(BuildContext context, ChatState state, int index) {
    Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (context) => BlocProvider(
          create: (context) =>
              ChatPageCubit(SocketChat(), ChatRepository(), TicketRepository()),
          child: ChatPage(
              flag: state.chats[index].flag,
              chats: state.chats[index],
              idKey: state.chats[index].id_key),
        ),
      ),
    ).then((value) {
      _cubit.fetchChats(refresh: false, index: state.index);
    });
  }

  Widget _loadingIndicator() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Center(child: ItemLoading()),
    );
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

  @override
  void callStateChanged(Call call, CallState state) {
    //NO OP
  }

  @override
  void transportStateChanged(TransportState state) {}

  @override
  void onNewMessage(SIPMessageRequest msg) {
    // NO OP
  }

  @override
  void onNewNotify(Notify ntf) {
    // NO OP
  }
}
