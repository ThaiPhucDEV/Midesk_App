import 'dart:developer';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:html_editor_enhanced/html_editor.dart';
import 'package:midesk/bloc/sip/cubit.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_order/ticket_order_cubit.dart';
import 'package:midesk/core/sip_observe.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_new_ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_ticket_screen.dart';
import 'package:midesk/service/libs/dart_sip/mifone_sdk.dart';
import 'package:midesk/utils/components/snackCustom.dart';
import 'package:midesk/model/home/ticket/ticket/ticket_model.dart';
import 'package:midesk/screen/chat/call/callscreen.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_faq.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_order_ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_qa.dart';
import 'package:midesk/utils/accessories/size/scale_size.dart';
import 'package:midesk/utils/show_hide_info.dart';
import 'package:path/path.dart' as p;
import 'package:simple_ripple_animation/simple_ripple_animation.dart';
import '../../../../../service/libs/auths/authorize.dart';
import '../../../../../utils/components/item_loading.dart';
import '../../../../../service/libs/src_action_sheets/bottom_sheet_action.dart';
import '../../../../../service/libs/src_action_sheets/bottom_sheet_alert.dart';
import '../../../../../service/libs/src_action_sheets/cancel_action.dart';
import '../../../../../utils/components/widgets/nested_category_dialog.dart';
import '../export/export_ticket_detail.dart';
import '../item_ticket/item_imagemore.dart';

class ScreenTicketDetail extends StatefulWidget {
  ScreenTicketDetail({Key? key, required this.id, this.title = ''})
      : super(key: key);
  int id;
  String title;
  @override
  State<ScreenTicketDetail> createState() => _ScreenTicketDetailState();
}

class _ScreenTicketDetailState extends State<ScreenTicketDetail> {
  late TicketDetailCubit _cubit;
  var editRequesterController = TextEditingController();
  final txtWriteReplyController = TextEditingController();
  final txtWriteReplyExpandController = TextEditingController();
  final textSearchAssigneeController = TextEditingController();
  final txtSearchCategory = TextEditingController();
  final txtSewPhoneController = TextEditingController();
  //declare variable

