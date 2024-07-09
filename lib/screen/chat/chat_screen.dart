import 'dart:async';
import 'dart:developer';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:midesk/model/chat/paramsChat.dart';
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

  /// declare filter chat
  List<String> selectOptions = [];
  List<String> selectAssignee = [];
  List<String> selectChannels = [];
  List<String> selectFanpages = [];
  List<String> selectTags = [];
  String selectDate = '';
  String currentDate = '';
  String? startDate;
  String? endDate;

  DateTime? start;
  DateTime? end;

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
    _cubit.fetchParamsDynamic();
    _controller = TextEditingController();
    widget.scrollController?.addListener(setupScrollController);
    _tabbarController = TabController(length: 4, vsync: this, initialIndex: 0);
    // _tabbarController.addListener(addListenertabController);
  }

  void debouncing({required Function() function, int waitForMs = 1000}) {
    timer?.cancel();
    timer = Timer(Duration(milliseconds: waitForMs), function);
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
    //when open again tab inbox -> render data this tab
    _cubit.fetchChats(index: 0);
    super.dispose();
  }

  String translationTitleOption(String title) {
    switch (title) {
      case 'Trả lời':
        return translation(context).answer;
      case 'Chưa trả lời':
        return translation(context).yetAnswer;
      case 'Có số điện thoại':
        return translation(context).havePhoneNumber;
      case 'Đã xử lý':
        return translation(context).solved;
      case 'Chưa xử lý':
        return translation(context).yetProcess;
      default:
        return title;
    }
  }

  @override
  Widget build(BuildContext context) {
    initDateChat();
    final formatDateChat = DateFormat('dd/MM/yyyy');
    SizeExtension().init(context);
    return BlocBuilder<ChatCubit, ChatState>(builder: (context, state) {
      return Scaffold(
          appBar: AppBar(elevation: 0, title: appBarTitle, centerTitle: true, leadingWidth: 54, actions: <Widget>[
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
                    barrierDismissible: false,
                    builder: (context) {
                      return Stack(children: [
                        Dialog(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            child: DefaultTextStyle(
                                style: const TextStyle(fontSize: 12.0, color: Colors.white),
                                child: StatefulBuilder(
                                    builder: (BuildContext context, StateSetter setState) => Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                                          Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 15),
                                            child: Text(translation(context).filter,
                                                style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 16)),
                                          ),
                                          const Divider(thickness: 0.1, color: Colors.black),
                                          Flexible(
                                              child: SingleChildScrollView(
                                                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                                            for (var element in state.rowDialogFilter)
                                              Padding(
                                                padding: const EdgeInsets.all(4.0),
                                                child: ExpansionTile(
                                                    initiallyExpanded: element.subject == "Channels" ? true : false,
                                                    collapsedBackgroundColor: Colors.grey.shade100,
                                                    textColor: Colors.blue,
                                                    backgroundColor: Colors.grey.shade100,
                                                    title: Text(element.subject,
                                                        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
                                                    shape: const RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.all(Radius.circular(20))),
                                                    collapsedShape: const RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.all(Radius.circular(20))),
                                                    children: [
                                                      SizedBox(
                                                          height: element.itemFilter.length > 3 ? 300 : 130.0,
                                                          child: SingleChildScrollView(
                                                              child: Column(children: [
                                                            for (var key in element.itemFilter)
                                                              element.subject == 'Tags'
                                                                  ? InkWell(
                                                                      onTap: () {
                                                                        setState(() {
                                                                          key.checked = !key.checked;
                                                                          appendData(key, selectTags);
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
                                                                                  color: key.color!.HexToColor()),
                                                                              child: Text(key.title),
                                                                            ),
                                                                            Checkbox(
                                                                                value: key.checked,
                                                                                onChanged: (data) {
                                                                                  setState(() {
                                                                                    key.checked = data!;
                                                                                    appendData(key, selectTags);
                                                                                  });
                                                                                })
                                                                          ]),
                                                                    )
                                                                  : Padding(
                                                                      padding: const EdgeInsets.only(left: 20.0),
                                                                      child: CheckboxListTile(
                                                                          visualDensity: VisualDensity.compact,
                                                                          dense: true,
                                                                          title: Text(translationTitleOption(key.title),
                                                                              style: const TextStyle(fontSize: 12)),
                                                                          value: key.checked,
                                                                          onChanged: (value) {
                                                                            if (element.subject == "Fanpage") {
                                                                              appendData(key, selectFanpages);
                                                                            } else if (element.subject == "Options") {
                                                                              appendData(key, selectOptions, sendQuery: true);
                                                                            } else if (element.subject == "Assignee") {
                                                                              appendData(key, selectAssignee);
                                                                            } else if (element.subject == "Channels") {
                                                                              appendData(key, selectChannels, sendQuery: true);
                                                                            }
                                                                            setState(() {
                                                                              key.checked = value!;
                                                                            });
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
                                                        String formattedStartDate = formatTime();
                                                        print(formattedStartDate); // Output: 2024-06-26-2024-06-30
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
                                                        mainAxisAlignment: (initDateChat() != currentDate)
                                                            ? MainAxisAlignment.spaceBetween
                                                            : MainAxisAlignment.start,
                                                        children: [
                                                          const Text("Custom",
                                                              style: TextStyle(
                                                                  fontWeight: FontWeight.w500,
                                                                  fontSize: 14,
                                                                  color: Colors.black)),
                                                          Text("\t\t${selectDate.split('-').first} to ",
                                                              style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                                          Text(selectDate.split('-').last,
                                                              style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                                          if (initDateChat() != currentDate)
                                                            Material(
                                                              color: Colors.grey.shade100,
                                                              child: Container(
                                                                width: 25,
                                                                height: 25,
                                                                child: InkResponse(
                                                                  // radius: 20,
                                                                  onTap: () {
                                                                    setState(() {
                                                                      selectDate =
                                                                          "${formatDateChat.format(DateTime.now())}-${formatDateChat.format(DateTime.now())}";
                                                                      formatTime();
                                                                    });
                                                                  },
                                                                  child: const Icon(Icons.highlight_remove_sharp,
                                                                      color: Colors.grey, size: 18),
                                                                  // alignment: Alignment.center, padding: EdgeInsets.zero,
                                                                  // iconSize: 18, splashRadius: 30,
                                                                ),
                                                              ),
                                                            )
                                                        ])))
                                          ]))),
                                          const Divider(thickness: 0.1, color: Colors.black),
                                          Row(mainAxisSize: MainAxisSize.min, children: [
                                            ElevatedButton(
                                                style: ButtonStyle(
                                                    backgroundColor: const MaterialStatePropertyAll(kThemeApp),
                                                    shape: MaterialStatePropertyAll(
                                                        RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)))),
                                                onPressed: () {
                                                  _cubit.filterChat(
                                                      channels: selectChannels,
                                                      options: selectOptions,
                                                      assignee: selectAssignee,
                                                      fanpages: selectFanpages,
                                                      tags: selectTags,
                                                      endDate: endDate ?? "",
                                                      startDate: startDate ?? "");
                                                  Navigator.of(context).pop();
                                                },
                                                child: Text(translation(context).submit)),
                                            const SizedBox(width: 10),
                                            ElevatedButton(
                                                style: ButtonStyle(
                                                    backgroundColor: MaterialStatePropertyAll(Colors.grey.shade500),
                                                    shape: MaterialStatePropertyAll(
                                                        RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)))),
                                                onPressed: () {
                                                  setState(() {
                                                    selectChannels = [];
                                                    selectOptions = [];
                                                    selectAssignee = [];
                                                    selectFanpages = [];
                                                    selectTags = [];
                                                    endDate = "";
                                                    startDate = "";
                                                    selectDate =
                                                        "${formatDateChat.format(DateTime.now())}-${formatDateChat.format(DateTime.now())}";
                                                    formatTime();
                                                  });
                                                  _cubit.fetchParamsDynamic();
                                                  _cubit.clearQuery();

                                                  Navigator.of(context).pop('CANCEL');
                                                },
                                                child: Text(translation(context).cancel))
                                          ])
                                        ])))))
                      ]);
                    },
                    context: context,
                  ).then((value) {
                    if (value != null) {
                      if (value == 'CANCEL') {
                        // Xử lý khi người dùng chọn Cancel
                        _cubit.fetchChats(index: _cubit.state.pageIndex, isBackChat: true);
                      }
                    } else {
                      // Xử lý khi người dùng bấm ra ngoài hộp thoại
                      log('người dùng bấm ra ngoài hộp thoại');
                    }
                  });
                })
          ]),
          body: SafeArea(
              child: Stack(children: [
            Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: SafeArea(child: _buildBody(context)))])
          ])));
    });
  }

  String formatTime() {
    DateFormat inputFormat = DateFormat("dd/MM/yyyy");
    DateFormat outputFormat = DateFormat("yyyy-MM-dd");

    // Tách chuỗi thành hai phần ngày
    List<String> dates = selectDate.split('-');
    String startDateStr = dates[0];
    String endDateStr = dates[1];

    // Chuyển đổi từng ngày
    DateTime start = inputFormat.parse(startDateStr);
    DateTime end = inputFormat.parse(endDateStr);

    // Định dạng lại từng ngày
    String formattedStartDate = outputFormat.format(start);
    String formattedEndDate = outputFormat.format(end);

    // Kết hợp lại thành chuỗi khoảng thời gian
    startDate = formattedStartDate;
    endDate = formattedEndDate;
    return formattedStartDate;
  }

  void appendData(ItemFilter key, List<String> value, {bool? sendQuery}) {
    if (sendQuery != null) {
      if (value.contains(key.query)) {
        value.remove(key.query);
      } else {
        value.add(key.query ?? "");
      }
      print('sendQuery $value');
    } else {
      if (value.contains(key.id)) {
        value.remove(key.id);
      } else {
        value.add(key.id);
      }
      print('NO sendQuery,use id $value');
    }
  }

//format time
  String initDateChat() {
    final format = DateFormat('dd/MM/yyyy');
    if (selectDate == '') {
      selectDate = "${format.format(DateTime.now())}-${format.format(DateTime.now())}";
      currentDate = selectDate;
    }
    return selectDate;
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
                                  _cubit.fetchChats(index: 0);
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
              if (state.status == StateStatus.loadingShadow) LoadingWidget(title: translation(context).loading)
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
                                _cubit.fetchChats(index: 0);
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
            if (state.status == StateStatus.loadingShadow) LoadingWidget(title: translation(context).loading)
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
