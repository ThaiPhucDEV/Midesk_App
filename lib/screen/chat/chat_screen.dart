import 'dart:async';
import 'dart:developer';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:flutter/material.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/chat_bloc/chat_cubit.dart';
import 'package:midesk/bloc/chat_bloc/chat_state.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/screen/chat/views/widget/component/screenComment.dart';
import 'package:midesk/screen/chat/views/widget/component/screenInbox.dart';
import 'package:midesk/screen/chat/views/widget/component/screenLiveChat.dart';
import 'package:midesk/screen/chat/views/widget/component/screenSolved.dart';
import 'package:midesk/theme/image.dart';
import 'package:midesk/utils/preference_utils.dart';
import '../../components/text_customize.dart';
import '../../libs/widgets/widget_emptydata.dart';
import '../../main.dart';
import '../../utils/app_string.dart';
import '../../utils/funtion_common.dart';
import '../../utils/translateError.dart';
import '../home_screen/bottomNav/ticket/component/shimmer.dart';

class ChatsScreen extends StatefulWidget {
  ScrollController? scrollController;
  ChatsScreen({
    this.scrollController,
    Key? key,
  }) : super(key: key);
  @override
  _ChatsScreenState createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> with TickerProviderStateMixin {
  late TabController _tabbarController;
  final int _selectedIndex = 1;
  bool extend = false;
  bool tokenExpired = false;
  bool rmIcons = false;
  Color colors = const Color.fromARGB(255, 223, 221, 221);
  Timer? timer;
  late ChatCubit _cubit;
  String? receivedState;
  TextEditingController _controller = TextEditingController();

  Widget appBarTitle = Text(
    locateCurrent == 'vi' ? "Tin nhắn" : AppString.textMessage,
    style: TextStyle(color: Colors.white),
  );
  Icon actionIcon = const Icon(Icons.search, color: Colors.white);
  void setupScrollController() {
    if (mounted) {
      if (widget.scrollController?.position.pixels == widget.scrollController?.position.maxScrollExtent) {
        _cubit.loadMoreChats();
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _cubit = context.read<ChatCubit>();
    // _cubit.deleteAll();
    PreferenceUtils.setBool('firstLoadMore', false);
    _cubit.fetchChats(index: 0, first: true);
    _controller = TextEditingController();
    widget.scrollController?.addListener(setupScrollController);
    _tabbarController = TabController(length: 4, vsync: this, initialIndex: 0);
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
                              _cubit.searchContactsCubit(data: _controller.text);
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
                                    print('get search from keyword: ${_controller.text}');
                                    _cubit.searchContactsCubit(data: _controller.text);
                                  },
                                );
                              },
                              color: Colors.white,
                            ),
                            hintText: translation(context).search,
                            contentPadding: const EdgeInsets.fromLTRB(0, 15.0, 0, 0),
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
                        appBarTitle = Text(translation(context).message);
                        _controller.text = "";
                        _cubit.fetchChats(index: state.index);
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
    return BlocBuilder<ChatCubit, ChatState>(builder: (context, state) {
      print('STATE ${state.status}');
      if (state.status == StateStatus.loading) {
        return LoadingShimmer.loadingShimmer(type: TypeLoading.chat);
      }

      if (state.status == StateStatus.loadingShadow) {
        return Stack(children: [
          // posts = state.chats;
          AbsorbPointer(
              absorbing: true,
              child: Container(
                  color: Colors.white,
                  child: Column(children: [
                    Material(
                        color: Colors.grey[200],
                        child: SizedBox(
                            height: 30,
                            child: TabBar(
                                indicatorColor: kThemeApp,
                                labelColor: Colors.black,
                                tabs: <Widget>[
                                  Tab(text: translation(context).inbox),
                                  Tab(text: translation(context).comment),
                                  const Tab(text: "Live Chat"),
                                  Tab(text: translation(context).solvedInbox),
                                ],
                                controller: _tabbarController))),
                    Expanded(
                        child: (state.chats.isEmpty)
                            ? EmptyData()
                            : TabBarView(physics: const NeverScrollableScrollPhysics(), controller: _tabbarController, children: [
                                ScreenInbox(newChats: state.chatsNew, countNewChat: state.countNewChat, scrollController: widget.scrollController!),
                                ScreenComment(scrollController: widget.scrollController!),
                                ScreenLiveChat(scrollController: widget.scrollController!),
                                ScreenSolved(scrollController: widget.scrollController!)
                              ]))
                  ]))),
          loadingWidget(title: translation(context).loading)
        ]);
      }

      if (state.status == StateStatus.loaded) {
        return Stack(
          children: [
            Container(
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
                                    _cubit.fetchChats(index: 0, first: false);
                                  case 1:
                                    _cubit.fetchChats(index: 1);
                                  case 2:
                                    _cubit.fetchChats(index: 2);
                                  case 3:
                                    _cubit.fetchChats(index: 3);
                                }
                                _cubit.changeIndex(index);
                              },
                              indicatorColor: kThemeApp,
                              labelColor: Colors.black,
                              tabs: <Widget>[
                                Tab(
                                    child: Text(
                                  textAlign: TextAlign.center,
                                  translation(context).inbox,
                                  style: const TextStyle(fontSize: 13.0),
                                )),
                                Tab(
                                    child: Text(
                                  translation(context).comment,
                                  style: const TextStyle(fontSize: 13.0),
                                )),
                                const Tab(
                                    child: Text(
                                  "Live Chat",
                                  style: TextStyle(fontSize: 13.0),
                                )),
                                Tab(
                                    child: Text(
                                  translation(context).solvedInbox,
                                  style: const TextStyle(fontSize: 13.0),
                                )),
                              ],
                              controller: _tabbarController))),
                  Expanded(
                    child: (state.chats.isEmpty)
                        ? EmptyData()
                        : TabBarView(
                            physics: const NeverScrollableScrollPhysics(),
                            controller: _tabbarController,
                            children: [
                              ScreenInbox(newChats: state.chatsNew, countNewChat: state.countNewChat, scrollController: widget.scrollController!),
                              ScreenComment(scrollController: widget.scrollController!),
                              ScreenLiveChat(scrollController: widget.scrollController!),
                              ScreenSolved(scrollController: widget.scrollController!),
                            ],
                          ),
                  ),
                ],
              ),
            ),
            if (state.status == StateStatus.handleByStatusCode) Center(child: Text(state.mess))
          ],
        );
      }
      if (state.status == StateStatus.failure) {
        return Center(
            child: Text(
          state.mess,
          style: TextStyleCustom.dynamicLightTextStyle(fontStyle: FontStyle.italic, fontSize: 13, fontWeight: FontWeight.w300),
        ));
      }
      if (state.status == StateStatus.searchFailure) {
        return Center(
          child: Text(
            state.mess,
            style: TextStyleCustom.dynamicLightTextStyle(fontStyle: FontStyle.italic, fontSize: 13, fontWeight: FontWeight.w300),
          ),
        );
      }
      return Stack(
        children: [
          Container(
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
                                  _cubit.fetchChats(index: 0, first: false);
                                case 1:
                                  _cubit.fetchChats(index: 1);
                                case 2:
                                  _cubit.fetchChats(index: 2);
                                case 3:
                                  _cubit.fetchChats(index: 3);
                              }
                              _cubit.changeIndex(index);
                            },
                            indicatorColor: kThemeApp,
                            labelColor: Colors.black,
                            tabs: <Widget>[
                              Tab(
                                  child: Text(
                                textAlign: TextAlign.center,
                                translation(context).inbox,
                                style: const TextStyle(fontSize: 13.0),
                              )),
                              Tab(
                                  child: Text(
                                translation(context).comment,
                                style: const TextStyle(fontSize: 13.0),
                              )),
                              const Tab(
                                  child: Text(
                                "Live Chat",
                                style: TextStyle(fontSize: 13.0),
                              )),
                              Tab(
                                  child: Text(
                                translation(context).solvedInbox,
                                style: const TextStyle(fontSize: 13.0),
                              )),
                            ],
                            controller: _tabbarController))),
                Expanded(
                  child: (state.chats.isEmpty)
                      ? EmptyData()
                      : TabBarView(
                          physics: const NeverScrollableScrollPhysics(),
                          controller: _tabbarController,
                          children: [
                            ScreenInbox(newChats: state.chatsNew, countNewChat: state.countNewChat, scrollController: widget.scrollController!),
                            ScreenComment(scrollController: widget.scrollController!),
                            ScreenLiveChat(scrollController: widget.scrollController!),
                            ScreenSolved(scrollController: widget.scrollController!),
                          ],
                        ),
                ),
              ],
            ),
          ),
          if (state.status == StateStatus.handleByStatusCode)
            Visibility(
              visible: state.isVisibi,
              child: Container(
                color: Colors.black26.withOpacity(0.2),
                child: CupertinoAlertDialog(
                  title: Text(FunctionCommon.getAlert(state.mess)),
                  actions: [
                    TextButton(onPressed: () => {_cubit.dismissDialog()}, child: Text("OK"))
                  ],
                  content: Center(
                      child: Text(
                    TranslateError.changeLanguageError(state.mess),
                    style: TextStyleCustom.dynamicLightTextStyle(
                        // fontStyle: FontStyle.italic,
                        fontSize: 13,
                        fontWeight: FontWeight.w300),
                  )),
                ),
              ),
            )
        ],
      );
      // return LoadingShimmer.loadingShimmer(type: TypeLoading.chat);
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
      decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.rectangle, borderRadius: BorderRadius.all(Radius.circular(12))),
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
                borderRadius: BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12))),
          ),
          const SizedBox(
            height: 20,
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 5.0),
            child: Text(
              'Login Expired',
              style: TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold),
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