  List<dynamic>? dataImages;
  FocusNode focusNode = FocusNode();
  bool expandText = false;
  List<XFile>? imageFileList = [];
  final ImagePicker imagePicker = ImagePicker();
  Object? selectedRadioStatus;
  XFile? provider;
  bool isPdf = false;
  bool visibility = true;
  Object? selectedRadioPriority;
  final key = GlobalKey<ScaffoldState>();
  final ScrollController verticalScroll = ScrollController();
  final List<String> items = [
    AppString.textPublicReply,
    AppString.textInternalReply
  ];
  String dropdownValue = AppString.textInternalReply;
  dynamic index;
  bool isHiddenReply = false;
  bool isHiddenItem = false;
  String? selectedValue;
  var action = actionChangeStatus();
  List<String> itemsRequester = [AppString.textRequester];
  final status = ["New", "Open", "Pending", "Solved"];
  List<Color> colorPriority = [
    kUrgentPriority,
    kHighPriority,
    kNormalPriority,
    kLowPriority
  ];
  final priority = [1, 2, 3, 4];
  List<Color> colorStatus = [
    kNewStatus,
    kOpenStatus,
    kPendingStatus,
    kSolvedStatus
  ];
  final formKey = GlobalKey<FormState>();
  final _formKey2 = GlobalKey<FormState>();
  final HtmlEditorController controller = HtmlEditorController();
  bool checkboxContent = true;
  bool checkboxEvent = true;
  String valueCboContent = '';
  String valueCboEvent = '';
  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    super.didChangeDependencies();
  }

  @override
  void initState() {
    super.initState();
    editRequesterController = TextEditingController();
    _cubit = context.read<TicketDetailCubit>();
    //get detail
    fetchInfoTicket();
    listenConnect();

    CallingPageState.isOpenTicket = true;
    print('isopen ticket ${CallingPageState.isOpenTicket}');
    // _cubit.initSocketChat();
    // _cubit.initSIPUser();
  }

  fetchInfoTicket() async {
    _cubit.fetchTicket(id: "${widget.id}", refresh: true);
    if (MyApp.network == NetworkStatus.connect) {
      // _cubit.getMacros();
      _cubit.fetchRequester();
      _cubit.fetchListEvent("${widget.id}");
      _cubit.fetchParentChild(widget.id);
    }
    locator.get<UserLocator>().setRemoveRestore = RemoveRestore.normal;
    locator.get<UserLocator>().getRemoveRestore;
    //_cubit.fetchTicket(id: "7558");
    _cubit.changeStateIsShowOption(false);
    focusNode.addListener(() {
      // debugPrint("Focus: ${focusNode.hasFocus.toString()}");
      if (!focusNode.hasFocus) {
        _cubit.changeStateIsShowOption(true);
      }
    });
    _cubit.initSocketTicket(widget.id);
    _cubit.initAddView();
  }

  void listenConnect() async {
    InternetConnectionChecker().onStatusChange.listen(
      (InternetConnectionStatus status) {
        switch (status) {
          case InternetConnectionStatus.connected:
            print('có internet');
            setState(() => MyApp.network = NetworkStatus.connect);
            _cubit.notifyChangeNetwork();
            break;
          case InternetConnectionStatus.disconnected:
            print('không có internet');
            setState(() => MyApp.network = NetworkStatus.disconnect);
            break;
        }
      },
    );
  }

  Widget buildAppBar({required String title, required Widget body}) {
    return Scaffold(
        appBar: AppBar(
            elevation: 0,
            leading: IconButton(
                icon: const Icon(Icons.keyboard_backspace_rounded),
                onPressed: () {
                  Navigator.pop(context);
                }),
            title: Text(title, style: const TextStyle(fontSize: 14.0)),
            centerTitle: true),
        body: body);
  }

  String getDateTime(String data) {
    String newData = '';
    String aa = data.substring(0, 3);
    String ab = '';
    ab = DateMonthLanguage.getTitle(aa);
    newData = data.replaceAll(aa, ab);
    // newData  ;
    return newData;
  }

  final _numberOnlyRegex = RegExp(r'^[0-9]+$');
  bool containsNonNumeric(String text) {
    return !_numberOnlyRegex.hasMatch(text);
  }

  void initFirstItemMerge(TicketDetailState state) {
    if (state.checkItemMergeFirst == false) {
      for (var item in state.tickets.data.toList()) {
        if (item.id == widget.id) {}
        _cubit.alertSelectMerge(true);
        _cubit.refreshChangeFistItemMerge(data: true);
      }
    }
  }

  bool checkDelete = false;
  //state.ticket.getTicketCategory.childrenLevel1
  Widget buildSuccess({bool callState = false}) {
    print('callstate :: $callState');
    return BlocConsumer<TicketDetailCubit, TicketDetailState>(
        listener: (context, state) {
      if (state.ticketStatus == StatusDetail.reconnect) {
        Navigator.of(context).popUntil((route) => route.isFirst);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(translation(context).hasNetwork),
            behavior: SnackBarBehavior.floating,
            backgroundColor: kThemeApp));
      }
      if (state.ticketStatus == StatusDetail.createFailed) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(FunctionCommon.getAlert(state.mess)),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.red));
      }
      if (state.ticketStatus == StatusDetail.createSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(FunctionCommon.getAlert(state.mess)),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.green));
      }
    }, builder: (context, state) {
      log("state current call :: ${SipCubit.currentCallState}");
      List<String> data = [];
      if (MyApp.network != NetworkStatus.connect) {
        String name = state.ticket.getTicketCategory.childrenLevel1.name;
        var splitName = name.split(',');
        data = splitName;
      }
      return Stack(children: [
        PopScope(
          canPop: SipCubit.lengthPhone <= 4 ? true : !callState,
          child: Scaffold(
              resizeToAvoidBottomInset: true,
              backgroundColor: kWhiteColor,
              appBar: AppBar(
                elevation: 0,
                backgroundColor: kAppBar,
                leading: IconButton(
                    icon: const Icon(Icons.keyboard_backspace_rounded),
                    onPressed: () {
                      if (SipCubit.lengthPhone <= 4) {
                        Navigator.of(context).pop();
                      } else {
                        if (SipCubit.getStateCall()) {
                          warningNavigator(context);
                        } else {
                          state.isSend
                              ? FunctionCommon().dialogChangeData()
                              : Navigator.of(context).pop();
                        }
                      }
                    }),
                title: _buildAppbar(context),
              ),
              key: key,
              body: RefreshIndicator(
                onRefresh: () async {
                  handelRefresh();
                },
                child: Column(
                    // padding: EdgeInsets.zero,
                    children: [
                      Expanded(
                          child: Stack(children: [
                        Container(
                            color: kWhiteColor,
                            child: ListView(
                                primary: true,
                                shrinkWrap: true,
                                keyboardDismissBehavior:
                                    ScrollViewKeyboardDismissBehavior.onDrag,
                                children: [
                                  Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                            decoration: const BoxDecoration(
                                                color: kF4F4F4),
                                            child: Column(children: [
                                              Row(
                                                children: [
                                                  Container(
                                                      width: MediaQuery.of(
                                                              context)
                                                          .size
                                                          .width,
                                                      padding:
                                                          const EdgeInsets.only(
                                                              left: 3,
                                                              right: 0,
                                                              top: 10.0),
                                                      child: Form(
                                                          key: formKey,
                                                          child: TextFormField(
                                                              key: UniqueKey(),
                                                              onTap: checkDelete
                                                                  ? () {
                                                                      if (enableEdit()) {
                                                                        dialogSubject(
                                                                            context,
                                                                            state);
                                                                      }
                                                                      // _cubit.changeStateCheckValue(valueNew: true);
                                                                    }
                                                                  : null,
                                                              maxLines: 3,
                                                              minLines: 1,
                                                              validator:
                                                                  (value) {
                                                                if (value ==
                                                                        null ||
                                                                    value
                                                                        .isEmpty) {
                                                                  _cubit
                                                                      .isSend();
                                                                  return 'Please enter title';
                                                                }
                                                                return null;
                                                              },
                                                              initialValue: ShowHideInfo
                                                                  .maskPhoneNumber(
                                                                      state.ticket
                                                                          .title),
                                                              readOnly: true,
                                                              decoration:
                                                                  InputDecoration(
                                                                      border: InputBorder
                                                                          .none,
                                                                      suffixIcon:
                                                                          Row(
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.center,
                                                                        mainAxisSize:
                                                                            MainAxisSize.min,
                                                                        children: [
                                                                          if (state
                                                                              .changeSubject)
                                                                            iconChanged(),
                                                                          const Icon(
                                                                              Icons.edit,
                                                                              size: 15,
                                                                              color: k9E9E9E),
                                                                        ],
                                                                      ),
                                                                      fillColor:
                                                                          kF4F4F4,
                                                                      filled:
                                                                          true),
                                                              style: const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w900,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                  fontSize:
                                                                      15.0,
                                                                  color:
                                                                      kBlackColor)))),
                                                ],
                                              ),
                                              buildContent(state, context, data)
                                            ])),
                                        if (state
                                            .ticket.getTicketsDetail.isNotEmpty)
                                          Visibility(
                                            visible: !state.isVisible,
                                            child: Container(
                                                color: kWhiteColor,
                                                padding: const EdgeInsets.only(
                                                    left: 15.0,
                                                    right: 15.0,
                                                    top: 22.0),
                                                child: ItemComment(
                                                  date: state
                                                      .ticket
                                                      .getTicketsDetail
                                                      .first
                                                      .dateCreate,
                                                  private: state
                                                      .ticket
                                                      .getTicketsDetail
                                                      .first
                                                      .private,
                                                  image: state
                                                              .ticket
                                                              .getTicketsDetail
                                                              .first
                                                              .getTicketCreator !=
                                                          null
                                                      ? state
                                                          .ticket
                                                          .getTicketsDetail
                                                          .first
                                                          .getTicketCreator
                                                          .path
                                                      : "",
                                                  name: state
                                                      .ticket
                                                      .getTicketsDetail
                                                      .first
                                                      .getTicketCreator
                                                      .fullname
                                                      .toString(),
                                                  file: state
                                                      .ticket
                                                      .getTicketsDetail
                                                      .first
                                                      .attaments,
                                                  title: state
                                                      .ticket
                                                      .getTicketsDetail
                                                      .first
                                                      .content
                                                      .toString(),
                                                  audio: state
                                                      .ticket
                                                      .getTicketsDetail
                                                      .first
                                                      .audio,
                                                  tag_content: state
                                                      .ticket
                                                      .getTicketsDetail
                                                      .first
                                                      .tag_content,
                                                )),
                                          ),
                                        state.ticket.getTicketsDetail.length > 2
                                            ? Container(
                                                color: kWhiteColor,
                                                padding: EdgeInsets.symmetric(
                                                  vertical: 0.5,
                                                  horizontal:
                                                      MediaQuery.of(context)
                                                              .size
                                                              .width *
                                                          0.1,
                                                ),
                                                child: Visibility(
                                                    visible: !state.isVisible,
                                                    child: InkWell(
                                                        onTap: () async {
                                                          // setState(() {
                                                          //   isVisible = !isVisible;
                                                          // });
                                                          await _cubit
                                                              .openCollapse(
                                                                  payload: !state
                                                                      .isVisible);
                                                        },
                                                        child: Stack(
                                                            alignment:
                                                                AlignmentDirectional
                                                                    .centerStart,
                                                            children: [
                                                              Container(
                                                                  decoration:
                                                                      BoxDecoration(
                                                                color:
                                                                    kWhiteColor,
                                                                border: Border.all(
                                                                    color: const Color
                                                                        .fromARGB(
                                                                        255,
                                                                        168,
                                                                        168,
                                                                        168)),
                                                              )),
                                                              Container(
                                                                  padding: const EdgeInsets
                                                                      .only(
                                                                      left:
                                                                          10.0,
                                                                      bottom:
                                                                          5.0,
                                                                      top: 5.0),
                                                                  child: CircleAvatar(
                                                                      radius:
                                                                          16.0,
                                                                      backgroundColor:
                                                                          kD9D9D9,
                                                                      child: Text(
                                                                          '${state.ticket.getTicketsDetail.length - 2}',
                                                                          style: const TextStyle(
                                                                              fontSize: 13.0,
                                                                              color: Colors.black))))
                                                            ]))))
                                            : Container(
                                                color: kWhiteColor,
                                                height: 15.0,
                                              ),
                                        if (state
                                            .ticket.getTicketsDetail.isNotEmpty)
                                          Visibility(
                                              visible: state.isVisible,
                                              child: Container(
                                                  color: kWhiteColor,
                                                  padding:
                                                      const EdgeInsets.only(
                                                          left: 4.0,
                                                          right: 4.0,
                                                          top: 10.0,
                                                          bottom: 12.0),
                                                  child: ListView.builder(
                                                    //reverse: true,
                                                    shrinkWrap: true,
                                                    physics:
                                                        const NeverScrollableScrollPhysics(),
                                                    itemBuilder:
                                                        (context, index) {
                                                      var item = state.ticket
                                                              .getTicketsDetail[
                                                          index];
                                                      return Container(
                                                          padding:
                                                              const EdgeInsets.only(
                                                                  top: 10.0,
                                                                  left: 10.0,
                                                                  right: 10.0),
                                                          child: ItemComment(
                                                              date: item
                                                                  .dateCreate,
                                                              private:
                                                                  item.private,
                                                              name: item
                                                                  .getTicketCreator
                                                                  .fullname
                                                                  .toString(),
                                                              title: item.content
                                                                  .toString(),
                                                              image: item.getTicketCreator !=
                                                                      const GetTicketsCreator
                                                                          .empty()
                                                                  ? item
                                                                      .getTicketCreator
                                                                      .path
                                                                      .toString()
                                                                  : "",
                                                              file: item
                                                                  .attaments,
                                                              audio: item.audio,
                                                              tag_content:
                                                                  item.tag_content));
                                                    },
                                                    itemCount: state
                                                        .ticket
                                                        .getTicketsDetail
                                                        .length,
                                                  ))),
                                        if (state
                                            .ticket.getTicketsDetail.isNotEmpty)
                                          Visibility(
                                              visible: !state.isVisible,
                                              child: Container(
                                                color: kWhiteColor,
                                                padding: const EdgeInsets.only(
                                                    left: 15.0,
                                                    right: 15.0,
                                                    bottom: 20.0),
                                                child: state.ticket.getTicketsDetail.length == 1
                                                    ? Container()
                                                    : ItemComment(
                                                        date: state
                                                            .ticket
                                                            .getTicketsDetail
                                                            .last
                                                            .dateCreate,
                                                        private: state
                                                            .ticket
                                                            .getTicketsDetail
                                                            .last
                                                            .private,
                                                        image: state.ticket.getTicketsDetail.last.getTicketCreator != null
                                                            ? state
                                                                .ticket
                                                                .getTicketsDetail
                                                                .last
                                                                .getTicketCreator
                                                                .path
                                                                .toString()
                                                            : "",
                                                        name: state
                                                            .ticket
                                                            .getTicketsDetail
                                                            .last
                                                            .getTicketCreator
                                                            .fullname
                                                            .toString(),
                                                        file: state
                                                            .ticket
                                                            .getTicketsDetail
                                                            .last
                                                            .attaments,
                                                        title: state
                                                            .ticket
                                                            .getTicketsDetail
                                                            .last
                                                            .content
                                                            .toString(),
                                                        audio: state.ticket.getTicketsDetail.last.audio,
                                                        tag_content: state.ticket.getTicketsDetail.last.tag_content),
                                              ))
                                      ])
                                ])),
                        if (state.isVisible &&
                            state.ticket.getTicketsDetail.length > 2)
                          Positioned(
                              bottom: 0.1,
                              right: 0.1,
                              child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    GestureDetector(
                                        onTap: () async {
                                          print(
                                              'data visible ${state.isVisible}');
                                          await _cubit.openCollapse(
                                              payload: !state.isVisible);
                                        },
                                        child: Container(
                                            padding: const EdgeInsets.only(
                                                bottom: 8.0, right: 12.0),
                                            child: Row(
                                              children: [
                                                // Text(translation(context).collapse, style: const TextStyle(fontWeight: FontWeight.bold)),
                                                RotationTransition(
                                                  turns:
                                                      const AlwaysStoppedAnimation(
                                                          135 / 360),
                                                  child: CircleAvatar(
                                                    backgroundColor: kThemeApp
                                                        .withOpacity(0.77),
                                                    child: const Icon(
                                                      FontAwesomeIcons
                                                          .downLeftAndUpRightToCenter,
                                                      size: 18.0,
                                                    ),
                                                  ),
                                                )
                                                //     .animate(
                                                //   effects: [FadeEffect(duration: 1000.milliseconds)],
                                                // )
                                              ],
                                            )))
                                  ]))
                      ])),
                      buildBottom()
                    ]),
              )),
        ),
        if (state.ticketStatus == StatusDetail.loadingImage)
          LoadingWidget(title: translation(context).loading),
        if (state.checkLoad == true)
          Container(
              color: Colors.black.withOpacity(.5),
              child: Center(
                  child: AlertDialog(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.0)),
                      title: Text(translation(context).updateTicket),
                      actions: [
                        TextButton(
                            child: Text(translation(context).cancel),
                            onPressed: () {
                              _cubit.closeAlert();
                            }),
                        TextButton(
                            child: Text(translation(context).update),
                            onPressed: () => [
                                  _cubit.actionAlertUpdate("${widget.id}"),
                                  _cubit.closeAlert(),
                                  _cubit.fetchListEvent('${widget.id}')
                                ])
                      ],
                      content: SizedBox(
                          child: Text(
                              translation(context).alertTitleUpdateTicket))))),
        if (state.ticketStatus == StatusDetail.noInternet)
          Container(
            color: Colors.black26.withOpacity(0.2),
            child: CupertinoAlertDialog(
              title: Text(FunctionCommon.getAlert(state.mess)),
              actions: [
                TextButton(
                    onPressed: () {
                      if (state.mess == 'noInternet') {
                        Navigator.pop(context);
                      } else {
                        _cubit.fetchTicket(
                            id: widget.id.toString(), refresh: true);
                        _cubit.resetChangeState();
                      }
                    },
                    child: const Text("OK"))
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
          )
      ]);
    });
  }

  //show notify call
  void warningNavigator(BuildContext context) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    MySnackBar.showSnackBar(context,
        title: translation(context).endCalltoSwitch, color: kredAccent);
  }

  Padding buildContent(
      TicketDetailState state, BuildContext context, List<String> data) {
    return Padding(
        padding: const EdgeInsets.only(left: 15.0, right: 0.0),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            // ignore: prefer_const_literals_to_create_immutables
            children: [
              Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      GestureDetector(
                          onTap: checkDelete
                              ? () {
                                  if (SipCubit.getStateCall()) {
                                    warningNavigator(context);
                                    return;
                                  }
                                  List<bool> listChange = [
                                    state.changeRequester,
                                    state.changeCategory,
                                    state.changePriority,
                                    state.changeStatus,
                                    state.changeSubject,
                                    state.changeAssign,
                                  ];
                                  bool isChange = listChange.contains(true);
                                  isChange
                                      ? showDialog(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                                shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12)),
                                                content: const Text(
                                                    "Bạn đang cập nhật Ticket,Bạn sẽ huỷ các thay đổi nếu chọn OK"),
                                                title: const Text(
                                                    "Chuyển màn hình"),
                                                actions: [
                                                  TextButton(
                                                      onPressed: () {
                                                        Navigator.pop(context);
                                                      },
                                                      child:
                                                          const Text("Cancel")),
                                                  TextButton(
                                                      onPressed: () {
                                                        Navigator.pop(context);
                                                        ArgInforContact data =
                                                            ArgInforContact(
                                                                contactType: state
                                                                    .ticket
                                                                    .requesterType,
                                                                id: state.ticket
                                                                    .requester,
                                                                tContact:
                                                                    TypeContact
                                                                        .fromMain);
                                                        Navigator.pushNamed(
                                                                context,
                                                                RoutePaths
                                                                    .screen_inforContact,
                                                                arguments: data)
                                                            .whenComplete(() {
                                                          _cubit.fetchTicket(
                                                              refresh: false,
                                                              id: widget.id
                                                                  .toString());
                                                          _cubit.isSend(
                                                              reset: true);
                                                        });
                                                      },
                                                      child: const Text("OK"))
                                                ],
                                              ))
                                      : Navigator.pushNamed(context,
                                              RoutePaths.screen_inforContact,
                                              arguments: ArgInforContact(
                                                  contactType: state
                                                      .ticket.requesterType,
                                                  id: state.ticket.requester,
                                                  tContact:
                                                      TypeContact.fromMain))
                                          .whenComplete(() {
                                          // _cubit.fetchTicket(refresh: false, id: widget.id.toString());
                                          // _cubit.resetChangeState();
                                        });
                                  ;
                                }
                              : null,
                          child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 260),
                              child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisSize: MainAxisSize.min,
                                        // crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Flexible(
                                              child: Text(
                                                  '${translation(context).by} ',
                                                  style: const TextStyle(
                                                      color: k9E9E9E,
                                                      fontSize: 14))),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 4.0),
                                            child: Container(
                                                width: 14.0,
                                                height: 14.0,
                                                margin: const EdgeInsets.only(
                                                    right: 4.0),
                                                decoration: const BoxDecoration(
                                                  color: Colors.white,
                                                  shape: BoxShape.circle,
                                                ),
                                                child: FunctionCommon()
                                                    .iconChannel(
                                                        state.ticket.channel)),
                                          ),
                                          Expanded(
                                              flex: 6,
                                              child: Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Flexible(
                                                    child: Text(
                                                        ShowHideInfo
                                                            .maskPhoneNumber(
                                                                state
                                                                    .ticket
                                                                    .requesterInfo
                                                                    .fullname),
                                                        maxLines: 2,
                                                        style: TextStyle(
                                                            color: kThemeApp,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            fontSize:
                                                                textMedium)),
                                                  ),
                                                  if (state.changeRequester)
                                                    Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .only(
                                                                left: 4.0),
                                                        child: iconChanged())
                                                ],
                                              )),
                                          const SizedBox(width: 5.0),
                                        ]),
                                    Container(height: 2.0),
                                    Text(
                                        DateCommon.formatTime(
                                            state.ticket.datecreate),
                                        // Text(getDateTime(DateCommon.formatTime(state.ticket.datecreate)),
                                        style: TextStyle(
                                            fontSize: textTime, color: k9E9E9E))
                                  ])))
                    ]),
                    Padding(
                      padding: const EdgeInsets.only(right: 16.0),
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              onTap: checkDelete
                                  ? () async {
                                      if (SipCubit.instance.helper.registered) {
                                        if (state.ticket.requesterInfo.phone
                                            .isEmpty) {
                                          // ignore: use_build_context_synchronously
                                          showDialog(
                                              builder: (context) {
                                                txtSewPhoneController.text = '';
                                                return Dialog(
                                                    shape: const RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.all(
                                                                Radius.circular(
                                                                    10.0))),
                                                    child: Container(
                                                        padding:
                                                            const EdgeInsets
                                                                .fromLTRB(
                                                                25, 20, 25, 10),
                                                        child: Form(
                                                            key: _formKey2,
                                                            child: Column(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .min,
                                                                children: [
                                                                  Text(
                                                                      translation(
                                                                              context)
                                                                          .addPhoneNumber,
                                                                      style: TextStyleCustom.dynamicBoldTextStyle(
                                                                          fontSize:
                                                                              16)),
                                                                  const SizedBox(
                                                                      height:
                                                                          20),
                                                                  TextFormField(
                                                                    keyboardType:
                                                                        TextInputType
                                                                            .number,
                                                                    validator:
                                                                        (value) {
                                                                      if (value!
                                                                              .isEmpty ||
                                                                          value ==
                                                                              '') {
                                                                        return translation(context)
                                                                            .alertEmpty;
                                                                      }
                                                                      bool
                                                                          hasNonNumeric =
                                                                          containsNonNumeric(
                                                                              value);
                                                                      if (hasNonNumeric ==
                                                                          true) {
                                                                        return translation(context)
                                                                            .alertContainCharacter;
                                                                      } else if (value.length <
                                                                              8 ||
                                                                          value.length >
                                                                              15) {
                                                                        return translation(context)
                                                                            .alertlengthPhone;
                                                                      }
                                                                    },
                                                                    controller:
                                                                        txtSewPhoneController,
                                                                    decoration:
                                                                        InputDecoration(
                                                                      isDense:
                                                                          true,
                                                                      label: Text(
                                                                          translation(context)
                                                                              .phone),
                                                                      border: const OutlineInputBorder(
                                                                          borderRadius:
                                                                              BorderRadius.all(Radius.circular(15))),
                                                                    ),
                                                                  ),
                                                                  Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .end,
                                                                      children: [
                                                                        TextButton(
                                                                            child:
                                                                                Text(translation(context).submit),
                                                                            onPressed: () {
                                                                              if (_formKey2.currentState!.validate()) {
                                                                                _cubit.createPhoneContact(txtSewPhoneController.text, state.ticket.requester).then((value) {
                                                                                  // _cubit.changeStatePhone(txtSewPhoneController.text);
                                                                                  Navigator.pop(context);
                                                                                  // ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Create phone successfully'), behavior: SnackBarBehavior.floating, backgroundColor: Colors.green));
                                                                                });
                                                                                // Navigator.pop(context);
                                                                                // Navigator.pop(context);
                                                                              }
                                                                            }),
                                                                        TextButton(
                                                                            child:
                                                                                Text(translation(context).cancel),
                                                                            onPressed: () {
                                                                              Navigator.pop(context);
                                                                            })
                                                                      ])
                                                                ]))));
                                              },
                                              context: context);
                                        } else {
                                          if (SipCubit.getStateCall()) {
                                            warningNavigator(context);
                                            return;
                                          }
                                          var item = state.ticket.requesterInfo;
                                          customSnackBar(context, item.phone,
                                              item.fullname);
                                        }
                                      } else {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(SnackBar(
                                                content: Text(translation(
                                                        context)
                                                    .checkCallRegisterFailed),
                                                behavior:
                                                    SnackBarBehavior.floating,
                                                backgroundColor: Colors.red));
                                      }
                                    }
                                  : null,
                              child: state.ticket.requesterInfo.phone.isEmpty &&
                                      state.ticket.requesterType == 'agent'
                                  ? const SizedBox()
                                  : Container(
                                      decoration: BoxDecoration(
                                          color: state.ticket.requesterInfo
                                                  .phone.isNotEmpty
                                              ? Colors.green
                                              : Colors.grey,
                                          borderRadius: const BorderRadius.all(
                                              Radius.circular(25.0))),
                                      width: 20,
                                      height: 20,
                                      child: const Icon(Icons.call,
                                          color: Colors.white, size: 12.0)),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 20.0),
                              child: InkWell(
                                  // alignment: Alignment.topCenter,
                                  onTap: (checkDelete)
                                      ? () async {
                                          if (enableEdit()) {
                                            editRequesterController.clear();
                                            var data2 = DialogAssignee();
                                            data2.buildActionRequest(
                                                state: state,
                                                context: context,
                                                title: translation(context)
                                                    .requester,
                                                textController2:
                                                    editRequesterController);
                                          }
                                        }
                                      : null,
                                  // alignment: Alignment.topCenter,

                                  child: Container(
                                      padding: const EdgeInsets.all(4),
                                      alignment: Alignment.topCenter,
                                      child: const Icon(Icons.edit,
                                          color: k9E9E9E, size: 15))),
                            )
                          ]),
                    )
                  ]),
              const SizedBox(height: 10.0),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text("${translation(context).assignee}*",
                    style: const TextStyle(fontSize: 13, color: k9E9E9E)),
                const SizedBox(height: 4.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    state.ticket.getTicketAssign.fullname.isNotEmpty
                        ? GestureDetector(
                            onTap: checkDelete
                                ? () {
                                    if (enableEdit()) {
                                      DialogAssignee().dialogAssigneeDetail(
                                          idTicket: widget.id.toString(),
                                          context: context,
                                          state: state,
                                          editingController:
                                              textSearchAssigneeController);
                                    }
                                  }
                                : null,
                            child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                      padding:
                                          const EdgeInsets.only(right: 6.0),
                                      height: 32,
                                      child: InputChip(
                                          deleteIconColor: kWhiteColor,
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(5)),
                                          labelPadding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 3),
                                          label: Text(
                                            state.ticket.getTicketAssign
                                                .fullname,
                                            style: TextStyle(
                                                color: kGreyTextColor,
                                                fontSize: textSmall),
                                          ),
                                          onDeleted: checkDelete
                                              ? () {
                                                  if (enableEdit()) {
                                                    DialogAssignee()
                                                        .dialogAssigneeDetail(
                                                            state: state,
                                                            idTicket: widget.id
                                                                .toString(),
                                                            context: context,
                                                            editingController:
                                                                textSearchAssigneeController);
                                                  }
                                                }
                                              : () {})),
                                  if (state.changeAssign) iconChanged()
                                ]))
                        : SizedBox(
                            height: 32,
                            child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: kBlueColor),
                                onPressed: () {
                                  DialogAssignee().dialogAssigneeDetail(
                                      idTicket: widget.id.toString(),
                                      state: state,
                                      context: context,
                                      editingController:
                                          textSearchAssigneeController);
                                },
                                child:
                                    const Text("+ ${AppString.textAssign}"))),
                    // Padding(
                    //   padding: const EdgeInsets.only(right: 12.0),
                    //   child: TextButton(
                    //     style: ElevatedButton.styleFrom(primary: Colors.grey.shade300),
                    //     onPressed: () {},
                    //     child: const Text(
                    //       "+ Follow",
                    //       style: TextStyle(color: Colors.blue),
                    //     ),
                    //   ),
                    // ),
                  ],
                )
              ]),
              const SizedBox(height: 14.0),
              InkWell(
                onTap: checkDelete
                    ? () async {
                        if (enableEdit()) {
                          if (state.selectedCategories.isNotEmpty) {
                            _cubit.removeSelectedCategories();
                          }
                          handleOneTapCategory(state);
                        }
                      }
                    : null,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${translation(context).category}*',
                                style: const TextStyle(
                                    color: k9E9E9E, fontSize: 13.0)),
                            if (state.changeCategory) iconChanged()
                          ],
                        ),
                        MyApp.network != NetworkStatus.connect
                            ? data.contains("[]")
                                ? const Text('-')
                                : Text(FunctionCommon.textCategory(data))
                            : SizedBox(
                                width: SizeScreen.maxWidth * 0.8,
                                child: Text(
                                    FunctionCommon.textCategory([
                                      if (state.selectedCategories.isNotEmpty)
                                        for (var category
                                            in state.selectedCategories)
                                          category
                                      else ...[
                                        if (state.ticket.getTicketCategory
                                                .childrenLevel1.name ==
                                            '')
                                          '-',
                                        if (state.ticket.getTicketCategory
                                            .childrenLevel1.name.isNotEmpty)
                                          state.ticket.getTicketCategory
                                              .childrenLevel1.name,
                                        if (state.ticket.getTicketCategory
                                            .childrenLevel2.name.isNotEmpty)
                                          state.ticket.getTicketCategory
                                              .childrenLevel2.name,
                                        if (state.ticket.getTicketCategory
                                            .childrenLevel3.name.isNotEmpty)
                                          state.ticket.getTicketCategory
                                              .childrenLevel3.name
                                      ]
                                    ]),
                                    style: const TextStyle(fontSize: 14.0),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2),
                              ),
                      ],
                    ),
                    Container(
                        width: 45,
                        height: 40,
                        child: const Icon(Icons.edit, color: k9E9E9E, size: 15))
                  ],
                ),
              ),
              const SizedBox(height: 14.0),
              Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    InkWell(
                        onTap: checkDelete
                            ? () {
                                if (state.originalTicket.status != 'Closed') {
                                  if (enableEdit()) {
                                    List<String> newSt = handleStatus(state);

                                    action.showDialogStatusPriority(
                                        context,
                                        translation(context).status,
                                        ActionPriorityChange(
                                          ticket: state.ticket,
                                          status: newSt,
                                          color: colorStatus,
                                        ));
                                  }
                                }
                              }
                            : null,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            inputChip(state,
                                title: translation(context).status,
                                color: changeColorStatus(
                                    state.ticket.status.toString()),
                                label: ItemStatusDetail(
                                    selectedRadioStatus: state.ticket.status),
                                icon: const SizedBox()),
                            if (state.changeStatus) iconChanged()
                          ],
                        )),
                    InkWell(
                        onTap: checkDelete
                            ? () {
                                if (enableEdit()) {
                                  action.showDialogStatusPriority(
                                      context,
                                      translation(context).priority,
                                      ActionPriorityChange(
                                          ticket: state.ticket,
                                          color: colorPriority));
                                }
                              }
                            : null,
                        child: Row(
                          children: [
                            inputChip(state,
                                title: translation(context).priority,
                                color: changeColorPriority(
                                    state.ticket.priority.toString()),
                                label: ItemPriority(
                                    selectedRadioPriority:
                                        state.ticket.priority.toString()),
                                icon: state.ticket.priority == 0 ||
                                        state.ticket.priority == -1
                                    ? const Icon(Icons.add_circle_outline,
                                        size: 15.0, color: kBlueColor)
                                    : const SizedBox()),
                            if (state.changePriority) iconChanged()
                          ],
                        )),
                    InkWell(
                        child: Padding(
                            padding:
                                const EdgeInsets.fromLTRB(4.0, 4.0, 14.0, 4.0),
                            child: Text(translation(context).seemore,
                                style: TextStyle(
                                    color: Colors.blue,
                                    fontSize: textSeemore,
                                    fontWeight: FontWeight.w500))),
                        onTap: () {
                          if (state.isSend) {
                            FunctionCommon().dialogChangeData(
                                navigatorSeemore: true,
                                onTap: () {
                                  Navigator.pop(context);
                                  handleClearAllState(state);
                                  txtWriteReplyController.clear();
                                });
                            return;
                          } else {
                            ArgSeemore argument = ArgSeemore(
                                id: widget.id.toString(),
                                checkPer: Authorize().IsEdit('timeline'),
                                label: state.ticket.getTicketLabel.name,
                                is_isdelete: state.ticket.isDeleted,
                                tag: state.ticket.tags);
                            Navigator.pushNamed(
                                    context, RoutePaths.screen_ticketSeemore,
                                    arguments: argument)
                                .then((data) {
                              data as List;
                              //update by my self = false
                              TicketDetailCubit.updateByMySelf = false;
                              if (data.contains(true)) {
                                _cubit.fetchTicket(id: widget.id.toString());
                                // _cubit.isSend(reset: true);
                                // clearMacros(state);
                                handleClearAllState(state);
                              }
                              print(
                                  'state tag ${state.changeTag} ${TicketDetailCubit.updateByMySelf}');
                            });
                          }
                        })
                  ]),
              const SizedBox(height: 10)
            ]));
  }

  void handleClearAllState(TicketDetailState state) {
    _cubit.resetMacros(reset: true);
    _cubit.clearSelectCategories();
    _cubit.resetSend();
    _cubit.removeFiles(clear: true);
    _cubit.removeImage(clear: true);
    _cubit.resetChangeState();
    focusNode.unfocus();
    clearMacros(state);
    _cubit.resetReply(reset: true);
  }

  // append status Closed when ticket is closed
  List<String> handleStatus(TicketDetailState state) {
    List<String> newSt = ["New", "Open", "Pending", "Solved"];
    if (state.originalTicket.status == 'Solved') {
      status.removeWhere((element) => element == 'Solved');
      newSt = status;
      // status.add('Closed');
      if (!newSt.contains('Closed')) {
        newSt.add('Closed');
      }
      setState(() => [status, newSt]);
    }
    return newSt;
  }

