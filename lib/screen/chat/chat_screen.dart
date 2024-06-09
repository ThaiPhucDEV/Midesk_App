import 'dart:async';
import 'dart:developer';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:midesk/utils/accessories/size/scale_size.dart';
import 'package:flutter/material.dart';
import 'package:midesk/utils/accessories/style/HexColor.dart';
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
import '../../utils/action/dialogRangDate.dart';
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

class ParentFilter {
  String subject;
  List<ItemFilter> itemFilter;
  ParentFilter({this.subject = '', this.itemFilter = const []});
}

class ItemFilter {
  String title;
  String id;
  bool checked;
  ItemFilter({this.id = '', this.title = '', this.checked = false});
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
    locateCurrent == 'vi' ? "Tin nhắn" : 'Message',
    style: const TextStyle(color: Colors.white),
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
    // debouncing(
    // function: () {
    print('get search from keyword: ${_controller.text}');
    _cubit.searchContactsCubit(data: _controller.text);
    // },
    // );
  }

  @override
  deactivate() {
    super.deactivate();
  }

  @override
  void dispose() {
    // _controller.removeListener(_onSearchChange);
    // widget.scrollController?.dispose();
    _tabbarController.dispose();
    super.dispose();
  }

  List<ParentFilter> valuesChannel = [
    ParentFilter(
      subject: 'Channels',
      itemFilter: [
        ItemFilter(title: 'Zalo'),
        ItemFilter(title: 'Chat'),
      ],
    ),
    ParentFilter(
      subject: 'Options',
      itemFilter: [
        ItemFilter(title: 'Trả lời', id: '1'),
        ItemFilter(title: 'Chưa trả lời', id: '2'),
        ItemFilter(title: 'Có số điện thoại', id: '3'),
        ItemFilter(title: 'Đã xử lý', id: '4'),
        ItemFilter(title: 'Chưa xử lý', id: '5'),
      ],
    ),
    ParentFilter(
      subject: 'Assignee',
      itemFilter: [
        ItemFilter(title: 'Thuỳ admin'),
        ItemFilter(title: 'Dat Van'),
        ItemFilter(title: 'Bich ngoc'),
        ItemFilter(title: 'Hang admin'),
        ItemFilter(title: 'Ky tran dev'),
        ItemFilter(title: 'TT trinh'),
        ItemFilter(title: 'Tien co'),
      ],
    ),
    ParentFilter(
      subject: 'Fanpage',
      itemFilter: [
        ItemFilter(title: 'The Sun Also Rises', id: "00"),
      ],
    ),
    ParentFilter(
      subject: 'Tags',
      itemFilter: [
        ItemFilter(title: 'MiCXM'),
        ItemFilter(title: 'Midesk'),
        ItemFilter(title: 'Sản phẩm công nghệ'),
        ItemFilter(title: 'Support'),
        ItemFilter(title: 'Tư vấn bán hàng'),
        ItemFilter(title: 'Tư vấn đổi trả'),
      ],
    ),
  ];
  String valueOption = '';
  String valueFanpage = '';
  List<String> tags = [];
  String selectDate = '';
  DateTime? start;
  DateTime? end;
  @override
  Widget build(BuildContext context) {
    initDateChat();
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
                        _cubit.fetchChats(index: state.pageIndex);
                      }
                    });
                  }),
              IconButton(
                  icon: const Icon(Icons.filter_alt),
                  onPressed: () {
                    showDialog(
                      builder: (context) {
                        return Stack(children: [
                          Dialog(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            child: DefaultTextStyle(
                              style: const TextStyle(fontSize: 12.0, color: Colors.white),
                              child: StatefulBuilder(
                                builder: (BuildContext context, StateSetter setState) => Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 15),
                                        child: Text(translation(context).filter,
                                            style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 16)),
                                      ),
                                      const Divider(thickness: 0.1, color: Colors.black),
                                      Flexible(
                                        child: SingleChildScrollView(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              for (var keys in valuesChannel)
                                                Padding(
                                                  padding: const EdgeInsets.all(4.0),
                                                  child: ExpansionTile(
                                                      initiallyExpanded: keys.subject == "Channels" ? true : false,
                                                      collapsedBackgroundColor: Colors.grey.shade100,
                                                      textColor: Colors.blue,
                                                      backgroundColor: Colors.grey.shade100,
                                                      title: Text(keys.subject,
                                                          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
                                                      shape: const RoundedRectangleBorder(
                                                          borderRadius: BorderRadius.all(Radius.circular(20))),
                                                      collapsedShape: const RoundedRectangleBorder(
                                                          borderRadius: BorderRadius.all(Radius.circular(20))),
                                                      children: [
                                                        SizedBox(
                                                            height: keys.itemFilter.length >= 3 ? 300 : 120.0,
                                                            child: SingleChildScrollView(
                                                                child: Column(children: [
                                                              for (var key in keys.itemFilter)
                                                                keys.subject == 'Tags'
                                                                    ? InkWell(
                                                                        onTap: () {
                                                                          setState(() {
                                                                            key.checked = !key.checked;
                                                                          });
                                                                        },
                                                                        child: Row(
                                                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                            children: [
                                                                              Container(
                                                                                margin: const EdgeInsets.only(left: 20),
                                                                                padding: const EdgeInsets.symmetric(
                                                                                    horizontal: 5, vertical: 3),
                                                                                decoration: BoxDecoration(
                                                                                    borderRadius: BorderRadius.circular(12),
                                                                                    color: convertTag(key.title).HexToColor()),
                                                                                child: Text(key.title),
                                                                              ),
                                                                              Checkbox(
                                                                                  value: key.checked,
                                                                                  onChanged: (data) {
                                                                                    setState(() {
                                                                                      key.checked = data!;
                                                                                    });
                                                                                  })
                                                                            ]),
                                                                      )
                                                                    : Padding(
                                                                        padding: const EdgeInsets.only(left: 20.0),
                                                                        child: CheckboxListTile(
                                                                            title: Text(key.title,
                                                                                style: const TextStyle(fontSize: 12)),
                                                                            value: key.checked,
                                                                            onChanged: (value) {
                                                                              if (keys.subject == "Fanpage") {
                                                                                valueFanpage = key.id;
                                                                              } else {}
                                                                              setState(() {
                                                                                key.checked = value!;
                                                                              });
                                                                              print(valueFanpage);
                                                                            }))
                                                            ])))
                                                      ]),
                                                ),
                                              InkWell(
                                                  onTap: () {
                                                    final dialog = DialogRangeDate(
                                                        end: end,
                                                        start: start,
                                                        selectedDate: selectDate,
                                                        handle: (p0) {
                                                          selectDate = p0;
                                                          print('selected $selectDate');
                                                        });
                                                    dialog.showDialogRangePicker(context, setState);
                                                  },
                                                  child: Container(
                                                      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                                                      decoration: BoxDecoration(
                                                          borderRadius: BorderRadius.circular(20), color: Colors.grey.shade100),
                                                      padding: const EdgeInsets.all(20),
                                                      alignment: Alignment.centerLeft,
                                                      child: Row(
                                                        children: [
                                                          const Text("Custom",
                                                              style: TextStyle(
                                                                  fontWeight: FontWeight.w500,
                                                                  fontSize: 14,
                                                                  color: Colors.black)),
                                                          Text("\t\t${selectDate.split('-').first} to ",
                                                              style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                                          Text(selectDate.split('-').last,
                                                              style: const TextStyle(fontSize: 12, color: Colors.grey))
                                                        ],
                                                      )))
                                              // ExpansionTile(
                                              //     textColor: Colors.blue,
                                              //     backgroundColor: Colors.grey.shade100,
                                              //     title: const Text("Channels",
                                              //         style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
                                              //     shape: const RoundedRectangleBorder(
                                              //         borderRadius: BorderRadius.all(Radius.circular(20))),
                                              //     collapsedShape: const RoundedRectangleBorder(
                                              //         borderRadius: BorderRadius.all(Radius.circular(50))),
                                              //     children: [
                                              //     ]),
                                              // const SizedBox(height: 5.0),
                                              // ExpansionTile(
                                              //     textColor: Colors.blue,
                                              //     collapsedTextColor: Colors.black,
                                              //     backgroundColor: Colors.grey.shade100,
                                              //     title: const Text("Options",
                                              //         style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
                                              //     maintainState: true,
                                              //     shape: const RoundedRectangleBorder(
                                              //         borderRadius: BorderRadius.all(Radius.circular(20))),
                                              //     collapsedShape: const RoundedRectangleBorder(
                                              //         borderRadius: BorderRadius.all(Radius.circular(50))),
                                              //     children: [
                                              //       for (var key in valuesOption.keys)
                                              //         Padding(
                                              //             padding: const EdgeInsets.only(left: 20.0),
                                              //             child: CheckboxListTile(
                                              //                 title: Text(key, style: const TextStyle(fontSize: 12)),
                                              //                 value: valuesOption[key],
                                              //                 onChanged: (value) {
                                              //                   setState(() {
                                              //                     valuesOption[key] = value!;
                                              //                   });
                                              //                 }))
                                              //     ]),
                                              // const SizedBox(height: 5.0),
                                              // ExpansionTile(
                                              //     backgroundColor: Colors.grey.shade100,
                                              //     textColor: Colors.blue,
                                              //     title: const Text("Assignee",
                                              //         style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
                                              //     maintainState: true,
                                              //     shape: const RoundedRectangleBorder(
                                              //         borderRadius: BorderRadius.all(Radius.circular(20))),
                                              //     collapsedShape: const RoundedRectangleBorder(
                                              //         borderRadius: BorderRadius.all(Radius.circular(50))),
                                              //     children: [
                                              //       SizedBox(
                                              //           height: 300.0,
                                              //           child: SingleChildScrollView(
                                              //               child: Column(children: [
                                              //             for (var key in valuesAssignee.keys)
                                              //               Padding(
                                              //                   padding: const EdgeInsets.only(left: 20.0),
                                              //                   child: CheckboxListTile(
                                              //                       title: Text(key, style: const TextStyle(fontSize: 12)),
                                              //                       value: valuesAssignee[key],
                                              //                       onChanged: (value) {
                                              //                         setState(() {
                                              //                           valuesAssignee[key] = value!;
                                              //                         });
                                              //                       }))
                                              //           ])))
                                              //     ]),
                                              // const SizedBox(height: 5.0),
                                              // ExpansionTile(
                                              //     backgroundColor: Colors.grey.shade100,
                                              //     textColor: Colors.blue,
                                              //     //valuesFanpage
                                              //     title: const Text("Fanpage",
                                              //         style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
                                              //     maintainState: true,
                                              //     shape: const RoundedRectangleBorder(
                                              //         borderRadius: BorderRadius.all(Radius.circular(20))),
                                              //     collapsedShape: const RoundedRectangleBorder(
                                              //         borderRadius: BorderRadius.all(Radius.circular(50))),
                                              //     children: [
                                              //       for (var key in valuesFanpage.keys)
                                              //         Padding(
                                              //             padding: const EdgeInsets.only(left: 20.0),
                                              //             child: CheckboxListTile(
                                              //                 title: Text(key, style: const TextStyle(fontSize: 12)),
                                              //                 value: valuesFanpage[key],
                                              //                 onChanged: (value) {
                                              //                   setState(() {
                                              //                     valuesFanpage[key] = value!;
                                              //                   });
                                              //                 }))
                                              //     ]),
                                              // const SizedBox(height: 5.0),
                                              // ExpansionTile(
                                              //   //valuesTag
                                              //   backgroundColor: Colors.grey.shade100,
                                              //   textColor: Colors.blue,
                                              //   title: const Text("Tags",
                                              //       style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
                                              //   maintainState: true,
                                              //   shape: const RoundedRectangleBorder(
                                              //       borderRadius: BorderRadius.all(Radius.circular(20))),
                                              //   collapsedShape: const RoundedRectangleBorder(
                                              //       borderRadius: BorderRadius.all(Radius.circular(50))),
                                              //   children: [
                                              //     for (var key in valuesTag.keys)
                                              //       InkWell(
                                              //         onTap: () {
                                              //           setState(() {
                                              //             valuesTag[key] = !valuesTag[key]!;
                                              //             if (!tags.contains(key)) {
                                              //               tags.add(key);
                                              //               print('dataa1 ${tags}');
                                              //             }
                                              //           });
                                              //         },
                                              //         child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                              //           Container(
                                              //             margin: const EdgeInsets.only(left: 20),
                                              //             padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                                              //             decoration: BoxDecoration(
                                              //                 borderRadius: BorderRadius.circular(12),
                                              //                 color: convertTag(key).HexToColor()),
                                              //             child: Text(key),
                                              //           ),
                                              //           Checkbox(
                                              //               value: valuesTag[key],
                                              //               onChanged: (data) {
                                              //                 setState(() {
                                              //                   valuesTag[key] = data!;
                                              //                 });
                                              //               })
                                              //         ]),
                                              //       )
                                              //   ],
                                              // )
                                            ],
                                          ),
                                        ),
                                      ),
                                      const Divider(thickness: 0.1, color: Colors.black),
                                      ElevatedButton(
                                          style: ButtonStyle(
                                              backgroundColor: MaterialStatePropertyAll(kThemeApp),
                                              shape: MaterialStatePropertyAll(
                                                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)))),
                                          onPressed: () {
                                            Navigator.pop(context);
                                          },
                                          child: Text(translation(context).submit))
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Positioned(
                          // right: 31,
                          // top: 152,
                          // child: GestureDetector(
                          //     child: SvgPicture.asset(
                          //       'assets/icon/close.svg',
                          //       width: 24,
                          //       height: 24,
                          //       color: Colors.red,
                          //     ),
                          //     onTap: () {
                          //       Navigator.pop(context);
                          //     }))
                        ]);
                      },
                      context: context,
                    );
                  }),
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

  void initDateChat() {
    final format = DateFormat('dd/MM/yyyy');
    if (selectDate == '') {
      selectDate = "${format.format(DateTime.now())}-${format.format(DateTime.now())}";
    }
  }

  String convertTag(String key) {
    switch (key) {
      case "MiCXM":
        return '#1629a4';
      case "Midesk":
        return '#ca146f';
      case "Sản phẩm công nghệ":
        return '#2d6034';
      case "Support":
        return '#b3d7d7';
      default:
        return '#b3d7d7';
    }
  }

  Widget _buildBody(BuildContext ctt) {
    List<String> tabData = [
      translation(ctt).inbox,
      translation(ctt).comment,
      'Live Chat',
      translation(ctt).solved,
    ];
    var size = SizeExtension.maxWidth;
    ;
    print('size chat $size');
    return BlocBuilder<ChatCubit, ChatState>(builder: (context, state) {
      print('STATE ${state.status}');
      if (state.status == StateStatus.loading) {
        return LoadingShimmer.loadingShimmer(type: TypeLoading.chat);
      }

      if (state.status == StateStatus.loaded) {
        return Stack(children: [
          Stack(
            children: [
              Container(
                color: Colors.white,
                child: Column(
                  children: [
                    Material(
                        color: Colors.grey[200],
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
                              for (var item in tabData)
                                Container(
                                    alignment: Alignment.center,
                                    height: 40,
                                    // width: 60,
                                    child: Text(item, style: const TextStyle(fontSize: 12.0))) //size < 375.0 ? 10.0 : 12.0
                            ],
                            controller: _tabbarController)),
                    Expanded(
                      child: (state.chats.isEmpty)
                          ? EmptyData()
                          : TabBarView(
                              physics: const NeverScrollableScrollPhysics(),
                              controller: _tabbarController,
                              children: [
                                ScreenInbox(
                                    newChats: state.chatsNew,
                                    countNewChat: state.countNewChat,
                                    scrollController: widget.scrollController!),
                                ScreenComment(scrollController: widget.scrollController!),
                                ScreenLiveChat(scrollController: widget.scrollController!),
                                ScreenSolved(scrollController: widget.scrollController!),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
              if (state.status == StateStatus.loadingShadow) loadingWidget(title: "Loading")
            ],
          ),
          if (state.status == StateStatus.handleByStatusCode || state.status == StateStatus.noInternet)
            Visibility(
                visible: state.isVisibi,
                child: Container(
                    color: Colors.black26.withOpacity(0.2),
                    child: CupertinoAlertDialog(
                        title: Text(FunctionCommon.getAlert(state.mess)),
                        actions: [
                          TextButton(onPressed: () => {_cubit.dismissDialog()}, child: const Text("OK"))
                        ],
                        content: Center(
                            child: Text(TranslateError.changeLanguageError(state.mess),
                                style: TextStyleCustom.dynamicLightTextStyle(
                                    // fontStyle: FontStyle.italic,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w300))))))
        ]);
      }
      if (state.status == StateStatus.failure) {
        return Center(
            child: Text(
          state.mess,
          style: TextStyleCustom.dynamicLightTextStyle(fontStyle: FontStyle.italic, fontSize: 13, fontWeight: FontWeight.w300),
        ));
      }
      return Stack(children: [
        Stack(
          children: [
            Container(
              color: Colors.white,
              child: Column(
                children: [
                  Material(
                      color: Colors.grey[200],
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
                            for (var item in tabData)
                              Container(
                                  alignment: Alignment.center,
                                  height: 40,
                                  child: Text(item, style: const TextStyle(fontSize: 12.0)))
                          ],
                          controller: _tabbarController)),
                  Expanded(
                    child: (state.chats.isEmpty)
                        ? EmptyData()
                        : TabBarView(
                            physics: const NeverScrollableScrollPhysics(),
                            controller: _tabbarController,
                            children: [
                              ScreenInbox(
                                  newChats: state.chatsNew,
                                  countNewChat: state.countNewChat,
                                  scrollController: widget.scrollController!),
                              ScreenComment(scrollController: widget.scrollController!),
                              ScreenLiveChat(scrollController: widget.scrollController!),
                              ScreenSolved(scrollController: widget.scrollController!),
                            ],
                          ),
                  ),
                ],
              ),
            ),
            if (state.status == StateStatus.searchFailure)
              Container(
                color: Colors.black26.withOpacity(0.2),
                child: CupertinoAlertDialog(
                  actions: [
                    TextButton(
                        onPressed: () {
                          _cubit.dismissDialog();
                        },
                        child: const Text("OK"))
                  ],
                  title: Text(TranslateError.changeLanguageError(state.mess),
                      style: TextStyleCustom.dynamicLightTextStyle(
                        fontSize: 13,
                      )),
                ),
              ),
            if (state.status == StateStatus.loadingShadow) loadingWidget(title: "Loading")
          ],
        ),
        if (state.status == StateStatus.handleByStatusCode || state.status == StateStatus.noInternet)
          Visibility(
              visible: state.isVisibi,
              child: Container(
                  color: Colors.black26.withOpacity(0.2),
                  child: CupertinoAlertDialog(
                      title: Text(FunctionCommon.getAlert(state.mess)),
                      actions: [
                        TextButton(onPressed: () => {_cubit.dismissDialog()}, child: const Text("OK"))
                      ],
                      content: Center(
                          child: Text(TranslateError.changeLanguageError(state.mess),
                              style: TextStyleCustom.dynamicLightTextStyle(
                                  // fontStyle: FontStyle.italic,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w300))))))
      ]);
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
      decoration: const BoxDecoration(
          color: Colors.redAccent, shape: BoxShape.rectangle, borderRadius: BorderRadius.all(Radius.circular(12))),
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
