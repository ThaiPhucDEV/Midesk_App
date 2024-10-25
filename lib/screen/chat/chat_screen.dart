import 'dart:async';
import 'dart:developer';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:midesk/bloc/chat_bloc/page/chat_page_cubit.dart';
import 'package:midesk/model/chat/paramsChat.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_ticket_detail.dart';
import 'package:midesk/utils/accessories/size/scale_size.dart';
import 'package:flutter/material.dart';
import 'package:midesk/utils/accessories/style/HexColor.dart';
import 'package:midesk/bloc/chat_bloc/chat_cubit.dart';
import 'package:midesk/bloc/chat_bloc/chat_state.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/screen/chat/views/widget/component/screenComment.dart';
import 'package:midesk/screen/chat/views/widget/component/screenInbox.dart';
import 'package:midesk/screen/chat/views/widget/component/screenLiveChat.dart';
import 'package:midesk/screen/chat/views/widget/component/screenSolved.dart';
import 'package:midesk/theme/image.dart';
import 'package:midesk/utils/components/snackCustom.dart';
import 'package:midesk/utils/custom_dropdown.dart';
import 'package:midesk/utils/preference_utils.dart';
import '../../utils/action/debounce.dart';
import '../../utils/components/item_loading.dart';
import '../../utils/components/text_customize.dart';
import '../../main.dart';
import '../../utils/action/dialogRangDate.dart';
import '../../utils/components/widgets/widget_emptydata.dart';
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
  bool extend = false;
  bool tokenExpired = false;
  bool rmIcons = false;
  Color colors = const Color.fromARGB(255, 223, 221, 221);
  late ChatCubit _cubit;
  String? receivedState;
  TextEditingController _searchController = TextEditingController();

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
  bool isShowDelete = false;

  Widget appBarTitle = Text(locateCurrent == 'vi' ? "Tin nhắn" : 'Message', style: const TextStyle(color: Colors.white));

  Icon actionIcon = const Icon(Icons.search, color: Colors.white);
  void setupScrollController() {
    if (mounted) {
      //widget.scrollController?.position.pixels == widget.scrollController?.position.maxScrollExtent
      if (widget.scrollController?.position.pixels == widget.scrollController?.position.maxScrollExtent) {
        if (!_cubit.loadMoreChat) _cubit.loadMoreChats();
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _cubit = context.read<ChatCubit>();
    // _cubit.deleteAll();
    PreferenceUtils.setBool('firstLoadMore', false);
    _cubit.fetchChats();
    _cubit.fetchParamsDynamic();
    _searchController = TextEditingController();
    widget.scrollController?.addListener(setupScrollController);
    _tabbarController = TabController(length: 2, vsync: this, initialIndex: 0);
    // _tabbarController.addListener(addListenertabController);
  }

  @override
  deactivate() {
    super.deactivate();
  }

//clear data when onTap Tabbar
  void _clearSearch() {
    setState(() {
      selectChannels = [];
      selectOptions = [];
      selectAssignee = [];
      selectFanpages = [];
      selectTags = [];
      endDate = "";
      startDate = "";
      selectDate = "${formatDateChat.format(DateTime.now())}-${formatDateChat.format(DateTime.now())}";
    });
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

// call fetch chat
  void _callFetch(PageChat page, {int? index}) {
    _cubit.fetchChats(pageChat: page, index: index ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    initDateChat();
    SizeExtension().init(context);
    return BlocConsumer<ChatCubit, ChatState>(listener: (context, state) {
      if (state.mess == 'TimeOutException') {
        // Navigator.pop(context);
      }
    }, builder: (context, state) {
      return Scaffold(
          appBar: AppBar(
              elevation: 0,
              // title: appBarTitle,
              centerTitle: true,
              title: Column(children: [
                SizedBox(
                    width: 200,
                    child: (state.status == StateStatus.loaded || state.status == StateStatus.loadingShadow)
                        ? Row(children: [
                            Expanded(
                                child: CustomDropDown(
                                    colorBorder: Colors.white,
                                    height: 40,
                                    isExpanded: true,
                                    customize: true,
                                    items: listChannel,
                                    data: selectChannel,
                                    hint: "All Chat",
                                    onSelected: (p0) {
                                      setState(() => selectChannel = p0);
                                      log('page selected $selectChannel');
                                      switch (selectChannel) {
                                        case 'All Chat':
                                          _callFetch(PageChat.allChat);
                                        case 'Facebook':
                                          _callFetch(PageChat.facebook);
                                        case 'LiveChat':
                                          _callFetch(PageChat.liveChat);
                                        case 'Zalo':
                                          _callFetch(PageChat.zaloChat);
                                        case 'Solved':
                                          _callFetch(PageChat.solvedChat);
                                        default:
                                          _callFetch(PageChat.allChat);
                                      }
                                      // _cubit.changeIndex(index);
                                      _clearSearch();
                                      _cubit.clearQuery(setEnableFilter: true);
                                    }))
                          ])
                        : const SizedBox())
              ]),
              actions: <Widget>[
                if (state.status == StateStatus.loaded || state.status == StateStatus.loadingShadow)
                  Stack(children: [
                    IconButton(
                        icon: const Icon(Icons.filter_alt),
                        onPressed: () {
                          _handleFilter(state, formatDateChat, context);
                        }),
                    if (state.alertFilter) const Positioned(top: 12.0, right: 12.0, child: Badge())
                  ])
              ]),
          body: SafeArea(
              child: Stack(children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: SafeArea(child: _buildBody(context)))])
          ])));
    });
  }

  final formatDateChat = DateFormat('dd/MM/yyyy');
  bool _getStateFilter() {
    List<dynamic> listState = [
      selectChannels.isEmpty,
      selectAssignee.isEmpty,
      selectFanpages.isEmpty,
      selectTags.isEmpty,
      selectOptions.isEmpty,
      selectDate == "${formatDateChat.format(DateTime.now())}-${formatDateChat.format(DateTime.now())}"
    ];
    var dd = listState.every((element) => element == true) ? false : true;
    log('listState $listState ');
    return dd;
  }

  String? selectChannel;
  List<String> listChannel = ['All Chat', 'Facebook', 'Zalo', 'LiveChat', 'Solved'];

  // handle translation name
  _translationFilter(String input) {
    log('input name $input');
    switch (input) {
      case 'Channels' || "Kênh":
        return translation(context).channel;
      case 'Options' || "Trạng thái":
        return translation(context).options;
      case 'Assignee' || "Chỉ định xử lý":
        return translation(context).assignee;
      case 'Fanpage' || "Trang":
        return translation(context).fanpage;
      default:
        return input;
    }
  }

  Future _handleFilter(ChatState state, DateFormat formatDateChat, BuildContext context) async {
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
                              child: Text(translation(context).filter, style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 16)),
                            ),
                            const Divider(thickness: 0.1, color: Colors.black),
                            Flexible(
                                child: SingleChildScrollView(
                                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                              _buildSearch(context, setState),
                              const SizedBox(height: 5),
                              for (var element in state.rowDialogFilter)
                                Padding(
                                    padding: const EdgeInsets.all(4.0),
                                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                                      Expanded(
                                        child: ExpansionTile(
                                            initiallyExpanded: element.subject == "Channels" ? true : false,
                                            collapsedBackgroundColor: (element.itemFilter.any((element) => element.checked == true))
                                                ? Colors.blue.shade50
                                                : Colors.grey.shade100,
                                            textColor: Colors.blue,
                                            backgroundColor: Colors.grey.shade100,
                                            title: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(_translationFilter(element.subject),
                                                    style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
                                                const SizedBox(width: 10),
                                                if (element.itemFilter.any((element) => element.checked == true)) const Badge(),
                                              ],
                                            ),
                                            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
                                            collapsedShape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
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
                                                                  _appendData(key, selectTags);
                                                                });
                                                              },
                                                              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                                                Container(
                                                                  margin: const EdgeInsets.only(left: 20),
                                                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                                                                  decoration: BoxDecoration(
                                                                      borderRadius: BorderRadius.circular(12), color: key.color!.HexToColor()),
                                                                  child: Text(key.title),
                                                                ),
                                                                Checkbox(
                                                                    value: key.checked,
                                                                    onChanged: (data) {
                                                                      setState(() {
                                                                        key.checked = data!;
                                                                        _appendData(key, selectTags);
                                                                      });
                                                                    })
                                                              ]),
                                                            )
                                                          : Padding(
                                                              padding: const EdgeInsets.only(left: 20.0),
                                                              child: CheckboxListTile(
                                                                  visualDensity: VisualDensity.compact,
                                                                  dense: true,
                                                                  title:
                                                                      Text(translationTitleOption(key.title), style: const TextStyle(fontSize: 12)),
                                                                  value: key.checked,
                                                                  onChanged: (value) {
                                                                    if (element.subject == "Fanpage") {
                                                                      _appendData(key, selectFanpages);
                                                                    } else if (element.subject == "Options") {
                                                                      _appendData(key, selectOptions, sendQuery: true);
                                                                    } else if (element.subject == "Assignee") {
                                                                      _appendData(key, selectAssignee);
                                                                    } else if (element.subject == "Channels") {
                                                                      _appendData(key, selectChannels, sendQuery: true);
                                                                    }
                                                                    setState(() {
                                                                      key.checked = value!;
                                                                    });
                                                                  }))
                                                  ])))
                                            ]),
                                      ),
                                      if (element.itemFilter.any((element) => element.checked == true))
                                        Padding(
                                            padding: const EdgeInsets.only(top: 12.0, left: 10),
                                            child: InkWell(
                                                onTap: () {
                                                  for (var key in element.itemFilter) {
                                                    setState(() => key.checked = false);
                                                  }
                                                  switch (element.subject) {
                                                    case "Fanpage":
                                                      selectFanpages = [];
                                                    case "Options":
                                                      selectOptions = [];
                                                    case "Assignee":
                                                      selectAssignee = [];
                                                    case "Channels":
                                                      selectChannels = [];
                                                    case "Tags":
                                                      selectTags = [];
                                                  }
                                                },
                                                child: const Icon(
                                                  Icons.highlight_remove_sharp,
                                                  color: Colors.grey,
                                                ).animate().fadeIn(duration: 400.ms)))
                                    ])),
                              InkWell(
                                  onTap: () {
                                    final dialog = DialogRangeDate(
                                        end: end,
                                        start: start,
                                        selectedDate: selectDate,
                                        handle: (p0) {
                                          selectDate = p0;
                                          formatTime();
                                          log('picked date :end :: $endDate =====  start :: $startDate '); // Output: 2024-06-26-2024-06-30
                                        });
                                    dialog.showDialogRangePicker(context, setState);
                                  },
                                  child: Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: Colors.grey.shade100),
                                      padding: const EdgeInsets.all(20),
                                      alignment: Alignment.centerLeft,
                                      child: Row(
                                          mainAxisAlignment:
                                              (initDateChat() != currentDate) ? MainAxisAlignment.spaceBetween : MainAxisAlignment.start,
                                          children: [
                                            Text(translation(context).custom,
                                                style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14, color: Colors.black)),
                                            Text("\t\t${selectDate.split('-').first} to ", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                            Text(selectDate.split('-').last, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                            if (initDateChat() != currentDate)
                                              Material(
                                                color: Colors.grey.shade100,
                                                child: SizedBox(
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
                                                    child: const Icon(Icons.highlight_remove_sharp, color: Colors.grey, size: 18),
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
                                      shape: MaterialStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)))),
                                  onPressed: () async {
                                    Navigator.of(context).pop();
                                    _cubit.updateAlertFilter(_getStateFilter());
                                    await _cubit.filterChat(
                                        channels: selectChannels,
                                        options: selectOptions,
                                        search: _searchController.text,
                                        assignee: selectAssignee,
                                        fanpages: selectFanpages,
                                        tags: selectTags,
                                        endDate: endDate ?? "",
                                        startDate: startDate ?? "");
                                    setState(() => selectChannel = listChannel.first);
                                  },
                                  child: Text(translation(context).submit)),
                              const SizedBox(width: 10),
                              ElevatedButton(
                                  style: ButtonStyle(
                                      backgroundColor: MaterialStatePropertyAll(Colors.grey.shade500),
                                      shape: MaterialStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)))),
                                  onPressed: () {
                                    // clearSearch();
                                    // // _cubit.fetchParamsDynamic();
                                    // _cubit.clearQuery();
                                    log('channell $selectChannels');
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
          log('xử lý khi người dùng chọn Cancel');
          _cubit.updateAlertFilter(_getStateFilter());
          // _cubit.fetchChats(index: state.pageIndex, isBackChat: true);
        }
      } else {
        // Xử lý khi người dùng bấm ra ngoài hộp thoại
        log('người dùng bấm ra ngoài hộp thoại');
      }
    });
  }

  Widget _buildSearch(BuildContext context, dynamic setState) {
    return Container(
        margin: const EdgeInsets.symmetric(horizontal: 10.0),
        child: TextFormField(
            onChanged: (value) {
              if (value.isNotEmpty) setState(() => isShowDelete = _searchController.text.isNotEmpty);
            },
            controller: _searchController,
            decoration: InputDecoration(
                enabledBorder:
                    const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14)), borderSide: BorderSide(color: Colors.grey)),
                suffixIcon: isShowDelete
                    ? IconButton(
                        icon: const Icon(Icons.highlight_remove_sharp, color: Colors.black),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => isShowDelete = !isShowDelete);
                        })
                    : null,
                isDense: true,
                hintText: translation(context).searchByName,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14.0), borderSide: const BorderSide(color: Colors.grey)),
                filled: true,
                hintStyle: TextStyle(color: Colors.grey[800], fontSize: 14.0),
                fillColor: Colors.white70)));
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

  void _appendData(ItemFilter key, List<String> value, {bool? sendQuery}) {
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
    //translation title tabbar
    List<String> tabData = [translation(ctt).inbox, translation(ctt).comment];

    return BlocBuilder<ChatCubit, ChatState>(builder: (context, state) {
      print('STATE hanlde :: ${state.status} ==> messs : ${state.mess}');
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
                    if (state.pageChat == PageChat.facebook)
                      Material(
                          color: Colors.grey[200],
                          child: TabBar(
                              onTap: (index) {
                                switch (index) {
                                  case 0:
                                    _cubit.fetchChats(index: 0, pageChat: PageChat.facebook);
                                  case 1:
                                    _cubit.fetchChats(index: 1, pageChat: PageChat.facebook);
                                }
                              },
                              indicatorColor: state.enableFilter ? Colors.grey.withOpacity(0) : kThemeApp,
                              labelColor: Colors.black,
                              tabs: <Widget>[
                                for (var item in tabData)
                                  Container(
                                      alignment: Alignment.center,
                                      height: 40,
                                      child: Text(item, style: const TextStyle(fontSize: 12.0))) //size < 375.0 ? 10.0 : 12.0
                              ],
                              controller: _tabbarController)),
                    Expanded(
                      child: (state.chats.isEmpty)
                          ? EmptyData()
                          : ScreenInbox(
                              newChats: state.chatsNew,
                              countNewChat: state.countNewChat,
                              scrollController: widget.scrollController!,
                              onRefresh: () {
                                _clearSearch();
                                _cubit.clearQuery(setEnableFilter: true);
                              }),
                      // ScreenComment(scrollController: widget.scrollController!),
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
                  // Material(
                  //     color: Colors.grey[200],
                  //     child: TabBar(
                  //         onTap: (index) {
                  //           switch (index) {
                  //             // case 0:
                  //             //   _cubit.fetchChats(index: 0, pageChat: state.pageChat);
                  //             // case 1:
                  //             //   _cubit.fetchChats(index: 1, pageChat: state.pageChat);
                  //             // case 2:
                  //             //   _cubit.fetchChats(index: 2, pageChat: state.pageChat);
                  //             // case 3:
                  //             //   _cubit.fetchChats(index: 3, pageChat: state.pageChat);
                  //           }
                  //           // _cubit.changeIndex(index);
                  //         },
                  //         indicatorColor: kThemeApp,
                  //         labelColor: Colors.black,
                  //         tabs: <Widget>[
                  //           for (var item in tabData)
                  //             Container(alignment: Alignment.center, height: 40, child: Text(item, style: const TextStyle(fontSize: 12.0)))
                  //         ],
                  //         controller: _tabbarController)),
                  Expanded(
                    child: (state.chats.isEmpty)
                        ? EmptyData()
                        : ScreenInbox(
                            newChats: state.chatsNew, countNewChat: state.countNewChat, scrollController: widget.scrollController!, onRefresh: () {}),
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
}