// clear Macros
  void clearMacros(TicketDetailState state) async {
    _cubit.resetMacros();
    // controller.disable();
    await _cubit.clearHtml().then((value) {
      if (state.dataMic.action.type == 'public_reply_template') {
        txtWriteReplyController.text = "";
        _cubit.resetReply(reset: false);
      }
      setState(() => isSelected = null);
    });
    // _cubit.resetChangeState();
  }

  Widget iconChanged() => Container(
      width: 6.0,
      height: 6.0,
      decoration: BoxDecoration(
          color: Colors.redAccent, borderRadius: BorderRadius.circular(10)));

//lock refresh
  void handelRefresh() {
    fetchInfoTicket();
    _cubit.getCategorysCubit(idParent: 0);
    _cubit.isSend(reset: true);
  }

  _buildAppbar(BuildContext context) {
    return BlocBuilder<TicketDetailCubit, TicketDetailState>(
        bloc: _cubit,
        builder: (context, state) {
          return SizedBox(
              height: MediaQuery.of(context).size.height * 0.07,
              child: Row(
                  // key: UniqubuildappbareKey(),
                  children: [
                    Expanded(
                        flex: 7,
                        child: Row(children: [
                          Text(state.ticket.ticketId,
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: textMedium)),
                          for (var i in state.ticket.types)
                            Padding(
                                child: FunctionCommon().buildItem(i),
                                padding: const EdgeInsets.only(left: 5.0))
                        ])),
                    if (state.isView == true)
                      Expanded(
                          flex: 2,
                          child: GestureDetector(
                            child: const RippleAnimation(
                                color: Colors.redAccent,
                                repeat: true,
                                ripplesCount: 2,
                                minRadius: 13.0,
                                child: Icon(Icons.remove_red_eye_sharp)),
                            onTap: () {
                              showDialog(
                                  context: context,
                                  builder: (context) {
                                    return BlocProvider.value(
                                      value: _cubit,
                                      child: BlocBuilder<TicketDetailCubit,
                                          TicketDetailState>(
                                        builder: (context, state) {
                                          return CupertinoAlertDialog(
                                              title: const Text(
                                                  'List of people watching'),
                                              actions: [
                                                SizedBox(
                                                  child: TextButton(
                                                      onPressed: () {
                                                        Navigator.pop(context);
                                                      },
                                                      child: const Text('OK')),
                                                )
                                              ],
                                              content: SizedBox(
                                                  height: 50.0,
                                                  width: 200.0,
                                                  child: ListView(
                                                    children: [
                                                      for (var i
                                                          in state.dataIsView)
                                                        Text(i)
                                                    ],
                                                  )));
                                        },
                                      ),
                                    );
                                  });
                            },
                          )).animate(effects: [
                        FadeEffect(duration: 1.5.seconds)
                        // ScaleEffect(begin: Offset.zero,end:Offset(1,1),),
                      ]),
                    Expanded(
                        flex: 2,
                        child: Stack(children: [
                          IconButton(
                              padding: EdgeInsets.zero,
                              // alignment: Alignment.centerRight,
                              onPressed: () {
                                if (formKey.currentState!.validate()) {
                                  if (state.isSend == true) {
                                    handleSubmit(state);
                                  }
                                }
                              },
                              icon: SvgPicture.asset(AppString.sendIcon,
                                  height: 22.0,
                                  width: 22.0,
                                  color: kWhiteColor)),
                          if (_cubit.countChanges() != 0)
                            if (state.isSend == true)
                              Positioned(
                                  top: 10.0,
                                  left: 18.0,
                                  child: Container(
                                      decoration: BoxDecoration(
                                          color: Colors.red,
                                          borderRadius:
                                              BorderRadius.circular(10.0)),
                                      height: 13.0,
                                      width: 13.0,
                                      child: Text(
                                        "${_cubit.countChanges()}",
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(fontSize: 10),
                                      )))
                        ])),
                    Expanded(
                        flex: 1,
                        child: BlocProvider.value(
                            value: _cubit, child: _popupMenu(context)))
                  ]));
        });
  }

  //widget dialog subject
  dialogSubject(BuildContext context, TicketDetailState state) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
              backgroundColor: kF4F4F4,
              shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12))),
              insetPadding: const EdgeInsets.only(
                  top: 10, bottom: 10, left: 10, right: 10),
              title: Text(translation(context).subject),
              content: TextFormField(
                onChanged: (value) {
                  if (value.isEmpty) {
                    _cubit.changeUpdate(isUpdateTitle: false);
                    _cubit.isSend();
                  } else {
                    print("valuee dialogSubject-------");
                    _cubit.isSend();
                    _cubit.changeUpdate(isUpdateTitle: true);
                    _cubit.changeTitle(value, change: true);
                  }
                },
                autofocus: true,
                maxLines: 4,
                initialValue: state.ticket.title,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  fillColor: kWhiteColor,
                  filled: true,
                ),
                // onTap: () {
                //   _onSearchChanged(state, edittitleController.text);
                // },
              ),
              actions: [
                Padding(
                    padding: const EdgeInsets.only(bottom: 15, right: 25),
                    child: GestureDetector(
                        onTap: () {
                          // if (state.originalTicket.title != state.ticket.title) {
                          //   // _cubit.isSend( );
                          //   _cubit.changeTitle(state.originalTicket.title);
                          //   Navigator.pop(context);
                          //
                          //   return;
                          // }
                          _cubit.changeTitle(state.originalTicket.title);
                          _cubit.isSend();
                          Navigator.pop(context);
                          return;
                        },
                        child: Text(translation(context).cancel,
                            style: TextStyle(
                                color: kBlueColor,
                                fontWeight: FontWeight.bold,
                                fontSize: textSmall)))),
                Padding(
                    padding: const EdgeInsets.only(right: 25, bottom: 15),
                    child: GestureDetector(
                        onTap: () {
                          _cubit.countChanges();
                          // _onSearchChanged(state, edittitleController.text);
                          // _cubit.updateTicketCubit2(
                          //     data: edittitleController.text, id: state.ticket.id);
                          Navigator.pop(context);
                        },
                        child: Text(translation(context).submit,
                            style: TextStyle(
                                color: kBlueColor,
                                fontWeight: FontWeight.bold,
                                fontSize: textSmall))))
              ]);
        });
  }

//check permission edit
  enableEdit() => Authorize().IsEdit('timeline');
//check permission delete
  checkPerDelete() => Authorize().IsDelete('timeline');

  bool callAPI = false;
  void handleOneTapCategory(TicketDetailState state) async {
    if (callAPI == false) {
      try {
        callAPI = true;
        List<NestedCategoryItem> list = await _cubit.getCategorysCubit();
        List<NestedCategoryItem> nestedMenuItems = list;
        // ignore: use_build_context_synchronously
        if (mounted) {
          showDialog(
              context: context,
              builder: (context) {
                return BlocProvider.value(
                    value: _cubit,
                    child: NestedCategoryPage(
                      menuItems: nestedMenuItems,
                      state: state,
                    ));
              });
        }
      } catch (e) {
        print(e.toString());
      } finally {
        callAPI = false;
      }
    }
  }

  _popupMenu(BuildContext context) {
    return BlocBuilder<TicketDetailCubit, TicketDetailState>(
        bloc: _cubit,
        builder: (context, state) {
          return PopupMenuButton<int>(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0)),
              itemBuilder: (context) => [
                    if (state.ticket.isDeleted == 0 &&
                        checkPerDelete() &&
                        (!SipCubit.getStateCall()))
                      PopupMenuItem(
                          height: 40,
                          onTap: () {
                            // Navigator.pop(context);
                            Future(() => showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return CupertinoAlertDialog(
                                      title: Row(children: [
                                        const Icon(FontAwesomeIcons.trash,
                                            color: Colors.red, size: 14.0),
                                        const SizedBox(width: 4.0),
                                        Text(translation(context)
                                            .alertDeleteTicket)
                                      ]),
                                      content: SingleChildScrollView(
                                          child: ListBody(children: [
                                        Padding(
                                            padding:
                                                const EdgeInsets.only(top: 4.0),
                                            child: Text(translation(context)
                                                .alertTitleDeleteTicket))
                                      ])),
                                      actions: [
                                        TextButton(
                                            child: Text(
                                                translation(context).delete,
                                                style: const TextStyle(
                                                    color: Colors.black)),
                                            onPressed: () async {
                                              Navigator.pop(context);
                                              await _cubit.removeTicket(
                                                  id: state.ticket.id);
                                            }),
                                        TextButton(
                                            child: Text(
                                                translation(context).cancel,
                                                style: const TextStyle(
                                                    color: Colors.black)),
                                            onPressed: () =>
                                                Navigator.pop(context))
                                      ]);
                                }));
                          },
                          value: 1,
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            const Icon(FontAwesomeIcons.trash,
                                color: Colors.red, size: 14.0),
                            const SizedBox(width: 8.0),
                            Text(translation(context).delete,
                                style: const TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14.0))
                          ])),
                    if (state.ticket.isDeleted != 1)
                      PopupMenuItem(
                          height: 40,
                          onTap: () {
                            Future(() {
                              return showGeneralDialog<List<int>>(
                                  context: context,
                                  barrierDismissible: true,
                                  barrierLabel:
                                      MaterialLocalizations.of(context)
                                          .modalBarrierDismissLabel,
                                  barrierColor: Colors.black45,
                                  transitionDuration:
                                      const Duration(milliseconds: 200),
                                  pageBuilder: (BuildContext buildContext,
                                      Animation animation,
                                      Animation secondaryAnimation) {
                                    _cubit.resetMerge();
                                    return BlocProvider.value(
                                        value: _cubit,
                                        child: buildMerge(
                                          id: widget.id.toString(),
                                        ));
                                  }).then((value) {
                                onResetMerge();
                                _cubit.refreshChangeFistItemMerge(data: true);
                                _cubit.fetchRequester();
                                _cubit.searchMergeTicket(reset: true);
                              });
                            });
                          },
                          value: 2,
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Image.asset('assets/images/merge.png',
                                width: 14.0, height: 14.0),
                            const SizedBox(width: 8.0),
                            Text(translation(context).merge,
                                style: const TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14.0))
                          ])),
                    if (state.ticket.isDeleted != 1)
                      PopupMenuItem(
                          height: 40,
                          value: 3,
                          onTap: () {
                            Future(() {
                              return showGeneralDialog<List<int>>(
                                  context: context,
                                  barrierDismissible: true,
                                  barrierLabel:
                                      MaterialLocalizations.of(context)
                                          .modalBarrierDismissLabel,
                                  barrierColor: Colors.black45,
                                  transitionDuration:
                                      const Duration(milliseconds: 200),
                                  pageBuilder: (BuildContext buildContext,
                                      Animation animation,
                                      Animation secondaryAnimation) {
                                    return BlocProvider.value(
                                        value: _cubit,
                                        child: buildLink(
                                          id: widget.id.toString(),
                                        ));
                                  }).then((value) {
                                // _cubit.fetchTicket(refresh: false, id: widget.id.toString());
                                print("reload");
                              });
                              // BlocProvider.value(
                              //     value: _cubit, child: _buildActionMerge(context));
                            });
                          },
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            const Icon(FontAwesomeIcons.link,
                                size: 14, color: kBlackColor),
                            const SizedBox(width: 8.0),
                            Text(translation(context).link,
                                style: const TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14.0))
                          ])),
                    if (state.ticket.isDeleted == 1)
                      PopupMenuItem(
                          height: 40,
                          onTap: () async {
                            Future(() => showDialog(
                                context: context,
                                builder: (BuildContext contextt) {
                                  return CupertinoAlertDialog(
                                      // shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                                      title: Text(
                                          translation(context).restoreTicket),
                                      content: Text(translation(context)
                                          .titleRestoreTicket),
                                      actions: [
                                        TextButton(
                                            child: const Text('OK',
                                                style: TextStyle(
                                                    color: Colors.black)),
                                            onPressed: () async {
                                              Navigator.pop(context);
                                              await _cubit
                                                  .restoreTicket(
                                                      state.ticket.id)
                                                  .whenComplete(() {
                                                _cubit.onRestoreTicket();
                                              });
                                            }),
                                        TextButton(
                                            child: const Text(
                                                AppString.textCancel,
                                                style: TextStyle(
                                                    color: Colors.black)),
                                            onPressed: () =>
                                                Navigator.pop(context))
                                      ]);
                                }));
                          },
                          value: 2,
                          child: Text(
                            translation(context).restore,
                            style: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w500,
                                fontSize: 14.0),
                          )),
                    if (state.ticket.isDeleted != 1)
                      PopupMenuItem(
                          height: 40,
                          onTap: () async {
                            print('isCHild ${state.ticket.isChild}');
                            return Future(() => showGeneralDialog(
                                context: context,
                                barrierDismissible: true,
                                barrierLabel: MaterialLocalizations.of(context)
                                    .modalBarrierDismissLabel,
                                barrierColor: Colors.black45,
                                transitionDuration:
                                    const Duration(milliseconds: 200),
                                pageBuilder: (BuildContext buildContext,
                                    Animation animation,
                                    Animation secondaryAnimation) {
                                  return BlocProvider.value(
                                      value: _cubit,
                                      child: ActionChild()
                                          .buildActionCon(context));
                                }));
                          },
                          value: 2,
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            SvgPicture.asset('assets/icon/share-icon.svg',
                                height: 14.0, width: 14.0),
                            const SizedBox(width: 8.0),
                            SizedBox(
                              width: 110.0,
                              child: Text(
                                  translation(context)
                                      .parentChildRelatitionShip,
                                  //create child tickets
                                  style: const TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 14.0)),
                            )
                          ])),
                    if (checkDelete)
                      PopupMenuItem(
                          height: 40,
                          onTap: () async {
                            print(
                                'getOwners fetchEventForm-----------------------------');
                            _cubit.fetchListEvent('${widget.id}');
                            _cubit.fetchEventForm();
                            // _cubit.eventAssignID =
                            //     state.ticket.getTicketAssign.id;
                            // _cubit.eventAssignTeamID = state.ticket.assignTeam;
                            final idAgent = _cubit.eventAssignID ??
                                state.ticket.getTicketAssign.id;

                            final idTeam = _cubit.eventAssignTeamID ??
                                state.ticket.assignTeam;
                            //  _cubit.getDeparment();
                            print(
                                "---------->${state.ticket.getTicketAssign.fullname} / idAgent:${idAgent} / idTeam${idTeam} ");
                            Future(() => showModalBottomSheet(
                                    isScrollControlled: true,
                                    shape: const RoundedRectangleBorder(
                                      borderRadius: BorderRadius.vertical(
                                          top: Radius.circular(20.0)),
                                    ),
                                    backgroundColor: Colors.white,
                                    context: context,
                                    builder: (context) => BlocProvider.value(
                                          value: _cubit,
                                          child: FractionallySizedBox(
                                            heightFactor: 0.90, //0.92
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 12,
                                                      horizontal: 20.0),
                                              child: ListEventTicket(
                                                assignAgent: idAgent,
                                                assignTeam: idTeam,
                                              ),
                                            ),
                                          ),
                                        )).whenComplete(() {
                                  _cubit.changeSelectEvent();
                                  _cubit.onOffModeCreateEvent(false);
                                }));
                          },
                          value: 4,
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            const Icon(FontAwesomeIcons.calendar,
                                color: Colors.black87, size: 14.0),
                            const SizedBox(width: 8.0),
                            SizedBox(
                              width: 100.0,
                              child: Text(
                                  '${translation(context).event} (${state.sumEvents})',
                                  //create child tickets
                                  style: const TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 14.0)),
                            )
                          ])),
                    if (kDebugMode)
                      if (checkDelete)
                        PopupMenuItem(
                            height: 40,
                            onTap: () async {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => BlocProvider(
                                        create: (context) => TicketOrderCubit(),
                                        child: const ScreenOrderTicket()),
                                  ));
                            },
                            value: 5,
                            child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(FontAwesomeIcons.bagShopping,
                                      color: Colors.black87, size: 14.0),
                                  SizedBox(width: 8.0),
                                  SizedBox(
                                    width: 100.0,
                                    child: Text('Order',
                                        //create child tickets
                                        style: TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.w500,
                                            fontSize: 14.0)),
                                  )
                                ])),
                    if (kDebugMode)
                      PopupMenuItem(
                          height: 40,
                          onTap: () async {
                            var scored = state.ticket.title.length % 2 == 0
                                ? true
                                : false;
                            Navigator.push(context, MaterialPageRoute(
                              builder: (context) {
                                return ScreenQA(scored: scored);
                              },
                            ));
                          },
                          value: 6,
                          child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(FontAwesomeIcons.squareCheck,
                                    color: Colors.black87, size: 14.0),
                                SizedBox(width: 8.0),
                                SizedBox(
                                  child: Text('QA',
                                      //create child tickets
                                      style: TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 14.0)),
                                )
                              ])),
                    if (kDebugMode)
                      PopupMenuItem(
                          height: 40,
                          onTap: () async {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        const ScreenFAQ())).then((value) {
                              if (value == null) return;
                              if (value.isNotEmpty) {
                                log('selected ::::FAQ::::  $value');
                                txtWriteReplyController.text = value;
                                _cubit.isSend(isSend: true);
                                _cubit.changeReply(true);
                                _cubit.changeUpdate(isComment: true);
                              }
                            });
                          },
                          value: 6,
                          child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(FontAwesomeIcons.circleQuestion,
                                    color: Colors.black87, size: 14.0),
                                SizedBox(width: 8.0),
                                SizedBox(
                                  child: Text('FAQ',
                                      //create child tickets
                                      style: TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 14.0)),
                                )
                              ])),
                  ],
              icon: const Icon(Icons.more_vert_rounded, color: kWhiteColor),
              offset: const Offset(40, 50.0));
        });
  }

  void onResetMerge() {
    _cubit.alertSelectMerge(false);
    _cubit.changeSizeTicketMerge(true);
  }

  Future loadingImage() async {
    SipCubit.instance.isOpenInFile = true;
    List<XFile>? dataImage = await ImagePicker.platform.getMultiImage(
      maxHeight: 800,
      maxWidth: 800,
      imageQuality: 70,
      // source: ImageSource.gallery
    );
    if (dataImage == null) {
      print('value patch');
      return;
    }
    _cubit.loadingImages(dataImage);
  }

  Future loadingFile(int id) async {
    List<XFile>? dataImage = await ImagePicker.platform.getMultiImage(
      maxHeight: 800,
      maxWidth: 800,
      imageQuality: 70,
      // source: ImageSource.gallery
    );
    if (dataImage == null) {
      print('value patch');
      return;
    }
    _cubit.loadingImages(dataImage);
    // return dataImage;
  }

  Future getImageFromCamera() async {
    try {
      SipCubit.instance.isOpenInFile = true;
      var image = await ImagePicker().pickImage(source: ImageSource.camera);
      if (image == null) return;
      await _cubit.loadingImageCamera(imagePatch: image ?? XFile(''));
    } on PlatformException catch (e) {
      print('object error');
    }
  }

  Future getFile() async {
    SipCubit.instance.isOpenInFile = true;
    FilePickerResult? rs = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['docx', 'pdf', 'xlsx', 'pptx', 'ppt']);

    var path = rs.toString();
    final extension = p.extension(path);
    isPdf = extension.contains('pdf');
    print('extension $extension');
    if (rs != null) {
      List<XFile> files = rs.paths.map((path) => XFile(path!)).toList();
      _cubit.loadingFile(files);
    }
  }

  @override
  void dispose() {
    // focusNode.removeListener(() {});
    super.dispose();
    _cubit.closeSocket();
    _cubit.disposeState(true);
    controller.clearFocus();
    // CallingPageState.isOpenTicket = false;
    TicketDetailCubit.isClick2Call = false;
    // SipCubit.isNewTicket = true;
  }

  inputChip(TicketDetailState state,
      {required color,
      required label,
      required icon,
      double? size = 0,
      required String title}) {
    return Column(
      children: [
        Text(title, style: const TextStyle(color: k9E9E9E, fontSize: 12.0)),
        const SizedBox(height: 3.0),
        Container(
            padding: EdgeInsets.symmetric(horizontal: size ?? 5),
            //height: 20,//
            decoration: BoxDecoration(
                color: kF4F4F4, borderRadius: BorderRadius.circular(15)),
            child: Row(children: [
              label,
              Padding(padding: const EdgeInsets.only(left: 2), child: icon)
            ]))
      ],
    );
  }

  String? isSelected;
  bool isLoadMacro = false;
  final GlobalKey _popupKey = GlobalKey();
  buildBottom() {
    return BlocBuilder<TicketDetailCubit, TicketDetailState>(
        builder: (context, state) {
      log('macros2 ${state.macros}');
      return Container(
          height: expandText && state.images.isNotEmpty ? 380 : null,
          color: kF4F4F4,
          child: SingleChildScrollView(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Material(
                      child: Container(
                          decoration: const BoxDecoration(
                              border: Border(
                                  top: BorderSide(color: kColorBorderLine))),
                          child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                offsetPopup(state.classify,
                                                    context, state),
                                                //expand reply
                                                Container(
                                                    width: 30.0,
                                                    height: 30.0,
                                                    padding:
                                                        const EdgeInsets.only(
                                                            left: 6.0,
                                                            bottom: 3.0),
                                                    child: InkResponse(
                                                        onTap: () {
                                                          if (checkDelete) {
                                                            setState(() =>
                                                                expandText =
                                                                    !expandText);
                                                            _cubit
                                                                .changeStateIsShowOption(
                                                                    true);
                                                          }
                                                        },
                                                        child:
                                                            const RotationTransition(
                                                          turns:
                                                              AlwaysStoppedAnimation(
                                                                  0 / 360),
                                                          child: Icon(
                                                              FontAwesomeIcons
                                                                  .upRightAndDownLeftFromCenter,
                                                              size: 15,
                                                              color:
                                                                  kBlueColor),
                                                        ))),
                                              ]),
                                          if (Authorize().IsAdd('macro'))
                                            (state.macros.isEmpty)
                                                ? GestureDetector(
                                                    child: SizedBox(
                                                      height: 48.0,
                                                      child: Row(
                                                        children: [
                                                          _buildTextMacros(
                                                              context),
                                                          const SizedBox(
                                                              width: 10),
                                                          const Icon(
                                                            Icons
                                                                .arrow_drop_down,
                                                            color: Colors.grey,
                                                          )
                                                        ],
                                                      ),
                                                    ),
                                                    onTap: () async {
                                                      await _cubit.getMacros();
                                                      Future.delayed(
                                                          const Duration(
                                                              milliseconds:
                                                                  200), () {
                                                        final popupButton = _popupKey
                                                                .currentState
                                                            as DropdownButton2State?;
                                                        popupButton?.callTap();
                                                      });
                                                    },
                                                  )
                                                : Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                        DropdownButtonHideUnderline(
                                                          child:
                                                              DropdownButton2(
                                                                  key:
                                                                      _popupKey,
                                                                  dropdownStyleData:
                                                                      DropdownStyleData(
                                                                    offset:
                                                                        const Offset(
                                                                            0.0,
                                                                            100.0),
                                                                    maxHeight:
                                                                        150,
                                                                    width: 150,
                                                                    decoration: BoxDecoration(
                                                                        borderRadius:
                                                                            BorderRadius.all(Radius.circular(10.0))),
                                                                  ),
                                                                  // buttonStyleData: ButtonStyleData(width: 150),
                                                                  alignment:
                                                                      AlignmentDirectional
                                                                          .center,
                                                                  // itemPadding: EdgeInsets.zero,
                                                                  hint: Align(
                                                                    alignment:
                                                                        Alignment
                                                                            .centerRight,
                                                                    child: state
                                                                            .macros
                                                                            .isEmpty
                                                                        ? _buildTextMacros(
                                                                            context)
                                                                        : Text(
                                                                            translation(context)
                                                                                .macros,
                                                                            textAlign:
                                                                                TextAlign.end,
                                                                            style: const TextStyle(fontSize: 14, color: Colors.grey),
                                                                            overflow: TextOverflow.ellipsis),
                                                                  ),
                                                                  value:
                                                                      isSelected,
                                                                  items: <DropdownMenuItem>[
                                                                    for (var i
                                                                        in state
                                                                            .macros)
                                                                      DropdownMenuItem<
                                                                              String>(
                                                                          value: i
                                                                              .macros
                                                                              .action
                                                                              .value,
                                                                          onTap:
                                                                              () async {
                                                                            if (checkDelete) {
                                                                              focusNode.requestFocus();
                                                                              // _cubit.changeTitle(i.action.value);
                                                                              txtWriteReplyController.text = _cubit.changeTextFieldAnswer(i.macros.action.value, i.macros.action.type);
                                                                              await _cubit.changeDataMacro(i.macros);
                                                                              txtWriteReplyController.selection = TextSelection.fromPosition(TextPosition(offset: txtWriteReplyController.text.length));
                                                                              controller.clear();
                                                                              String replaceData = buildReplaceAll(i.macros.answer, state);
                                                                              controller.insertHtml(replaceData);
                                                                              if (i.macros.action.value.isEmpty || i.macros.action.type.isEmpty) {
                                                                                _cubit.initDropdown();
                                                                              }
                                                                            }
                                                                          },
                                                                          child: ConstrainedBox(
                                                                              constraints: const BoxConstraints(maxWidth: 120),
                                                                              child: Padding(padding: const EdgeInsets.only(left: 8.0), child: Text(i.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)))))
                                                                  ],
                                                                  onChanged:
                                                                      (data) {
                                                                    if (checkDelete)
                                                                      setState(() =>
                                                                          isSelected =
                                                                              data);
                                                                  }),
                                                        ),
                                                        if (state.isSelectMacro)
                                                          IconButton(
                                                              icon: const Icon(
                                                                  Icons
                                                                      .highlight_remove_rounded,
                                                                  size: 18.0),
                                                              onPressed: () {
                                                                SipCubit.instance
                                                                        .isOpenInFile =
                                                                    true;
                                                                Future.delayed(
                                                                    const Duration(
                                                                        milliseconds:
                                                                            500),
                                                                    () => clearMacros(
                                                                        state));
                                                              })
                                                      ])
                                        ]),
                                    Container(
                                        color: kWhiteColor,
                                        child: state.dataMic.action.type ==
                                                    'public_reply' ||
                                                state.dataMic.action.type ==
                                                    'private_reply'
                                            ? TextFormField(
                                                // textInputAction: TextInputAction.newline,
                                                enabled:
                                                    checkDelete ? true : false,
                                                focusNode: focusNode,
                                                keyboardType:
                                                    TextInputType.text,
                                                // textInputAction: TextInputAction.newline,
                                                onTap: checkDelete
                                                    ? () {
                                                        _cubit
                                                            .changeStateIsShowOption(
                                                                true);
                                                        if (focusNode
                                                                .hasFocus ==
                                                            true) {}
                                                      }
                                                    : null,
                                                onChanged: (text) {
                                                  print('CHANGEE $text');
                                                  if (text.isEmpty) {
                                                    _cubit.resetReply();
                                                    _cubit.isSend();
                                                    _cubit.changeUpdate(
                                                        isComment: false);
                                                  } else {
                                                    _cubit.isSend(isSend: true);
                                                    _cubit.changeReply(true);
                                                    _cubit.changeUpdate(
                                                        isComment: true);
                                                  }
                                                },
                                                controller:
                                                    txtWriteReplyController,
                                                minLines: expandText ? 8 : 4,
                                                maxLines: expandText ? 8 : 4,
                                                decoration: InputDecoration(
                                                  contentPadding:
                                                      const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 10),
                                                  focusedBorder:
                                                      UnderlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                                  color: Colors
                                                                          .grey[
                                                                      350]!)),
                                                  enabledBorder:
                                                      UnderlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                                  color: Colors
                                                                          .grey[
                                                                      350]!)),
                                                  hintText: translation(context)
                                                      .writeReply,
                                                  hintStyle: TextStyle(
                                                      fontSize: textMini,
                                                      color: kD9D9D9),
                                                  border: InputBorder.none,
                                                ),
                                              )
                                            : GestureDetector(
                                                onTap: () {
                                                  controller.clearFocus();
                                                },
                                                child: SizedBox(
                                                    height: 280.0,
                                                    child: Zoom(
                                                        maxZoomWidth: 1500,
                                                        maxZoomHeight: 1500,
                                                        initTotalZoomOut: true,
                                                        scrollWeight: 6.0,
                                                        radiusScrollBars: 12.0,
                                                        centerOnScale: true,
                                                        doubleTapZoom: true,
                                                        zoomSensibility: 0.05,
                                                        child: HtmlEditor(
                                                            controller:
                                                                controller,
                                                            htmlEditorOptions: HtmlEditorOptions(
                                                                hint:
                                                                    'Your text here...',
                                                                shouldEnsureVisible:
                                                                    true,
                                                                initialText: buildReplaceAll(
                                                                    state.dataMic
                                                                        .answer,
                                                                    state)),
                                                            htmlToolbarOptions:
                                                                HtmlToolbarOptions(
                                                                    toolbarItemHeight:
                                                                        20,
                                                                    toolbarPosition:
                                                                        ToolbarPosition
                                                                            .aboveEditor,
                                                                    //by default
                                                                    toolbarType:
                                                                        ToolbarType
                                                                            .nativeScrollable,
                                                                    //by default
                                                                    onButtonPressed: (ButtonType type,
                                                                        bool?
                                                                            status,
                                                                        Function?
                                                                            updateStatus) {
                                                                      print(
                                                                          "button '${describeEnum(type)}' pressed, the current selected status is $status");
                                                                      return true;
                                                                    },
                                                                    onDropdownChanged: (DropdownType type,
                                                                        dynamic
                                                                            changed,
                                                                        Function(dynamic)?
                                                                            updateSelectedItem) {
                                                                      print(
                                                                          "dropdown '${describeEnum(type)}' changed to $changed");
                                                                      return true;
                                                                    },
                                                                    mediaLinkInsertInterceptor:
                                                                        (String url,
                                                                            InsertFileType type) {
                                                                      print(
                                                                          url);
                                                                      return true;
                                                                    }),
                                                            otherOptions: const OtherOptions(height: 1000),
                                                            callbacks: Callbacks(
                                                              onBeforeCommand:
                                                                  (String?
                                                                      currentHtml) {
                                                                print(
                                                                    'html before change is $currentHtml');
                                                              },
                                                              onInit: () {
                                                                controller
                                                                    .setFullScreen();
                                                              },
                                                            ),
                                                            plugins: [
                                                              SummernoteAtMention(
                                                                  getSuggestionsMobile:
                                                                      (String
                                                                          value) {
                                                                    var mentions =
                                                                        <String>[
                                                                      'test1',
                                                                      'test2',
                                                                      'test3'
                                                                    ];
                                                                    return mentions
                                                                        .where((element) =>
                                                                            element.contains(value))
                                                                        .toList();
                                                                  },
                                                                  mentionsWeb: [
                                                                    'test1',
                                                                    'test2',
                                                                    'test3'
                                                                  ],
                                                                  onSelect:
                                                                      (String
                                                                          value) {
                                                                    print(
                                                                        value);
                                                                  })
                                                            ])))))
                                  ])))),
                  if (state.images.isNotEmpty) //&& _files.isEmpty
                    Padding(
                        padding: const EdgeInsets.only(
                            left: 15.0, bottom: 3.0, top: 3.0),
                        child: Text(
                            '${AppString.textAttachedFiles} ${state.images.length + state.files.length}',
                            style: const TextStyle(
                                fontSize: 12.0) //+ _files.length
                            )),
                  // _image.isEmpty
                  //     ? Visibility(visible: visibility, child: const SizedBox())
                  state.images.isNotEmpty
                      ? Container(
                          color: kF4F4F4,
                          height: 120.0,
                          child: GridView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: state.images.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 1,
                              ),
                              itemBuilder: (BuildContext contexts, int index) {
                                return Hero(
                                    tag: state.images[index].path,
                                    child: InkWell(
                                        onTap: () {
                                          Navigator.push(context,
                                              CupertinoPageRoute(
                                                  builder: (context) {
                                            return ImageMore(
                                                src: state.images[index].path,
                                                name: state.images[index].path
                                                    .split('/')
                                                    .last,
                                                offline: true);
                                          }));
                                        },
                                        child: Stack(children: [
                                          Container(
                                              margin: const EdgeInsets.only(
                                                  left: 15.0,
                                                  top: 8.0,
                                                  right: 6.0),
                                              child: Column(children: [
                                                Expanded(
                                                    flex: 5,
                                                    child: Container(
                                                        margin: const EdgeInsets
                                                            .only(right: 4.0),
                                                        decoration: BoxDecoration(
                                                            borderRadius:
                                                                const BorderRadius.all(
                                                                    Radius.circular(
                                                                        15.0)),
                                                            image: DecorationImage(
                                                                fit: BoxFit
                                                                    .cover,
                                                                image: FileImage(
                                                                    File(state
                                                                        .images[index]
                                                                        .path)))))),
                                                Expanded(
                                                    flex: 1,
                                                    child: ConstrainedBox(
                                                        constraints:
                                                            const BoxConstraints(
                                                                maxWidth: 100),
                                                        child: Text(
                                                            File(state
                                                                    .images[
                                                                        index]
                                                                    .path)
                                                                .toString()
                                                                .split('/')
                                                                .last,
                                                            style:
                                                                const TextStyle(
                                                                    fontSize:
                                                                        9.0))))
                                              ])),
                                          Positioned(
                                              left: 95.0,
                                              child: GestureDetector(
                                                  onTap: () {
                                                    // removeImages(contexts, index, state);
                                                    _cubit.removeImage(
                                                        index: index);
                                                    setState(() {});
                                                    if (state.images.isEmpty) {
                                                      _cubit.isSend();
                                                    }
                                                  },
                                                  child: const Icon(
                                                      Icons.remove_circle,
                                                      color: Colors.red)))
                                        ])));
                              }),
                        )
                      : const SizedBox(),
                  if (state.files.isNotEmpty)
                    Container(
                        padding: const EdgeInsets.only(left: 15.0),
                        height: MediaQuery.of(context).size.height * 0.08,
                        child: GridView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: state.files.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 1,
                            ),
                            itemBuilder: (BuildContext contexts, int index) {
                              // provider = XFile(state.images![index].path);
                              return Padding(
                                  padding: const EdgeInsets.only(
                                      right: 5.0, top: 5.0),
                                  child: Stack(children: [
                                    Center(
                                        child: Column(children: [
                                      GestureDetector(
                                          onTap: () {
                                            SipCubit.instance.isOpenInFile =
                                                true;
                                            Future.delayed(
                                                const Duration(
                                                    milliseconds: 200),
                                                () => OpenFile.open(
                                                    state.files[index].path));
                                          },
                                          child: Column(children: [
                                            isPdf == true
                                                ? SvgPicture.asset(
                                                    'assets/icon/pdf-icon.svg',
                                                    height: 30.0,
                                                    width: 30.0)
                                                : SvgPicture.asset(
                                                    'assets/icon/docx-icon.svg',
                                                    height: 30.0,
                                                    width: 30.0),
                                            Padding(
                                                padding: const EdgeInsets.only(
                                                    left: 5.0),
                                                child: SizedBox(
                                                    width: 80,
                                                    height: 25,
                                                    child: Text(
                                                        '${File(state.files[index].path.split('/').last)}',
                                                        style: const TextStyle(
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            fontSize: 8.0),
                                                        maxLines: 3)))
                                          ]))
                                    ])),
                                    Positioned(
                                        right: 4.0,
                                        child: GestureDetector(
                                            onTap: () {
                                              _cubit.removeFiles(index: index);
                                              setState(() {});
                                              if (state.files.isEmpty) {
                                                _cubit.isSend();
                                              }
                                            },
                                            child: const Icon(
                                                size: 18.0,
                                                Icons.remove_circle,
                                                color: Colors.red)))
                                  ]));
                            })),
                  const SizedBox(height: 15.0),
                  if (state.isShowOption)
                    if (checkDelete)
                      BuildItemsOption(
                          keyForm: formKey,
                          handleSubmited: () => handleSubmit(state),
                          getFile: () => getFile(),
                          loadingImage: () => loadingImage(),
                          getImageFromCamera: () => getImageFromCamera()),
                  if (expandText == false) const SizedBox(height: 15)
                ]),
          ));
    });
  }

  Text _buildTextMacros(BuildContext context) {
    return Text(translation(context).macros,
        textAlign: TextAlign.end,
        style: const TextStyle(fontSize: 14, color: Colors.grey),
        overflow: TextOverflow.ellipsis);
  }

  //*init value for HTML when create,edit ticket*/
  String buildReplaceAll(String data, TicketDetailState state) {
    return data
        .replaceAll("[HO_TEN_KH]",
            " ${state.ticket.requesterInfo.fullname.toUpperCase()}")
        .replaceAll(
            "[SO_DIEN_THOAI_LH]",
            state.ticket.requesterInfo.phone == ""
                ? """<i>Thêm sdt</i>"""
                : " ${state.ticket.requesterInfo.phone}")
        .replaceAll("[EMAIL_LH]",
            " ${state.ticket.requesterInfo.email == "" ? """<i>Thêm email</i>""" : state.ticket.requesterInfo.email}")
        .replaceAll("[HO_TEN_LH]",
            ' ${state.ticket.requesterInfo.fullname.toUpperCase()}');
  }

  customSnackBar(BuildContext context, String phone, String fullname) {
    if (!SipCubit.instance.helper.registered) {
      showAdaptiveActionSheet(
        context: context,
        title: Text(
          'Would you like to call the ($phone)',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16.0, color: Colors.black),
        ),
        androidBorderRadius: 30,
        actions: <BottomSheetAction>[
          BottomSheetAction(
              title: const Text(
                'Call by phone',
                style: TextStyle(color: Colors.blue, fontSize: 18),
              ),
              onPressed: (context) async {
                final url = 'tel:$phone';
                if (await canLaunch(url)) {
                  await launch(url);
                } else {
                  throw 'Không thể gọi số điện thoại $url';
                }
              }),
        ],
        cancelAction: CancelAction(title: const Text('Cancel')),
      );
    } else {
      showAdaptiveActionSheet(
        context: context,
        title: Text(
          translation(context).alertCall(phone),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16.0, color: Colors.black),
        ),
        androidBorderRadius: 30,
        actions: <BottomSheetAction>[
          BottomSheetAction(
              title: Text(
                translation(context).callByPhone,
                style: const TextStyle(color: Colors.blue, fontSize: 18),
              ),
              onPressed: (context) async {
                final url = 'tel:$phone';
                if (await canLaunch(url)) {
                  await launch(url);
                } else {
                  throw 'Không thể gọi số điện thoại $url';
                }
              }),
          BottomSheetAction(
              title: Text(
                translation(context).callByMidesk,
                style: const TextStyle(color: Colors.blue, fontSize: 18),
              ),
              onPressed: (context) {
                Navigator.of(context).pop();
                _cubit
                    .click2Call(phone)
                    .then((data) => validateAndCall(phone, fullname));
              }),
        ],
        cancelAction: CancelAction(
            title: Text(
          translation(context).cancel,
        )),
      );
    }
  }

  Future validateAndCall(String phone, String name) async {
    if (SipCubit.instance.helper.registered) {
      CallingPageState.isOpenTicket = true;
      // return CallingPage(isCallOut: true, extension: phone, displayName: name);
      var arg =
          ArgCallingPage(displayName: name, isCallOut: true, extension: phone);
      Navigator.pushNamed(context, RoutePaths.screen_callingPage,
              arguments: arg)
          .whenComplete(() {
        CallingPageState.callCubit.disposeWave();
      });
    } else {
      Navigator.pop(context);
      MySnackBar.showSnackBar(context,
          title: translation(context).invalidSipState, color: Colors.red);
    }
  }

  Future handleSubmit(TicketDetailState state) async {
    if (state.originalTicket.status == "Closed") {
      MySnackBar.showSnackBar(context,
          title: 'This ticket has been closed!', color: kredAccent);
      return;
    }
    String content = '';
    if (state.isAnswerText == true) {
      content = txtWriteReplyController.text;
      //content = edittingAnswer.text;//
    } else {
      var getContent = await controller.getText();
      content = getContent;
    }
    _cubit.clearHtml();
    _cubit.resetSend();
    await _cubit.updateTicketAll(
        category: state.idCategory,
        content: content,
        idAgent: state.idAgent,
        idRequester: state.idRequester,
        idTicket: state.ticket.id,
        priority: state.dataPriority,
        status: state.ticket.status,
        title: state.ticket.title);
    _cubit.changeUpdate();
    txtWriteReplyController.clear();
    _cubit.openCollapse(payload: true);
    setState(() {
      isSelected = null;
      expandText = false;
    });
    _cubit.resetChangeState();
  }

  offsetPopup(ClassifyComment classifyComment, BuildContext context,
          TicketDetailState state) =>
      DropdownButtonHideUnderline(
        child: DropdownButton2<ClassifyComment>(
          buttonStyleData: ButtonStyleData(
            decoration: BoxDecoration(),
          ),
          dropdownStyleData: DropdownStyleData(
              offset: const Offset(0.0, 80.0),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(10.0)))),
          // iconEnabledColor: Colors.blue,

          hint: Text(
            FunctionCommon.getInternal("Public Reply"),
            style: const TextStyle(
              fontSize: 12.0,
              color: Colors.blue,
            ),
          ),
          value: classifyComment,
          items: ClassifyComment.values
              .map((item) => DropdownMenuItem(
                  value: item,
                  child: Text(FunctionCommon.getInternal(item.classify),
                      style:
                          const TextStyle(fontSize: 12, color: Colors.blue))))
              .toList(),
          onChanged: (value) {
            if (value != null) {
              if (checkDelete) {
                _cubit.changeClassifyComment(value);
              }
            }
          },
          // buttonHeight: 30,
          //r  buttonWidth: MediaQuery.of(context).size.width * 0.3,
          // itemHeight: 30,
        ),
      );
  @override
  Widget build(BuildContext context) {
    //get current state of call
    var callState = SipCubit.getStateCall();

    return GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: BlocConsumer<TicketDetailCubit, TicketDetailState>(
            bloc: _cubit,
            listenWhen: (previous, current) {
              print(
                  'STATE IN listent CURRENT: ${current.ticketStatus} ${current.mess}  ');
              return (current.ticketStatus == StatusDetail.removeSuccess ||
                  current.ticketStatus == StatusDetail.reStoreSuccess ||
                  current.ticketStatus ==
                      StatusDetail.cannotSolvedTicketParent ||
                  current.ticketStatus == StatusDetail.removeFromServer);
            },
            listener: (context, state) {
              if (state.ticketStatus == StatusDetail.removeSuccess) {
                Navigator.of(context).popUntil((route) => route.isFirst);
                locator.get<UserLocator>().setRemoveRestore =
                    RemoveRestore.restore;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    padding: const EdgeInsets.all(8.0),
                    backgroundColor: kThemeApp,
                    width: 250,
                    content: Text(
                      state.ticketStatus == StatusDetail.removeSuccess
                          ? translation(context).deletedSuccess
                          : translation(context).deletedFail,
                      textAlign: TextAlign.center,
                    ),
                    behavior: SnackBarBehavior.floating,
                    shape: const RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.all(Radius.circular(12.0)))));
              }
              if (state.ticketStatus == StatusDetail.cannotSolvedTicketParent) {
                MySnackBar.showSnackBar(context,
                    title: translation(context).alertCloseAllTicketChild,
                    color: kredAccent);
                _cubit.resetMacros();
                _cubit.resetChangeState();
              }
              if (state.ticketStatus == StatusDetail.reStoreSuccess) {
                Navigator.of(context).popUntil((route) => route.isFirst);
                locator.get<UserLocator>().setRemoveRestore =
                    RemoveRestore.restore;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    padding: const EdgeInsets.all(8.0),
                    backgroundColor: kThemeApp,
                    width: 250,
                    content: Text(
                      state.ticketStatus == StatusDetail.reStoreSuccess
                          ? '${translation(context).restore} ${translation(context).success.toLowerCase()}'
                          : '${translation(context).restore} ${translation(context).fail.toLowerCase()}',
                      textAlign: TextAlign.center,
                    ),
                    behavior: SnackBarBehavior.floating,
                    shape: const RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.all(Radius.circular(12.0)))));
              }
              if (state.ticketStatus == StatusDetail.removeFromServer) {
                showDialog(
                  context: context,
                  builder: (context) {
                    return const DialogAlertRemoveTicket();
                  },
                );
              }
              print(state.ticket.status);
            },
            builder: (context, state) {
              if (state.ticketStatus == StatusDetail.loading) {
                return Scaffold(
                    appBar: AppBar(
                      elevation: 0,
                      title: Text('${translation(context).loading}...',
                          style: const TextStyle(
                              fontSize: 15.0, color: kWhiteColor)),
                      centerTitle: true,
                    ),
                    body: LoadingShimmer.loadingShimmer(
                        type: TypeLoading.tickdetail));
              }
              if (state.ticketStatus == StatusDetail.failure) {
                return buildAppBar(
                    body: Center(child: Text(state.mess)), title: "FAILURE!");
              }
              if (state.ticketStatus == StatusDetail.failureSearch) {
                return buildSuccess();
              }
              if (state.ticketStatus == StatusDetail.loadingImage) {
                return buildSuccess();
              }
              if (state.ticketStatus == StatusDetail.success) {
                //check ticket deleted
                checkDelete = state.ticket.isDeleted == 0;
                if (state.checkItemMergeFirst == false) {
                  initFirstItemMerge(state);
                }
                // initItemMergeFirst(state);
                return buildSuccess(callState: callState);
              }
              if (state.ticketStatus == StatusDetail.loadingDataCategory) {
                return Stack(children: [
                  buildSuccess(),
                  Scaffold(
                      backgroundColor: const Color.fromARGB(179, 17, 16, 16),
                      body: Center(
                          child: SizedBox(
                              height: 200,
                              width: 300,
                              child: Dialog(
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(25)),
                                  child: Padding(
                                      padding: const EdgeInsets.only(top: 22.0),
                                      child: ItemLoading(
                                          title:
                                              translation(context).loading))))))
                ]);
              }
              if (state.ticketStatus == StatusDetail.handleByStatus) {
                return buildAppBar(
                    body: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 8.0),
                            child: Text(
                              TranslateError.changeLanguageError(state.mess),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          IconButton(
                              icon: const Icon(Icons.refresh),
                              onPressed: () => _cubit.fetchTicket(
                                  id: widget.id.toString(), refresh: true)),
                          Text(translation(context).tapToReload)
                        ],
                      ),
                    ),
                    title: FunctionCommon.getAlert(state.mess));
              }
              checkDelete = state.ticket.isDeleted == 0;
              if (state.checkItemMergeFirst == false) {
                initFirstItemMerge(state);
              }
              // initItemMergeFirst(state);
              return buildSuccess();
            }));
  }
}
