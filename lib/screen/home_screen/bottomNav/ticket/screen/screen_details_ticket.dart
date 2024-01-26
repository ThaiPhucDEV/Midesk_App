import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:html_editor_enhanced/html_editor.dart';
import 'package:image_picker/image_picker.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/action/actionDialogAssignee.dart';
import 'package:midesk/action/actionPriotiry.dart';
import 'package:midesk/components/text_customize.dart';
import 'package:midesk/libs/widgets/nested_category_dialog.dart';
import 'package:midesk/model/home/contacts/ticket_contact.dart';
import 'package:midesk/model/home/ticket/ticket/ticket_model.dart';
import 'package:midesk/screen/home_screen/bottomNav/customer/screen_profile.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_channel.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_comment.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_merge.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_priority.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_status_detail.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_newTicket.dart';
import 'package:midesk/screen/navigation/router.dart';
import 'package:midesk/service/mifone_service.dart';
import 'package:midesk/utils/changeColorItem.dart';
import 'package:midesk/utils/date_common.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as p;
import 'package:simple_ripple_animation/simple_ripple_animation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zoom_widget/zoom_widget.dart';
import '../../../../../action/actionStatus.dart';
import '../../../../../bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import '../../../../../libs/auths/authorize.dart';
import '../../../../../libs/item_loading.dart';
import '../../../../../libs/src_action_sheets/bottom_sheet_action.dart';
import '../../../../../libs/src_action_sheets/bottom_sheet_alert.dart';
import '../../../../../libs/src_action_sheets/cancel_action.dart';
import '../../../../../model/home/ticket/ticket/category.dart';
import '../../../../../model/home/ticket/ticket/macros.dart';
import '../../../../../model/user/user_locator.dart';
import '../../../../../service/service_location.dart';
import '../../../../../utils/app_string.dart';
import '../../../../../utils/preference_utils.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import '../../../../navigation/Argument/agrument.dart';
import 'package:midesk/utils/funtion_common.dart';
import '../component/alertRemoveTicket.dart';
import '../component/shimmer.dart';
import '../../../../../utils/datemonth_language.dart';

// ignore: must_be_immutable
class DetailTicketScreen extends StatefulWidget {
  DetailTicketScreen({
    Key? key,
    // this.indexx,
    required this.id,
    required this.types,
  }) : super(key: key);

  // int? indexx;
  int id;
  List<String> types;

  @override
  State<DetailTicketScreen> createState() => _DetailTicketScreenState();
}

class _DetailTicketScreenState extends State<DetailTicketScreen> {
  late TicketDetailCubit _cubit;

  TextEditingController txtWriteReplyController = TextEditingController();
  TextEditingController txtWriteReplyExpandController = TextEditingController();
  TextEditingController textSearchAssigneeController = TextEditingController();
  TextEditingController editRequesterController = TextEditingController();
  TextEditingController txtSearchCategory = TextEditingController();
  TextEditingController txtSewPhoneController = TextEditingController();
  List<dynamic>? dataImages;
  final auth = Authorize();
  FocusNode focusNode = FocusNode();
  int? line;
  List<XFile>? imageFileList = [];
  final ImagePicker imagePicker = ImagePicker();
  Object? selectedRadioStatus;
  XFile? provider;
  var result;
  bool visibility = true;
  Object? selectedRadioPriority;
  final key = GlobalKey<ScaffoldState>();

  final ScrollController verticalScroll = ScrollController();
  final ScrollController verticalScroll1 = ScrollController();
  final List<String> items = [AppString.textPublicReply, AppString.textInternalReply];
  String dropdownValue = AppString.textInternalReply;
  dynamic index;
  bool isHiddenReply = false;
  bool isHiddenItem = false;

  String? selectedValue;
  var action = actionChangeStatus();
  List<String> itemsRequester = [
    AppString.textRequester,
  ];
  List<String> itemsName = ['Trương Thị Thu Thảo', 'La Thanh Hải', 'Nguyễn Thành Nam'];
  final status = [
    "New",
    "Open",
    "Pending",
    "Solved",
  ];
  Timer? timer;
  List<Color> colorPriority = [kUrgentPriority, kHighPriority, kNormalPriority, kLowPriority];
  final priority = [1, 2, 3, 4];

  List<Color> colorStatus = [kNewStatus, kOpenStatus, kPendingStatus, kSolvedStatus];
  final _formKey = GlobalKey<FormState>();
  final _formKey2 = GlobalKey<FormState>();

  final HtmlEditorController controller = HtmlEditorController();

  @override
  void initState() {
    super.initState();
    authPermission.init(locator.get<UserLocator>().getUserMap());
    controller.setFullScreen();
    auth.init(locator.get<UserLocator>().getUserMap());
    editRequesterController = TextEditingController();
    _cubit = context.read<TicketDetailCubit>();
    _cubit.fetchTicket(id: widget.id.toString(), refresh: true);
    _cubit.getMacros();
    locator.get<UserLocator>().setRemoveRestore = RemoveRestore.normal;
    locator.get<UserLocator>().getRemoveRestore;
    //_cubit.fetchTicket(id: "7558");
    _cubit.changeStateIsShowOption(false);
    focusNode.addListener(() {
      debugPrint("Focus: ${focusNode.hasFocus.toString()}");
      if (!focusNode.hasFocus) {
        _cubit.changeStateIsShowOption(false);
      } else {
        setState(() {
          line = 4;
          print('maxcline $line');
        });
      }
    });
    _cubit.initSocketTicket(widget.id);
    _cubit.initSocketChat();
    // _cubit.initSIPUser();
  }

  final authPermission = Authorize();
  bool checkboxContent = true;
  bool checkboxEvent = true;
  String valueCboContent = '';
  String valueCboEvent = '';

  @override
  Widget buildAppBar({required String title, required Widget body}) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.keyboard_backspace_rounded),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 14.0),
        ),
        centerTitle: true,
      ),
      body: body,
    );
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

  bool isMerge = false;

  @override
  Widget build(BuildContext context) {
    // print('===mifone===' +
    //     MifoneSdkFlutter.instance.getRegisteredState().toString());
    return GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: BlocConsumer<TicketDetailCubit, TicketDetailState>(
            bloc: _cubit,
            listenWhen: (previous, current) {
              print('STATE IN listent CURRENT: ${current.ticketStatus}  ');
              return (current.ticketStatus == StatusDetail.removeSuccess ||
                  current.ticketStatus == StatusDetail.reStoreSuccess ||
                  current.ticketStatus == StatusDetail.removeFromServer);
            },
            listener: (context, state) {
              if (state.ticketStatus == StatusDetail.removeSuccess || state.ticketStatus == StatusDetail.reStoreSuccess) {
                Navigator.of(context).popUntil((route) => route.isFirst);
                locator.get<UserLocator>().setRemoveRestore = RemoveRestore.restore;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    backgroundColor: kThemeApp,
                    width: 200,
                    content: Text(
                      state.ticketStatus == StatusDetail.removeSuccess ? AppString.textDeleteSuccess : "Restore Success",
                      textAlign: TextAlign.center,
                    ),
                    behavior: SnackBarBehavior.floating,
                    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20.0)))));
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
              // if (state.ticketstatus == StatusDetail.loadingImage) {
              //   return buildLoadingImage(context, state);
              // }
              if (state.ticketStatus == StatusDetail.loading) {
                // return buildLoading(context, state);
                // return LoadingShimmer.loadingShimmer(type: TypeLoading.tickdetail);
                return Scaffold(
                    appBar: AppBar(
                      elevation: 0,
                      title:
                          Text('${translation(context).loading}...', style: const TextStyle(fontSize: 15.0, color: kWhiteColor)),
                      centerTitle: true,
                    ),
                    body: LoadingShimmer.loadingShimmer(type: TypeLoading.tickdetail));
              }
              if (state.ticketStatus == StatusDetail.failure) {
                return buildAppBar(
                    body: Center(
                      child: Text(state.mess),
                    ),
                    title: "FAILURE!");
              }
              if (state.ticketStatus == StatusDetail.failureSearch) {
                return buildSuccess(context);
              }
              if (state.ticketStatus == StatusDetail.success) {
                checkDelete = state.ticket.isDeleted == 0;
                if (state.checkItemMergeFirst == false) {
                  initFirstItemMerge(state);
                }
                // initItemMergeFirst(state);
                return buildSuccess(context);
              }
              if (state.ticketStatus == StatusDetail.loadingDataCategory) {
                return Stack(children: [
                  buildSuccess(context),
                  Scaffold(
                      backgroundColor: const Color.fromARGB(179, 17, 16, 16),
                      body: Center(
                          child: Container(
                              height: 200,
                              width: 300,
                              child: Dialog(
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                                  child: Padding(
                                      padding: const EdgeInsets.only(top: 22.0),
                                      child: ItemLoading(title: translation(context).loading))))))
                ]);
              }
              return buildSuccess(context);
            }));
  }

  final _numberOnlyRegex = RegExp(r'^[0-9]+$');

  bool containsNonNumeric(String text) {
    return !_numberOnlyRegex.hasMatch(text);
  }

  initFirstItemMerge(TicketDetailState state) {
    if (state.checkItemMergeFirst == false) {
      for (var item in state.tickets.data.toList()) {
        if (item.id == widget.id) {
          selected.value = item;
          merges.value.add(item);
        }
        _cubit.alertSelectMerge(true);
        _cubit.refreshChangeFistItemMerge(data: true);
      }
    }
  }

  bool checkDelete = false;

  Widget buildSuccess(BuildContext context) {
    return BlocConsumer<TicketDetailCubit, TicketDetailState>(
        bloc: _cubit,
        listener: (context, state) {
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
        },
        builder: (context, state) {
          return Stack(children: [
            Scaffold(
                backgroundColor: kWhiteColor,
                appBar: AppBar(
                  elevation: 0, backgroundColor: kAppBar,
                  leading: IconButton(
                      icon: const Icon(
                        Icons.keyboard_backspace_rounded,
                      ),
                      onPressed: () {
                        if (state.isSend) {
                          showDialog(
                            context: context,
                            builder: (context) {
                              return Dialog(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                                child: SizedBox(
                                    height: 175.0,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.all(16.0),
                                          child: Padding(
                                            padding: const EdgeInsets.only(left: 4.0, top: 8.0),
                                            child: Column(mainAxisSize: MainAxisSize.min, children: [
                                              Align(
                                                alignment: Alignment.centerLeft,
                                                child: Text(
                                                  translation(context).cancel,
                                                  style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 20),
                                                ),
                                              ),
                                              const SizedBox(height: 15.0),
                                              Text(
                                                translation(context).alertChangeInformation,
                                                style: TextStyleCustom.dynamicLightTextStyle(fontSize: 16),
                                              ),
                                            ]),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(bottom: 4.0),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.end,
                                            children: [
                                              TextButton(
                                                child: Text(translation(context).cancel),
                                                onPressed: () {
                                                  Navigator.of(context).pop();
                                                },
                                              ),
                                              TextButton(
                                                child: Text("OK"),
                                                onPressed: () {
                                                  Navigator.of(context).popUntil((route) => route.isFirst);
                                                },
                                              )
                                            ],
                                          ),
                                        )
                                      ],
                                    )),
                              );
                            },
                          );
                        } else {
                          Navigator.of(context).pop();
                        }
                      }),
                  //   automaticallyImplyLeading: false,
                  title: _buildAppbar(context),
                ),
                key: key,
                body: Column(
                  // padding: EdgeInsets.zero,
                  children: [
                    Expanded(
                        child: Stack(
                      children: [
                        Container(
                            color: kWhiteColor,
                            child: ListView(
                                primary: true,
                                shrinkWrap: true,
                                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                                children: [
                                  Column(mainAxisSize: MainAxisSize.min, children: [
                                    Container(
                                        decoration: const BoxDecoration(
                                          color: kF4F4F4,
                                        ),
                                        child: Column(children: [
                                          Container(
                                              width: MediaQuery.of(context).size.width,
                                              padding: const EdgeInsets.only(left: 3, right: 15.0),
                                              child: Form(
                                                  key: _formKey,
                                                  child: TextFormField(
                                                      key: UniqueKey(),
                                                      onTap: checkDelete
                                                          ? () {
                                                              if (checkPerEdit()) {
                                                                _dialogtextformfield(context, state);
                                                              }
                                                              // _cubit.changeStateCheckValue(valueNew: true);
                                                            }
                                                          : null,
                                                      maxLines: 3,
                                                      minLines: 1,
                                                      validator: (value) {
                                                        if (value == null || value.isEmpty) {
                                                          _cubit.isSend(valueNew: false);
                                                          return 'Please enter title';
                                                        }
                                                        return null;
                                                      },
                                                      initialValue: state.ticket.title,
                                                      readOnly: true,
                                                      decoration: const InputDecoration(
                                                        border: InputBorder.none,
                                                        suffixIcon: Icon(
                                                          Icons.edit,
                                                          size: 15,
                                                          color: k9E9E9E,
                                                        ),
                                                        fillColor: kF4F4F4,
                                                        filled: true,
                                                      ),
                                                      style: const TextStyle(
                                                          fontWeight: FontWeight.w900,
                                                          overflow: TextOverflow.ellipsis,
                                                          fontSize: 15.0,
                                                          color: kBlackColor)))),
                                          Padding(
                                              padding: const EdgeInsets.symmetric(horizontal: 15),
                                              child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  // ignore: prefer_const_literals_to_create_immutables
                                                  children: [
                                                    const SizedBox(height: 15),
                                                    Row(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      children: [
                                                        Row(
                                                          mainAxisSize: MainAxisSize.min,
                                                          children: [
                                                            GestureDetector(
                                                                onTap: (checkDelete)
                                                                    ? () {
                                                                        ArgInforContact data = ArgInforContact(
                                                                            contactType: state.ticket.requesterType,
                                                                            id: state.ticket.requester,
                                                                            tContact: TypeContact.fromMain);
                                                                        Navigator.pushNamed(
                                                                                context, RoutePaths.screen_inforContact,
                                                                                arguments: data)
                                                                            .whenComplete(() {
                                                                          _cubit.fetchTicket(
                                                                              refresh: false, id: widget.id.toString());
                                                                        });
                                                                      }
                                                                    : null,
                                                                child: ConstrainedBox(
                                                                  constraints: const BoxConstraints(maxWidth: 280),
                                                                  child: Row(
                                                                      mainAxisSize: MainAxisSize.min,
                                                                      // crossAxisAlignment: CrossAxisAlignment.start,
                                                                      children: [
                                                                        Flexible(
                                                                          child: Text('${translation(context).by} ',
                                                                              style: TextStyle(
                                                                                  color: k9E9E9E, fontSize: textSeemore)),
                                                                        ),
                                                                        Flexible(
                                                                            flex: 2,
                                                                            child: Text('${state.ticket.requesterInfo.fullname}',
                                                                                maxLines: 2,
                                                                                style: TextStyle(
                                                                                    color: kBlackColor,
                                                                                    overflow: TextOverflow.ellipsis,
                                                                                    fontSize: textMedium))),
                                                                        const SizedBox(width: 5.0),
                                                                      ]),
                                                                )),
                                                            GestureDetector(
                                                              onTap: checkDelete
                                                                  ? () async {
                                                                      if (isConnected()) {
                                                                        if (state.ticket.requesterInfo.phone.isEmpty) {
                                                                          // ignore: use_build_context_synchronously
                                                                          showDialog(
                                                                              builder: (context) {
                                                                                txtSewPhoneController.text = '';
                                                                                return Dialog(
                                                                                  shape: const RoundedRectangleBorder(
                                                                                      borderRadius: BorderRadius.all(
                                                                                          Radius.circular(10.0))),
                                                                                  child: Container(
                                                                                      padding: const EdgeInsets.fromLTRB(
                                                                                          25, 20, 25, 10),
                                                                                      child: Form(
                                                                                        key: _formKey2,
                                                                                        child: Column(
                                                                                            mainAxisSize: MainAxisSize.min,
                                                                                            children: [
                                                                                              Text(
                                                                                                  translation(context)
                                                                                                      .addPhoneNumber,
                                                                                                  style: TextStyleCustom
                                                                                                      .dynamicBoldTextStyle(
                                                                                                          fontSize: 16)),
                                                                                              const SizedBox(height: 20),
                                                                                              TextFormField(
                                                                                                keyboardType:
                                                                                                    TextInputType.number,
                                                                                                validator: (value) {
                                                                                                  if (value!.isEmpty ||
                                                                                                      value == '') {
                                                                                                    return translation(context)
                                                                                                        .alertEmpty;
                                                                                                  }
                                                                                                  bool hasNonNumeric =
                                                                                                      containsNonNumeric(value);
                                                                                                  if (hasNonNumeric == true) {
                                                                                                    return translation(context)
                                                                                                        .alertContainCharacter;
                                                                                                  } else if (value.length < 8 ||
                                                                                                      value.length > 15) {
                                                                                                    return translation(context)
                                                                                                        .alertlengthPhone;
                                                                                                  }
                                                                                                },
                                                                                                controller: txtSewPhoneController,
                                                                                                decoration: InputDecoration(
                                                                                                  isDense: true,
                                                                                                  label: Text(
                                                                                                      translation(context).phone),
                                                                                                  border:
                                                                                                      const OutlineInputBorder(
                                                                                                          borderRadius:
                                                                                                              BorderRadius.all(
                                                                                                                  Radius.circular(
                                                                                                                      15))),
                                                                                                ),
                                                                                              ),
                                                                                              Row(
                                                                                                  mainAxisAlignment:
                                                                                                      MainAxisAlignment.end,
                                                                                                  children: [
                                                                                                    TextButton(
                                                                                                        child: Text(
                                                                                                            translation(context)
                                                                                                                .submit),
                                                                                                        onPressed: () {
                                                                                                          if (_formKey2
                                                                                                              .currentState!
                                                                                                              .validate()) {
                                                                                                            _cubit
                                                                                                                .createPhoneContact(
                                                                                                                    txtSewPhoneController
                                                                                                                        .text,
                                                                                                                    state.ticket
                                                                                                                        .requester)
                                                                                                                .then((value) {
                                                                                                              // _cubit.changeStatePhone(txtSewPhoneController.text);
                                                                                                              Navigator.pop(
                                                                                                                  context);
                                                                                                              // ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Create phone successfully'), behavior: SnackBarBehavior.floating, backgroundColor: Colors.green));
                                                                                                            });
                                                                                                            // Navigator.pop(context);
                                                                                                            // Navigator.pop(context);
                                                                                                          }
                                                                                                        }),
                                                                                                    TextButton(
                                                                                                      child: Text(
                                                                                                          translation(context)
                                                                                                              .cancel),
                                                                                                      onPressed: () {
                                                                                                        Navigator.pop(context);
                                                                                                      },
                                                                                                    )
                                                                                                  ])
                                                                                            ]),
                                                                                      )),
                                                                                );
                                                                              },
                                                                              context: context);
                                                                        } else {
                                                                          customSnackBar(
                                                                              context, state.ticket.requesterInfo.phone);
                                                                        }
                                                                      } else {
                                                                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                                                            content: Text(
                                                                                translation(context).checkCallRegisterFailed),
                                                                            behavior: SnackBarBehavior.floating,
                                                                            backgroundColor: Colors.red));
                                                                      }
                                                                    }
                                                                  : null,
                                                              child: state.ticket.requesterInfo.phone.isEmpty &&
                                                                      state.ticket.requesterType == 'agent'
                                                                  ? const SizedBox()
                                                                  : Container(
                                                                      decoration: BoxDecoration(
                                                                          color: state.ticket.requesterInfo.phone.isNotEmpty
                                                                              ? Colors.green
                                                                              : Colors.grey,
                                                                          borderRadius:
                                                                              const BorderRadius.all(Radius.circular(25.0))),
                                                                      width: 20,
                                                                      height: 20,
                                                                      child: const Icon(Icons.call,
                                                                          color: Colors.white, size: 12.0)),
                                                            )
                                                          ],
                                                        ),
                                                        IconButton(
                                                          icon: Icon(
                                                            Icons.edit,
                                                            color: k9E9E9E,
                                                            size: 15,
                                                          ),
                                                          onPressed: (checkDelete)
                                                              ? () async {
                                                                  if (checkPerEdit()) {
                                                                    editRequesterController.clear();
                                                                    var data2 = DialogAssignee();
                                                                    data2.buildActionRequest(
                                                                        state: state,
                                                                        context: context,
                                                                        title: translation(context).requester,
                                                                        textController2: editRequesterController);
                                                                  }
                                                                }
                                                              : null,
                                                        )
                                                      ],
                                                    ),
                                                    const SizedBox(height: 4.0),
                                                    Row(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      children: [
                                                        Text(DateCommon.formatTime(state.ticket.datecreate),
                                                            // Text(getDateTime(DateCommon.formatTime(state.ticket.datecreate)),
                                                            style: TextStyle(
                                                              fontSize: textTime,
                                                              color: k9E9E9E,
                                                            ))
                                                      ],
                                                    ),
                                                    const SizedBox(
                                                      height: 5,
                                                    ),
                                                    Text('${translation(context).category}*',
                                                        style: const TextStyle(color: k9E9E9E, fontSize: 13.0)),
                                                    InkWell(
                                                        onTap: checkDelete
                                                            ? () async {
                                                                if (checkPerEdit()) {
                                                                  if (state.selectedCategories.isNotEmpty) {
                                                                    _cubit.removeSelectedCategories();
                                                                  }
                                                                  handleOneTapCategory(state);
                                                                }
                                                              }
                                                            : null,
                                                        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                                          Expanded(
                                                              flex: 8,
                                                              child: Text(
                                                                  FunctionCommon.textCategory([
                                                                    if (state.selectedCategories.isNotEmpty)
                                                                      for (var category in state.selectedCategories) category
                                                                    else ...[
                                                                      if (state.ticket.getTicketCategory.childrenLevel1.name ==
                                                                          '')
                                                                        '-',
                                                                      if (state.ticket.getTicketCategory.childrenLevel1.name
                                                                          .isNotEmpty)
                                                                        state.ticket.getTicketCategory.childrenLevel1.name,
                                                                      if (state.ticket.getTicketCategory.childrenLevel2.name
                                                                          .isNotEmpty)
                                                                        state.ticket.getTicketCategory.childrenLevel2.name,
                                                                      if (state.ticket.getTicketCategory.childrenLevel3.name
                                                                          .isNotEmpty)
                                                                        state.ticket.getTicketCategory.childrenLevel3.name
                                                                    ]
                                                                  ]),
                                                                  style: const TextStyle(fontSize: 14.0),
                                                                  overflow: TextOverflow.ellipsis,
                                                                  maxLines: 2)),
                                                          const SizedBox(width: 5),
                                                          Container(
                                                              width: 45,
                                                              height: 40,
                                                              child: const Icon(Icons.edit, color: k9E9E9E, size: 15))
                                                        ])),
                                                    const SizedBox(height: 22),
                                                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                                      Row(children: [
                                                        // Text(
                                                        //   "${translation(context).status} ",
                                                        //   style: const TextStyle(fontSize: 13.0, color: k9E9E9E),
                                                        // ),
                                                        GestureDetector(
                                                            onTap: checkDelete
                                                                ? () {
                                                                    if (checkPerEdit()) {
                                                                      action.showDialogStatusPriority(
                                                                          context,
                                                                          translation(context).status,
                                                                          ActionPriorityChange(
                                                                            ticket: state.ticket,
                                                                            status: status,
                                                                            color: colorStatus,
                                                                          ));
                                                                    }
                                                                  }
                                                                : null,
                                                            child: inputChip(state,
                                                                color: changeColorStatus(state.ticket.status.toString()),
                                                                label: ItemStatusDetail(
                                                                    selectedRadioStatus: state.ticket.status.toString()),
                                                                icon: SizedBox()))
                                                      ]),
                                                      Row(children: [
                                                        // Text(
                                                        //   "${translation(context).priority} ",
                                                        //   style: const TextStyle(fontSize: 13.0, color: k9E9E9E),
                                                        // ),
                                                        GestureDetector(
                                                            onTap: checkDelete
                                                                ? () {
                                                                    if (checkPerEdit()) {
                                                                      action.showDialogStatusPriority(
                                                                          context,
                                                                          translation(context).priority,
                                                                          ActionPriorityChange(
                                                                              ticket: state.ticket, color: colorPriority));
                                                                    }
                                                                  }
                                                                : null,
                                                            child: inputChip(state,
                                                                color: changeColorPriority(state.ticket.priority.toString()),
                                                                label: ItemPriority(
                                                                    selectedRadioPriority: state.ticket.priority.toString()),
                                                                icon: state.ticket.priority == 0 || state.ticket.priority == -1
                                                                    ? const Icon(Icons.add_circle_outline,
                                                                        size: 15.0, color: k9E9E9E)
                                                                    : const SizedBox()))
                                                      ]),
                                                      Row(children: [
                                                        // Text(
                                                        //   "${translation(context).channel} ",
                                                        //   style: const TextStyle(fontSize: 13.0, color: k9E9E9E),
                                                        // ),
                                                        inputChip(state,
                                                            color: changeColorChannel(state.ticket.channel.toString()),
                                                            label: ItemChannelDetail(
                                                                selectedRadioChannel: state.ticket.channel.toString()),
                                                            icon: const SizedBox())
                                                      ])
                                                    ]),
                                                    const SizedBox(
                                                      height: 7,
                                                    ),
                                                    Row(
                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                        crossAxisAlignment: CrossAxisAlignment.end,
                                                        children: [
                                                          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                                            Text("${translation(context).assignee}*",
                                                                style: const TextStyle(fontSize: 13, color: k9E9E9E)),
                                                            const SizedBox(height: 8),
                                                            Row(children: [
                                                              state.ticket.getTicketAssign.fullname.isNotEmpty
                                                                  ? GestureDetector(
                                                                      onTap: checkDelete
                                                                          ? () {
                                                                              if (checkPerEdit()) {
                                                                                DialogAssignee().dialogAssigneeDetail(
                                                                                    idTicket: widget.id.toString(),
                                                                                    context: context,
                                                                                    state: state,
                                                                                    editingController:
                                                                                        textSearchAssigneeController);
                                                                              }
                                                                            }
                                                                          : null,
                                                                      child: SizedBox(
                                                                          height: 32,
                                                                          child: InputChip(
                                                                              deleteIconColor: kWhiteColor,
                                                                              shape: RoundedRectangleBorder(
                                                                                  borderRadius: BorderRadius.circular(5)),
                                                                              labelPadding:
                                                                                  const EdgeInsets.symmetric(horizontal: 3),
                                                                              label: Text(
                                                                                state.ticket.getTicketAssign.fullname,
                                                                                style: TextStyle(
                                                                                    color: kGreyTextColor, fontSize: textSmall),
                                                                              ),
                                                                              onDeleted: checkDelete
                                                                                  ? () {
                                                                                      if (checkPerEdit()) {
                                                                                        DialogAssignee().dialogAssigneeDetail(
                                                                                            state: state,
                                                                                            idTicket: widget.id.toString(),
                                                                                            context: context,
                                                                                            editingController:
                                                                                                textSearchAssigneeController);
                                                                                      }
                                                                                    }
                                                                                  : () {})))
                                                                  : SizedBox(
                                                                      height: 32,
                                                                      child: ElevatedButton(
                                                                          child: const Text('${"+ ${AppString.textAssign}"}'),
                                                                          style: ElevatedButton.styleFrom(primary: kBlueColor),
                                                                          onPressed: () {
                                                                            DialogAssignee().dialogAssigneeDetail(
                                                                                idTicket: widget.id.toString(),
                                                                                state: state,
                                                                                context: context,
                                                                                editingController: textSearchAssigneeController);
                                                                          }))
                                                            ])
                                                          ]),
                                                          InkWell(
                                                              child: Padding(
                                                                padding: const EdgeInsets.all(4.0),
                                                                child: Text(translation(context).seemore,
                                                                    style: TextStyle(
                                                                        color: Colors.blue,
                                                                        fontSize: textSeemore,
                                                                        fontWeight: FontWeight.w500)),
                                                              ),
                                                              onTap: () {
                                                                ArgSeemore argument = ArgSeemore(
                                                                    id: widget.id.toString(),
                                                                    checkPer: auth.IsEdit('timeline'),
                                                                    label: state.ticket.getTicketLabel.name,
                                                                    is_isdelete: state.ticket.isDeleted,
                                                                    tag: state.ticket.tags);
                                                                Navigator.pushNamed(context, RoutePaths.screen_ticketSeemore,
                                                                        arguments: argument)
                                                                    .then((data) async {
                                                                  await _cubit.fetchTicket(
                                                                      refresh: false, id: widget.id.toString());
                                                                });

                                                                // Navigator.push(
                                                                //     context,
                                                                //     MaterialPageRoute(
                                                                //         builder: (_) => BlocProvider.value(
                                                                //             value:
                                                                //                 BlocProvider.of<TicketsCubit>(
                                                                //                     context),
                                                                //             child: SeemoreScreen(
                                                                //                 checkPer:
                                                                //                     auth.IsEdit('timeline'),
                                                                //                 id: widget.id.toString()))

                                                                //         // SeemoreScreen();
                                                                //         ));
                                                              })
                                                        ]),
                                                    const SizedBox(height: 10)
                                                  ]))
                                        ])),
                                    if (state.ticket.getTicketsDetail.isNotEmpty)
                                      Visibility(
                                        visible: !state.isVisible,
                                        child: Container(
                                            color: kWhiteColor,
                                            padding: const EdgeInsets.only(left: 15.0, right: 15.0, top: 22.0),
                                            child: ItemComment(
                                              date: state.ticket.getTicketsDetail.first.dateCreate,
                                              private: state.ticket.getTicketsDetail.first.private,
                                              image: state.ticket.getTicketsDetail.first.getTicketCreator != null
                                                  ? state.ticket.getTicketsDetail.first.getTicketCreator.path
                                                  : "",
                                              name: state.ticket.getTicketsDetail.first.getTicketCreator.fullname.toString(),
                                              file: state.ticket.getTicketsDetail.first.attaments,
                                              title: state.ticket.getTicketsDetail.first.content.toString(),
                                              audio: state.ticket.getTicketsDetail.first.audio,
                                              tag_content: state.ticket.getTicketsDetail.first.tag_content,
                                            )),
                                      ),
                                    state.ticket.getTicketsDetail.length > 2
                                        ? Container(
                                            color: kWhiteColor,
                                            padding: EdgeInsets.symmetric(
                                              vertical: 0.5,
                                              horizontal: MediaQuery.of(context).size.width * 0.1,
                                            ),
                                            child: Visibility(
                                              visible: !state.isVisible,
                                              child: InkWell(
                                                onTap: () {
                                                  // setState(() {
                                                  //   isVisible = !isVisible;
                                                  // });
                                                  _cubit.changeVisible(payload: !state.isVisible);
                                                },
                                                child: Stack(children: [
                                                  Container(
                                                      decoration: BoxDecoration(
                                                    color: kWhiteColor,
                                                    border: Border.all(color: const Color.fromARGB(255, 168, 168, 168)),
                                                  )),
                                                  Container(
                                                    padding: const EdgeInsets.only(left: 10.0, bottom: 5.0, top: 5.0),
                                                    child: CircleAvatar(
                                                      radius: 16.0,
                                                      backgroundColor: kD9D9D9,
                                                      child: Text(
                                                        '${state.ticket.getTicketsDetail.length - 2}',
                                                        style: const TextStyle(fontSize: 13.0, color: Colors.black),
                                                      ),
                                                    ),
                                                  )
                                                ], alignment: AlignmentDirectional.centerStart),
                                              ),
                                            ),
                                          )
                                        : Container(
                                            color: kWhiteColor,
                                            height: 15.0,
                                          ),
                                    if (state.ticket.getTicketsDetail.isNotEmpty)
                                      Visibility(
                                          visible: state.isVisible,
                                          child: Container(
                                              color: kWhiteColor,
                                              padding: const EdgeInsets.only(
                                                left: 4.0,
                                                right: 4.0,
                                                top: 10.0,
                                                bottom: 12.0,
                                              ),
                                              child: ListView.builder(
                                                //reverse: true,
                                                shrinkWrap: true,
                                                physics: const NeverScrollableScrollPhysics(),
                                                itemBuilder: (context, index) {
                                                  var item = state.ticket.getTicketsDetail[index];
                                                  return Container(
                                                      padding: const EdgeInsets.only(top: 10.0, left: 10.0, right: 10.0),
                                                      child: Column(children: [
                                                        ItemComment(
                                                            date: item.dateCreate,
                                                            private: item.private,
                                                            name: item.getTicketCreator.fullname.toString(),
                                                            title: item.content.toString(),
                                                            image: item.getTicketCreator != null
                                                                ? item.getTicketCreator.path.toString()
                                                                : "",
                                                            file: item.attaments,
                                                            audio: item.audio,
                                                            tag_content: item.tag_content),
                                                      ]));
                                                },
                                                itemCount: state.ticket.getTicketsDetail.length,
                                              ))),
                                    if (state.ticket.getTicketsDetail.isNotEmpty)
                                      Visibility(
                                          visible: !state.isVisible,
                                          child: Container(
                                            color: kWhiteColor,
                                            padding: const EdgeInsets.only(left: 15.0, right: 15.0, bottom: 20.0),
                                            child: state.ticket.getTicketsDetail.length == 1
                                                ? Container()
                                                : ItemComment(
                                                    date: state.ticket.getTicketsDetail.last.dateCreate,
                                                    private: state.ticket.getTicketsDetail.last.private,
                                                    image: state.ticket.getTicketsDetail.last.getTicketCreator != null
                                                        ? state.ticket.getTicketsDetail.last.getTicketCreator.path.toString()
                                                        : "",
                                                    name: state.ticket.getTicketsDetail.last.getTicketCreator.fullname.toString(),
                                                    file: state.ticket.getTicketsDetail.last.attaments,
                                                    title: state.ticket.getTicketsDetail.last.content.toString(),
                                                    audio: state.ticket.getTicketsDetail.last.audio,
                                                    tag_content: state.ticket.getTicketsDetail.last.tag_content),
                                          ))
                                  ])
                                ])),
                        if (state.isVisible && state.ticket.getTicketsDetail.length > 2)
                          Positioned(
                              bottom: 0.1,
                              right: 0.1,
                              child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                                GestureDetector(
                                    onTap: () {
                                      print('data visible ${state.isVisible}');
                                      _cubit.changeVisible(payload: !state.isVisible);
                                    },
                                    child: Container(
                                        padding: const EdgeInsets.only(bottom: 8.0, right: 12.0),
                                        child: Row(
                                          children: [
                                            // Text(translation(context).collapse, style: const TextStyle(fontWeight: FontWeight.bold)),
                                            RotationTransition(
                                              turns: const AlwaysStoppedAnimation(135 / 360),
                                              child: CircleAvatar(
                                                child: const Icon(
                                                  FontAwesomeIcons.downLeftAndUpRightToCenter,
                                                  size: 18.0,
                                                ),
                                                backgroundColor: kThemeApp.withOpacity(0.77),
                                              ),
                                            ).animate(effects: [FadeEffect(duration: 1000.milliseconds)])
                                          ],
                                        )))
                              ])),
                      ],
                    )),
                    buildBottom(),
                  ],
                )),
            if (state.ticketStatus == StatusDetail.loadingImage) loadingWidget(title: translation(context).loading),
            if (state.checkLoad == true)
              Container(
                  color: Colors.black.withOpacity(.5),
                  child: Center(
                      child: AlertDialog(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                          title: Text(translation(context).updateTicket),
                          actions: [
                            TextButton(
                                child: Text(translation(context).cancel),
                                onPressed: () {
                                  _cubit.closeAlert();
                                }),
                            TextButton(
                                child: Text(translation(context).update),
                                onPressed: () => [_cubit.actionAlertUpdate(), _cubit.closeAlert()])
                          ],
                          content: SizedBox(child: Text(translation(context).alertTitleUpdateTicket))))),
          ]);
        });
  }

  bool isConnected() {
    return !(MifoneService.instance.getStateRegistered().contains("RegistrationStateEnum.REGISTRATION_FAILED") ||
        MifoneService.instance.getStateRegistered().contains("RegistrationStateEnum.NONE") ||
        MifoneService.instance.getStateRegistered().contains("RegistrationStateEnum.UNREGISTERED"));
  }

//lock refresh
  void handelRefresh(TicketDetailState state) {
    _cubit.fetchTicket(id: widget.id.toString());
    _cubit.getCategorysCubit(idParent: 0);
    _cubit.isSend(valueNew: state.isSend = false);
  }

  _buildAppbar(BuildContext context) {
    return BlocBuilder<TicketDetailCubit, TicketDetailState>(
        bloc: _cubit,
        builder: (context, state) {
          return SizedBox(
              height: MediaQuery.of(context).size.height * 0.07,
              child: Row(
                  // key: UniqueKey(),
                  children: [
                    Expanded(
                        flex: 6,
                        child: Row(children: [
                          Text(state.ticket.ticketId, style: TextStyle(fontWeight: FontWeight.bold, fontSize: textMedium)),
                          for (var i in widget.types) FunctionCommon().buildItem(i)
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
                                    return CupertinoAlertDialog(
                                        title: const Text('List of people watching'),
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
                                              children: [for (var i in state.dataIsView) Text(i)],
                                            )));
                                  });
                            },
                          )).animate(effects: [
                        FadeEffect(duration: 1.5.seconds)
                        // ScaleEffect(begin: Offset.zero,end:Offset(1,1),),
                      ]),
                    Flexible(
                        child: Stack(children: [
                      IconButton(
                          padding: EdgeInsets.zero,
                          // alignment: Alignment.centerRight,
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              if (state.isSend == true) {
                                handleSubmited(state);
                              }
                            }
                          },
                          icon: SvgPicture.asset(AppString.sendIcon, height: 22.0, width: 22.0, color: kWhiteColor)),
                      if (state.isSend == true)
                        Positioned(
                            top: 12.0,
                            left: 18.0,
                            child: Container(
                                decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(10.0)),
                                height: 8.0,
                                width: 8.0))
                    ])),
                    Expanded(flex: 1, child: BlocProvider.value(value: _cubit, child: _popupMenu(context)))
                  ]));
        });
  }

  _buildActionCon(BuildContext context) {
    return showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.black45,
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (BuildContext buildContext, Animation animation, Animation secondaryAnimation) {
          return Center(
            child: Container(
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(15.0)),
                color: kBackGroundParentChild,
              ),
              width: MediaQuery.of(context).size.width - 40,
              height: MediaQuery.of(context).size.height * 0.53,
              padding: const EdgeInsets.all(20),
              child: DefaultTextStyle(
                style: const TextStyle(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildItemParentChild(context),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(children: [
                          index != null && index! % 3 == 0
                              ? GestureDetector(
                                  child: _buildConTicket(
                                      'Solved',
                                      '#1445',
                                      '55 minutes ago',
                                      'Cuộc gọi nhỡ tờ số điện thoại 0987132111',
                                      'Chỉ định xử lí:',
                                      'Mặc định/Nguyễn Hằng',
                                      kSolvedStatus),
                                  onTap: () {
                                    Navigator.pop(context);
                                    // ScaffoldMessenger.of(context).showSnackBar(
                                    //     const SnackBar(
                                    //         content:
                                    //             Text('Hello i am Snackbar')));
                                  },
                                )
                              : Column(children: [
                                  _buildConTicket('Open', '#1992', '31 minutes ago', 'Tư vấn chăm sóc khách hàng',
                                      'Chỉ định xử lí:', 'Mặc định/Ngọc Thùy', kOpenStatus),
                                  _buildConTicket(
                                      'Pending',
                                      '#1992',
                                      '44 minutes ago',
                                      'Chăm sóc khách hàng của doanh nghiệp và dịch vụ, vexere ,tân cảng và một số doanh nghiệp khác',
                                      'Chỉ định xử lí:',
                                      'Mặc định/Hiếu Hồ',
                                      kPendingStatus),
                                  _buildConTicket('Open', '#1992', '28 minutes ago', 'Tư vấn chăm sóc khách hàng',
                                      'Chỉ định xử lí:', 'Mặc định/Ngọc Thùy', kOpenStatus)
                                ]),
                        ]),
                      ),
                    )
                  ],
                ),
              ),
            ),
          );
        });
  }

  _buildConTicket(String status, String id, String minutes, String title, String action, String nameAssignee, Color color) {
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 5.0),
        child: Container(
            decoration: const BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(10.0)), color: kE7E7E7),
            child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Container(
                      width: MediaQuery.of(context).size.width * 0.135,
                      color: color,
                      child: Center(child: Text(status, style: TextStyle(color: Colors.white, fontSize: textMiniSmall))),
                      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
                    ),
                    Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: DefaultTextStyle(
                            style: const TextStyle(),
                            child: Text(id, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)))),
                    Padding(
                        padding: const EdgeInsets.only(left: 12.0),
                        child: DefaultTextStyle(
                            style: const TextStyle(),
                            child: Text(minutes,
                                style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 12.0, color: kAppBar))))
                  ]),
                  Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10.0),
                      child: DefaultTextStyle(
                          style: const TextStyle(),
                          child: Text(title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.w500, color: k009C50)))),
                  Row(children: [
                    Padding(
                        padding: const EdgeInsets.only(right: 10.0),
                        child: DefaultTextStyle(
                            style: const TextStyle(), child: Text(action, style: const TextStyle(color: kAppBar)))),
                    DefaultTextStyle(
                        style: const TextStyle(),
                        child: Text(nameAssignee, style: const TextStyle(fontWeight: FontWeight.w500, color: k242424)))
                  ])
                ]))));
  }

  final ValueNotifier<List<Datas2>> merges = ValueNotifier<List<Datas2>>([]);
  final ValueNotifier<Datas2> selected = ValueNotifier<Datas2>(const Datas2.empty());
  final ValueNotifier<List<Datas2>> links = ValueNotifier<List<Datas2>>([]);
  final ValueNotifier<Datas2> selectedLink = ValueNotifier<Datas2>(const Datas2.empty());

  Widget buildMerge(BuildContext context, TicketDetailState state) {
    return BlocBuilder<TicketDetailCubit, TicketDetailState>(builder: (context, state) {
      return StatefulBuilder(builder: (context, setState) {
        return ValueListenableBuilder(
            valueListenable: merges,
            builder: (context, value, child) {
              print("values $value");
              return Center(
                  child: Container(
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(15.0)),
                        color: kBackGroundParentChild,
                      ),
                      width: MediaQuery.of(context).size.width - 40,
                      height: MediaQuery.of(context).size.height * 0.7,
                      padding: const EdgeInsets.all(20),
                      child: DefaultTextStyle(
                          style: const TextStyle(),
                          child: Material(
                              child: Container(
                                  color: kBackGroundParentChild,
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Align(
                                            alignment: Alignment.centerLeft,
                                            child: IconButton(
                                                icon: const Icon(Icons.keyboard_backspace_rounded),
                                                onPressed: () {
                                                  Navigator.pop(context);
                                                }),
                                          ),
                                        ),
                                        Flexible(
                                          flex: 2,
                                          child: Text("${translation(context).mergeTicket} ${state.ticket.ticketId}",
                                              textAlign: TextAlign.center,
                                              style: TextStyle(fontWeight: FontWeight.w500, fontSize: textMedium)),
                                        ),
                                        merges.value.length > 1
                                            ? Expanded(
                                                child: Align(
                                                  alignment: Alignment.centerRight,
                                                  child: TextButton(
                                                      child: Text(translation(context).merge,
                                                          style: const TextStyle(
                                                              fontSize: 16.0,
                                                              decoration: TextDecoration.underline,
                                                              color: kBlueColor),
                                                          textAlign: TextAlign.center),
                                                      onPressed: () {
                                                        if (selected.value.id == 0) {
                                                          _cubit.alertSelectMerge(false);
                                                        } else {
                                                          if (merges.value.length >= 2) {
                                                            _cubit.changeSizeTicketMerge(true);
                                                            showDialog(
                                                              context: context,
                                                              barrierDismissible: false,
                                                              builder: (context) {
                                                                return buildDialogMerge(value, context, state);
                                                              },
                                                            ).then((value) {
                                                              // Navigator.of(context)
                                                              //     .pop();
                                                            });
                                                          } else {
                                                            _cubit.changeSizeTicketMerge(false);
                                                          }
                                                        }
                                                      }).animate(
                                                    effects: [
                                                      FadeEffect(duration: 1.0.seconds),
                                                      // ScaleEffect(begin: Offset.zero,end:Offset(1,1),),
                                                    ],
                                                  ),
                                                ),
                                              )
                                            : Expanded(child: SizedBox())
                                      ],
                                    ),
                                    // Padding(
                                    //   padding:
                                    //       const EdgeInsets.only(top: 10.0),
                                    //   child: Row(
                                    //     children: [
                                    //       Container(
                                    //         width: 140.0,
                                    //         margin:
                                    //             const EdgeInsets.symmetric(
                                    //                 vertical: 5.0),
                                    //         decoration: BoxDecoration(
                                    //             border: Border.all(
                                    //                 color: Colors.black,
                                    //                 width: 1.0)),
                                    //         child:
                                    //             DropdownButtonHideUnderline(
                                    //                 child: DropdownButton2(
                                    //           hint: Padding(
                                    //             padding:
                                    //                 const EdgeInsets.only(
                                    //                     left: 5.0),
                                    //             child: Text(
                                    //               AppString.textRequester,
                                    //               style: TextStyle(
                                    //                 fontSize: 12.0,
                                    //                 color: Theme.of(context)
                                    //                     .hintColor,
                                    //               ),
                                    //             ),
                                    //           ),
                                    //           items: itemsRequester
                                    //               .map((itemm) =>
                                    //                   DropdownMenuItem<
                                    //                       String>(
                                    //                     value: itemm,
                                    //                     child: SizedBox(
                                    //                       width: MediaQuery.of(
                                    //                                   context)
                                    //                               .size
                                    //                               .width *
                                    //                           0.15,
                                    //                       child: Text(
                                    //                         itemm,
                                    //                         style:
                                    //                             const TextStyle(
                                    //                           fontSize:
                                    //                               13.0,
                                    //                         ),
                                    //                       ),
                                    //                     ),
                                    //                   ))
                                    //               .toList(),
                                    //           value: selectedValue,
                                    //           onChanged: (value) {
                                    //             setState(() {
                                    //               selectedValue =
                                    //                   value as String;
                                    //             });
                                    //           },
                                    //           buttonHeight: 25.0,
                                    //           itemHeight: 35.0,
                                    //         )),
                                    //       ),
                                    //       Container(
                                    //         width: 180.0,
                                    //         margin: const EdgeInsets.only(
                                    //             bottom: 5.0,
                                    //             top: 5.0,
                                    //             left: 5.0),
                                    //         decoration: BoxDecoration(
                                    //             border: Border.all(
                                    //                 color: Colors.black,
                                    //                 width: 1.0)),
                                    //         child:
                                    //             DropdownButtonHideUnderline(
                                    //                 child: DropdownButton2(
                                    //           hint: Container(
                                    //             padding:
                                    //                 const EdgeInsets.only(
                                    //                     left: 0),
                                    //             child: Text(
                                    //               'Nguyễn Thị Thu Thảo',
                                    //               overflow:
                                    //                   TextOverflow.ellipsis,
                                    //               style: TextStyle(
                                    //                 fontSize: 12.0,
                                    //                 color: Theme.of(context)
                                    //                     .hintColor,
                                    //               ),
                                    //             ),
                                    //           ),
                                    //           items: itemsName
                                    //               .map((itemm) =>
                                    //                   DropdownMenuItem<
                                    //                       String>(
                                    //                     value: itemm,
                                    //                     child: SizedBox(
                                    //                       width: MediaQuery.of(
                                    //                                   context)
                                    //                               .size
                                    //                               .width *
                                    //                           0.28,
                                    //                       child: Text(
                                    //                         itemm,
                                    //                         style:
                                    //                             const TextStyle(
                                    //                           fontSize:
                                    //                               13.0,
                                    //                         ),
                                    //                       ),
                                    //                     ),
                                    //                   ))
                                    //               .toList(),
                                    //           value: selectedValue,
                                    //           onChanged: (value) {
                                    //             setState(() {
                                    //               selectedValue =
                                    //                   value as String;
                                    //             });
                                    //           },
                                    //           buttonHeight: 25.0,
                                    //           itemHeight: 45.0,
                                    //         )),
                                    //       ),
                                    //     ],
                                    //   ),
                                    // ),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 15.0),
                                      child: Divider(thickness: 1.0, color: Colors.black),
                                    ),
                                    SizedBox(
                                        height: 30.0,
                                        child: Row(
                                          children: [
                                            Checkbox(
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.0)),
                                              side: const BorderSide(color: Colors.grey),
                                              checkColor: Colors.white,
                                              value: checkboxContent,
                                              activeColor: Colors.green,
                                              // activeColor: Colors.white,
                                              onChanged: (data) {
                                                setState(() {
                                                  checkboxContent = data!;
                                                  print("CHECKBOX $checkboxContent");
                                                });
                                              },
                                            ),
                                            Text(translation(context).getAllContentOfTicket,
                                                style: const TextStyle(fontWeight: FontWeight.w500)),
                                          ],
                                        )),
                                    SizedBox(
                                      height: 30.0,
                                      child: Row(
                                        children: [
                                          Checkbox(
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.0)),
                                            side: const BorderSide(color: Colors.grey),
                                            checkColor: Colors.white,
                                            value: checkboxEvent,
                                            activeColor: Colors.green,
                                            onChanged: (data) {
                                              setState(() {
                                                checkboxEvent = data!;
                                                print("checkboxEvent$checkboxEvent");
                                              });
                                            },
                                          ),
                                          Text(translation(context).getAllEventOfTicket,
                                              style: const TextStyle(fontWeight: FontWeight.w500)),
                                        ],
                                      ),
                                    ),
                                    value.isNotEmpty
                                        ? Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                                // InputChip(
                                                // onDeleted: () {},
                                                // onPressed: () {},
                                                // label:
                                                if (state.alertSelectMerge == false)
                                                  Padding(
                                                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                                                      child: RichText(
                                                          text: TextSpan(
                                                              text: '* ',
                                                              style:
                                                                  const TextStyle(fontWeight: FontWeight.bold, color: kredAccent),
                                                              children: <TextSpan>[
                                                            TextSpan(
                                                                text: translation(context).alertSelectMainTicket,
                                                                style: TextStyle(
                                                                    fontWeight: FontWeight.bold,
                                                                    color:
                                                                        state.alertSelectMerge == true ? kBlackColor : kRedColor))
                                                          ]))),
                                                // if (state
                                                //         .alertSelectMerge ==
                                                //     false)
                                                //   const Row(
                                                //     mainAxisSize:
                                                //         MainAxisSize.min,
                                                //     children: [
                                                //       Icon(
                                                //         size: 18,
                                                //         Icons
                                                //             .warning_rounded,
                                                //         color: kRedColor,
                                                //       ),
                                                //       Text(
                                                //           "\tXin hãy chọn 1 phiếu chính",
                                                //           style: TextStyle(
                                                //               fontWeight:
                                                //                   FontWeight
                                                //                       .bold,
                                                //               color:
                                                //                   kRedColor))
                                                //     ],
                                                //   ),
                                                // child: Text(
                                                //     "Chọn phiếu chính",
                                                //     style: TextStyle(
                                                //         fontWeight:
                                                //             FontWeight
                                                //                 .w500))),
                                                // backgroundColor: Colors.green[100],
                                                // )
                                                // ,
                                                // state.sizeTicketMerge == true
                                                //     ? const SizedBox()
                                                //     : Text('\t\t${translation(context).selectOneTicket}', style: const TextStyle(color: kredAccent)),
                                                Container(
                                                  alignment: Alignment.centerLeft,
                                                  child: ValueListenableBuilder(
                                                      valueListenable: selected,
                                                      builder: (context, values, child) {
                                                        return Wrap(children: [
                                                          for (var i in value)
                                                            Padding(
                                                                padding: const EdgeInsets.only(right: 8.0),
                                                                child: InputChip(
                                                                        selectedColor: kThemeApp,
                                                                        label: Text('${i.ticketId}'),
                                                                        onPressed: () {
                                                                          selected.value = i;
                                                                          _cubit.alertSelectMerge(true);
                                                                        },
                                                                        selected: values == i)
                                                                    .animate(effects: [FadeEffect(duration: 300.ms)]))
                                                        ]);
                                                      }),
                                                ),
                                              ])
                                        : Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                                            child: Text(translation(context).alertSelectMainTicketInList,
                                                style: const TextStyle(fontWeight: FontWeight.w500)),
                                          ),
                                    Flexible(
                                        child: (state.tickets != const Datas1.empty())
                                            ? ListView.builder(
                                                padding: EdgeInsets.zero,
                                                itemBuilder: (context, index) {
                                                  var indexes = state.tickets.data[index];
                                                  // return Text(state.tickets.data[index].title);
                                                  return ItemMerge(
                                                      data: indexes,
                                                      selected: value.contains(indexes),
                                                      onTap: () {
                                                        handleActionMerge(merges, indexes, value, state);
                                                        merges.value.length >= 2
                                                            ? _cubit.changeSizeTicketMerge(true)
                                                            : _cubit.changeSizeTicketMerge(false);
                                                      });
                                                },
                                                itemCount: state.tickets.data.length,
                                                shrinkWrap: true,
                                              )
                                            : Center(child: Text(translation(context).emptyData)))
                                  ]))))));
            });
      });
    });
  }

  AlertDialog buildDialogMerge(List<Datas2> value, BuildContext context, TicketDetailState state) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      title: Text(translation(context).mergeTicket),
      content: Text(translation(context).alertMergeTicket),
      actions: [
        TextButton(
            child: Text(translation(context).submit),
            onPressed: () async {
              _cubit.onMergeTicket(value, checkboxContent, checkboxEvent, selected.value).then((value) {
                Navigator.of(context).pop();
                if (state.ticket.id == selected.value.id) {
                  Navigator.of(context).pop();
                  _cubit.fetchTicket(refresh: false, id: widget.id.toString());
                } else {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                }
                FocusScope.of(context).unfocus();
              }).onError((error, stackTrace) {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              });
            }),
        TextButton(
            child: Text(translation(context).cancel),
            onPressed: () {
              Navigator.of(context).pop();
            })
      ],
    );
  }

  handleActionMerge(ValueNotifier<List<Datas2>> dataInt, Datas2 indexs, List<Datas2> value, TicketDetailState state) {
    var list = dataInt.value.toList();
    String idTicket = state.ticket.ticketId.replaceAll("#", "");
    int idTickets = int.parse(idTicket);

    if (value.contains(indexs)) {
      list.remove(indexs);
      if (selected.value == indexs) {
        selected.value = const Datas2.empty();
        // _cubit.alertSelectMerge(false);
      }
      print('ID select remove ${indexs}');
    } else {
      list.add(indexs);
      _cubit.alertSelectMerge(true);
      print('ID select add ${indexs}');
    }
    dataInt.value = list;
    for (var i in list) {
      if (i.ticketId == idTickets) {
        (selected.value = i);
        _cubit.alertSelectMerge(true);
      }
    }
    print("ID list $list");
  }

  onTapInputLink(ValueNotifier<List<Datas2>> dataInt, Datas2 indexs, List<Datas2> value, TicketDetailState state) {
    var list = dataInt.value.toList();
    if (value.contains(indexs)) {
      list.remove(indexs);
      print('ID select remove ${indexs}');
    }
    if (list.isEmpty) {
      _cubit.alertSelectMerge(false);
    }
    dataInt.value = list;
  }

  handleActionLink(ValueNotifier<List<Datas2>> dataInt, Datas2 indexs, List<Datas2> value, TicketDetailState state) {
    var list = dataInt.value.toList();

    if (value.contains(indexs)) {
      list.remove(indexs);
      if (selectedLink.value == indexs) {
        selectedLink.value = const Datas2.empty();
        // _cubit.alertSelectMerge(false);
      }
      print('ID select remove ${indexs}');
    } else {
      list.add(indexs); //selected.value=indexs;
      selectedLink.value = indexs;
      _cubit.alertSelectMerge(true);
      print('ID select add ${indexs}');
    }
    if (list.isEmpty) {
      _cubit.alertSelectMerge(false);
    }
    dataInt.value = list;
    print("ID list $list");
  }

  _buildItemParentChild(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
        AppString.textParentChildRelationship,
        style: TextStyle(
          color: Colors.black,
          decoration: TextDecoration.none,
          fontWeight: FontWeight.bold,
          fontSize: textLarge,
        ),
      ),
      const Divider(
        color: Colors.black,
        thickness: 1.0,
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: 8.0, top: 5.0),
        child: index != null && index! % 3 == 0
            ? Text(
                AppString.textParentticket,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: textMedium,
                  fontWeight: FontWeight.w500,
                  decoration: TextDecoration.none,
                ),
              )
            : Text(
                '3 Child ticket',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: textMedium,
                  fontWeight: FontWeight.w500,
                  decoration: TextDecoration.none,
                ),
              ),
      ),
    ]);
  }

  _dialogtextformfield(BuildContext context, TicketDetailState state) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
              backgroundColor: kF4F4F4,
              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
              insetPadding: const EdgeInsets.only(top: 10, bottom: 10, left: 10, right: 10),
              title: Text(translation(context).subject),
              content: TextFormField(
                onChanged: (value) {
                  if (value.isEmpty) {
                    _cubit.isSend(valueNew: false);
                    _cubit.changeUpdate(isUpdateTitle: false);
                  } else {
                    _cubit.isSend(valueNew: true);
                    _cubit.changeUpdate(isUpdateTitle: true);
                    _cubit.changeTitle(value);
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
                          _cubit.changeTitle(state.ticket.title);
                          Navigator.pop(context);
                        },
                        child: Text(translation(context).cancel,
                            style: TextStyle(color: kBlueColor, fontWeight: FontWeight.bold, fontSize: textSmall)))),
                Padding(
                    padding: const EdgeInsets.only(right: 25, bottom: 15),
                    child: GestureDetector(
                        onTap: () {
                          // _onSearchChanged(state, edittitleController.text);
                          // _cubit.updateTicketCubit2(
                          //     data: edittitleController.text, id: state.ticket.id);
                          Navigator.pop(context);
                        },
                        child: Text(translation(context).submit,
                            style: TextStyle(color: kBlueColor, fontWeight: FontWeight.bold, fontSize: textSmall))))
              ]);
        });
  }

  checkPerEdit() {
    return auth.IsEdit('timeline');
  }

  checkPerDelete() {
    return auth.IsDelete('timeline');
  }

  bool callAPI = false;

  void handleOneTapCategory(TicketDetailState state) async {
    if (callAPI == false) {
      try {
        callAPI = true;
        List<NestedCategoryItem> list = await _cubit.getCategorysCubit();
        List<NestedCategoryItem> nestedMenuItems = list;
        // ignore: use_build_context_synchronously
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
          itemBuilder: (context) => [
            if (state.ticket.isDeleted == 0 && checkPerDelete())
              PopupMenuItem(
                  onTap: () {
                    // Navigator.pop(context);
                    Future(() => showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                            title: Text(translation(context).alertDeleteTicket),
                            content: SingleChildScrollView(
                              child: ListBody(children: [
                                Text(translation(context).alertTitleDeleteTicket),
                              ]),
                            ),
                            actions: [
                              ElevatedButton(
                                style: ButtonStyle(
                                  backgroundColor: MaterialStateProperty.resolveWith((states) {
                                    // If the button is pressed, return grey, else  green
                                    // if (states.contains(MaterialState.pressed)) {
                                    //   return Colors.grey;
                                    // }
                                    return Colors.green;
                                  }),
                                ),
                                child: Text(
                                  translation(context).delete,
                                  style: const TextStyle(color: Colors.black),
                                ),
                                onPressed: () async {
                                  Navigator.pop(context);
                                  await _cubit.removeTicket(id: state.ticket.id);
                                },
                              ),
                              ElevatedButton(
                                style: ButtonStyle(
                                  backgroundColor: MaterialStateProperty.resolveWith((states) {
                                    if (states.contains(MaterialState.pressed)) {
                                      return Colors.green;
                                    }
                                    return Colors.grey[200];
                                  }),
                                ),
                                child: Text(
                                  translation(context).cancel,
                                  style: const TextStyle(color: Colors.black),
                                ),
                                onPressed: () {
                                  //     datas.remove();
                                  // setState(() {});
                                  // });
                                  Navigator.pop(context);
                                },
                              ),
                            ],
                          );
                        }));
                  },
                  value: 1,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(FontAwesomeIcons.trash, color: Colors.red, size: 14.0),
                      const SizedBox(width: 8.0),
                      Text(translation(context).delete, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w500)),
                    ],
                  )),
            PopupMenuItem(
              onTap: () {
                Future(
                  () {
                    return showGeneralDialog<List<int>>(
                        context: context,
                        barrierDismissible: true,
                        barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
                        barrierColor: Colors.black45,
                        transitionDuration: const Duration(milliseconds: 200),
                        pageBuilder: (BuildContext buildContext, Animation animation, Animation secondaryAnimation) {
                          return BlocProvider.value(value: _cubit, child: buildMerge(context, state));
                        }).then((value) {
                      onResetMerge();

                      _cubit.refreshChangeFistItemMerge(data: true);
                      _cubit.refreshChangeFistItemMerge();

                      // Future.delayed(Duration(seconds: 2), () {
                      //   _cubit.fetchTicket(refresh: false, id: widget.id
                      //       .toString());
                      //   print("reload");
                      // });
                    });
                    // BlocProvider.value(
                    //     value: _cubit, child: _buildActionMerge(context));
                  },
                );
              },
              // : () {
              //     // Future(() {
              //     //   showDialog(
              //     //     context: context,
              //     //     builder: (context) {
              //     //       return loadingWidget(
              //     //         title: 'loading',
              //     //       );
              //     //     },
              //     //   );
              //     //   Future.delayed(const Duration(milliseconds: 500), () {
              //     //     Navigator.of(context).pop();
              //     //   });
              //     // });
              //   },
              value: 2,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset('assets/images/merge.png', width: 14.0, height: 14.0),
                  const SizedBox(width: 8.0),
                  Text(
                    translation(context).merge,
                    style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            if (state.ticket.isDeleted != 1)
              PopupMenuItem(
                value: 3,
                onTap: () {
                  Future(
                    () {
                      return showGeneralDialog<List<int>>(
                          context: context,
                          barrierDismissible: true,
                          barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
                          barrierColor: Colors.black45,
                          transitionDuration: const Duration(milliseconds: 200),
                          pageBuilder: (BuildContext buildContext, Animation animation, Animation secondaryAnimation) {
                            return BlocProvider.value(value: _cubit, child: _buildLink(context));
                          }).then((value) {
                        onResetLink();
                        // _cubit.fetchTicket(refresh: false, id: widget.id.toString());
                        print("reload");
                      });
                      // BlocProvider.value(
                      //     value: _cubit, child: _buildActionMerge(context));
                    },
                  );
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(FontAwesomeIcons.link, size: 14, color: kBlackColor),
                    SizedBox(width: 8.0),
                    Text(
                      translation(context).link,
                      style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            if (state.ticket.isDeleted == 1)
              PopupMenuItem(
                onTap: () async {
                  Future(() => showDialog(
                      context: context,
                      builder: (BuildContext contextt) {
                        return AlertDialog(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                          title: Text(translation(context).restoreTicket),
                          content: SingleChildScrollView(
                            child: ListBody(children: [
                              Text(translation(context).titleRestoreTicket),
                            ]),
                          ),
                          actions: [
                            ElevatedButton(
                              style: ButtonStyle(
                                backgroundColor: MaterialStateProperty.resolveWith((states) {
                                  // If the button is pressed, return green, otherwise blue
                                  // if (states.contains(MaterialState.pressed)) {
                                  //   return Colors.green;
                                  // }
                                  return Colors.green;
                                }),
                              ),
                              child: const Text(
                                'Ok',
                                style: TextStyle(color: Colors.black),
                              ),
                              onPressed: () async {
                                Navigator.pop(context);
                                await _cubit.restoreTicket(state.ticket.id).then((value) {
                                  _cubit.onRestoreTicket();
                                });
                              },
                            ),
                            ElevatedButton(
                              style: ButtonStyle(
                                backgroundColor: MaterialStateProperty.resolveWith((states) {
                                  if (states.contains(MaterialState.pressed)) {
                                    return Colors.green;
                                  }
                                  return Colors.grey[200];
                                }),
                              ),
                              child: const Text(
                                AppString.textCancel,
                                style: TextStyle(color: Colors.black),
                              ),
                              onPressed: () {
                                //     datas.remove();
                                // setState(() {});
                                // });
                                Navigator.pop(context);
                              },
                            ),
                          ],
                        );
                      }));
                },
                value: 2,
                child: const Text(
                  'Restore',
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
                ),
              ),
            // if (widget.indexx != null && widget.indexx! % 2 == 0)
            //   const PopupMenuItem(
            //     value: 2,
            //     child: Text(
            //       AppString.textParentChild,
            //       style:
            //           TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
            //     ),
            //   )
          ],
          icon: const Icon(Icons.more_vert_rounded, color: kWhiteColor),
          offset: const Offset(40, 50.0),
        );
      },
    );
  }

  void onResetMerge() {
    _cubit.alertSelectMerge(false);
    _cubit.changeSizeTicketMerge(true);
    merges.value = [];
    selected.value = const Datas2.empty();
  }

  void onResetLink() {
    links.value = [];
    selectedLink.value = const Datas2.empty();
  }

  Widget _buildLink(BuildContext context) {
    return Center(child: BlocBuilder<TicketDetailCubit, TicketDetailState>(builder: (context, state) {
      return Container(
        margin: const EdgeInsets.only(top: 10),
        width: MediaQuery.of(context).size.width - 40,
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(15.0)), color: kBackGroundParentChild),
        child: DefaultTextStyle(
            child: Material(
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(15.0)),
                ),
                child: ValueListenableBuilder(
                    valueListenable: links,
                    builder: (context, value, child) {
                      return Padding(
                          padding: const EdgeInsets.only(top: 12.0),
                          child: Column(children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Expanded(
                                    child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: TextButton(onPressed: () {}, child: Icon(Icons.arrow_back)))),
                                Expanded(
                                  flex: 2,
                                  child: Text("${translation(context).linkTicket} ${state.ticket.ticketId}",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontWeight: FontWeight.w500, fontSize: textMedium)),
                                ),
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                        onPressed: () {
                                          if (links.value.isNotEmpty) {
                                            showDialog(
                                              context: context,
                                              barrierDismissible: false,
                                              builder: (context) {
                                                return AlertDialog(
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                                                  title: Text(translation(context).linkTicket),
                                                  content: Text(translation(context).alertLinkTicket),
                                                  actions: [
                                                    TextButton(
                                                        child: Text(translation(context).cancel),
                                                        onPressed: () {
                                                          Navigator.of(context).pop();
                                                        }),
                                                    TextButton(
                                                        child: Text(translation(context).submit),
                                                        onPressed: () async {
                                                          if (links.value.isNotEmpty) {
                                                            _cubit.onLinkTicket(value, state.ticket.id);
                                                            Navigator.of(context).pop();
                                                          }
                                                          _cubit.fetchTicket(refresh: false, id: widget.id.toString());
                                                          Navigator.of(context).pop();
                                                        }),
                                                  ],
                                                );
                                              },
                                            ).then((value) {
                                              // _cubit.alertSelectMerge(false);
                                              // Navigator.of(context)
                                              //     .pop();
                                            });
                                          }
                                        },
                                        child: links.value.isNotEmpty
                                            ? const Text("Link",
                                                    style: TextStyle(
                                                        fontSize: 16.0, decoration: TextDecoration.underline, color: kBlueColor))
                                                .animate(effects: [FadeEffect(duration: 1.0.seconds)])
                                            : Text('')),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(
                              indent: 20,
                              endIndent: 20,
                              color: Colors.black,
                            ),
                            // Row(mainAxisSize: MainAxisSize.min, children: [
                            //   Container(
                            //     width: 140.0,
                            //     height: 30,
                            //     margin: const EdgeInsets.symmetric(vertical: 5.0),
                            //     decoration:
                            //         BoxDecoration(border: Border.all(color: kBlackColor, width: 0.5), borderRadius: BorderRadius.circular(12.0)),
                            //     child: DropdownButtonHideUnderline(
                            //         child: DropdownButton2(
                            //       hint: Padding(
                            //           padding: const EdgeInsets.only(left: 5.0),
                            //           child: Text(AppString.textRequester, style: TextStyle(fontSize: 12.0, color: Theme.of(context).hintColor))),
                            //       items: itemsRequester
                            //           .map((itemm) => DropdownMenuItem<String>(
                            //               value: itemm,
                            //               child: SizedBox(
                            //                   width: MediaQuery.of(context).size.width * 0.15,
                            //                   child: Text(itemm, style: const TextStyle(fontSize: 13.0)))))
                            //           .toList(),
                            //       value: selectedValue,
                            //       onChanged: (value) {
                            //         setState(() {
                            //           selectedValue = value as String;
                            //         });
                            //       },
                            //       buttonHeight: 25.0,
                            //       itemHeight: 35.0,
                            //     )),
                            //   ),
                            //   Container(
                            //       width: 180.0,
                            //       height: 30,
                            //       margin: const EdgeInsets.only(bottom: 5.0, top: 5.0, left: 5.0),
                            //       child: TextFormField(
                            //           decoration: InputDecoration(
                            //               hintText: "search...",
                            //               border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
                            //               contentPadding: const EdgeInsets.only(left: 8.0))))
                            // ]),
                            Container(
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.only(left: 14.0),
                              child: ValueListenableBuilder(
                                  valueListenable: selectedLink,
                                  builder: (context, values, child) {
                                    return Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        (links.value.isEmpty)
                                            ? Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(size: 18, Icons.warning_rounded, color: kRedColor),
                                                  Padding(
                                                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                                                    child: Text("\t${translation(context).alertSelectTicket}",
                                                        style: const TextStyle(fontWeight: FontWeight.bold, color: kRedColor)),
                                                  )
                                                ],
                                              )
                                            : Padding(
                                                padding: const EdgeInsets.symmetric(vertical: 8.0),
                                                child: Text("\t${translation(context).links} :",
                                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                                              ),
                                        Wrap(children: [
                                          for (var i in value)
                                            Padding(
                                                padding: const EdgeInsets.only(right: 8.0),
                                                child: InputChip(
                                                  selectedColor: kThemeApp,
                                                  label: Text(i.ticketId.toString()),
                                                  onPressed: () {
                                                    // merges.value.remove(i);
                                                    // selected.value = i;
                                                    onTapInputLink(links, i, value, state);
                                                  },
                                                ))
                                        ]),
                                      ],
                                    );
                                  }),
                            ),
                            Flexible(
                                child: (state.dataLinks.isNotEmpty)
                                    ? ListView.builder(
                                        padding: EdgeInsets.zero,
                                        shrinkWrap: true,
                                        itemBuilder: (context, index) {
                                          var item = state.dataLinks[index];
                                          return Container(
                                              margin: const EdgeInsets.symmetric(horizontal: 16.0),
                                              child: ItemMerge(
                                                  data: item,
                                                  selected: value.contains(item),
                                                  onTap: () => handleActionLink(links, item, value, state)));
                                        },
                                        itemCount: state.dataLinks.length,
                                      )
                                    : Center(child: Text(translation(context).emptyData)))
                          ]));
                    })),
            style: const TextStyle()),
      );
    }));
  }

  Future loadingImage() async {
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

  Future LoadingFile(int id) async {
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

  // print("this is data of image list" + dataImage.toString());

  Future getImageFromCamera() async {
    try {
      XFile? image = await ImagePicker().pickImage(source: ImageSource.camera);
      _cubit.loadingImageCamera(imagePatch: image!);
    } on PlatformException catch (e) {
      print('object error');
    }
  }

  Future getFile() async {
    FilePickerResult? rs = await FilePicker.platform
        .pickFiles(allowMultiple: true, type: FileType.custom, allowedExtensions: ['docx', 'pdf', 'xlsx', 'pptx', 'ppt']);

    var path = rs.toString();
    final extension = p.extension(path);
    result = extension.contains('pdf');

    print('extension');
    if (rs != null) {
      List<XFile> files = rs.paths.map((path) => XFile(path!)).toList();

      _cubit.loadingFile(files);
    }
  }

  setSelectedRadioTitle(Object val) {
    setState(() {
      selectedRadioStatus = val;
      Navigator.pop(context);
    });
  }

  setSelectedRadioPriority(Object val) {
    setState(() {
      selectedRadioPriority = val;
      Navigator.pop(context);
    });
  }

  @override
  void dispose() {
    focusNode.removeListener(() {});
    _cubit.removeSocket();
    _cubit.dispose();
    super.dispose();
  }

  iconDangerous() {
    return const Icon(
      Icons.highlight_remove,
      size: 15,
      color: kWhiteColor,
    );
  }

  inputChip(TicketDetailState state, {required color, required label, required icon, double? size = 0}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: size ?? 5),
      //height: 20,//
      decoration: BoxDecoration(color: kF4F4F4, borderRadius: BorderRadius.circular(15)),
      child: Row(
        children: [
          label,
          Padding(
            padding: const EdgeInsets.only(left: 2),
            child: icon,
          )
        ],
      ),
    );
  }

  String? isSelected;

  buildBottom() {
    return BlocBuilder<TicketDetailCubit, TicketDetailState>(
      builder: (context, state) {
        return Container(
          color: kF4F4F4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Material(
                  child: Container(
                      decoration: const BoxDecoration(border: Border(top: BorderSide(color: kColorBorderLine))),
                      child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                              Row(mainAxisSize: MainAxisSize.min, children: [
                                offsetPopup(state.classify, context, state),
                                //expand reply
                                // Container(
                                //     width: 30.0,
                                //     height: 30.0,
                                //     padding: const EdgeInsets.only(left: 6.0, bottom: 3.0),
                                //     child: InkResponse(
                                //         onTap: () {
                                //           showDialog(
                                //             context: context,
                                //             builder: (context) {
                                //               txtWriteReplyExpandController.text = txtWriteReplyController.text;
                                //               return Dialog(
                                //                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
                                //                   child: ConstrainedBox(
                                //                       constraints: BoxConstraints(
                                //                         maxWidth: 300.w,
                                //                         maxHeight: 420.h,
                                //                       ),
                                //                       child: SingleChildScrollView(
                                //                           child: Container(
                                //                               padding: const EdgeInsets.all(8.0),
                                //                               child: Column(
                                //                                   mainAxisSize: MainAxisSize.min,
                                //                                   crossAxisAlignment: CrossAxisAlignment.start,
                                //                                   children: [
                                //                                     const SizedBox(height: 5.0),
                                //                                     const Text('\t\t\Write a reply',
                                //                                         style:
                                //                                             TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                //                                     Container(
                                //                                         padding: const EdgeInsets.symmetric(
                                //                                             horizontal: 12, vertical: 12.0),
                                //                                         child: TextFormField(
                                //                                             keyboardType: TextInputType.multiline,
                                //                                             maxLines: 10,
                                //                                             textAlignVertical: const TextAlignVertical(y: -1),
                                //                                             controller: txtWriteReplyExpandController,
                                //                                             decoration: InputDecoration(
                                //                                                 hintText: 'Write a reply...',
                                //                                                 border: OutlineInputBorder(
                                //                                                     borderRadius: BorderRadius.circular(8),
                                //                                                     borderSide: BorderSide(width: 1.0))))),
                                //                                     Align(
                                //                                         alignment: Alignment.centerRight,
                                //                                         child: Row(
                                //                                           mainAxisSize: MainAxisSize.min,
                                //                                           children: [
                                //                                             TextButton(
                                //                                               child: Text(translation(context).cancel)
                                //                                               // icon: SvgPicture.asset(
                                //                                               //   AppString.sendIcon,
                                //                                               //   height: 22.0,
                                //                                               //   width: 22.0,
                                //                                               // )
                                //                                               ,
                                //                                               onPressed: () {
                                //                                                 Navigator.pop(context);
                                //                                                 _cubit.isSend(valueNew: false);
                                //                                                 txtWriteReplyExpandController.text = '';
                                //                                               },
                                //                                             ),
                                //                                             TextButton(
                                //                                                 child: Text('OK'),
                                //                                                 onPressed: () {
                                //                                                   if (txtWriteReplyExpandController
                                //                                                       .text.isEmpty) {
                                //                                                     _cubit.isSend(valueNew: false);
                                //                                                   } else {
                                //                                                     _cubit.isSend(valueNew: true);
                                //                                                   }
                                //                                                   Navigator.of(context).pop();
                                //                                                 }),
                                //                                           ],
                                //                                         ))
                                //                                   ])))));
                                //             },
                                //           ).whenComplete(() {
                                //             txtWriteReplyController.text = txtWriteReplyExpandController.text;
                                //           });
                                //         },
                                //         child: const RotationTransition(
                                //           turns: AlwaysStoppedAnimation(0 / 360),
                                //           child: Icon(FontAwesomeIcons.upRightAndDownLeftFromCenter, size: 15, color: kBlueColor),
                                //         ))),
                              ]),
                              if (authPermission.IsAdd('macro'))
                                Row(mainAxisSize: MainAxisSize.min, children: [
                                  DropdownButtonHideUnderline(
                                    child: DropdownButton2(
                                        offset: const Offset(0.0, 100.0),
                                        dropdownMaxHeight: 150,
                                        scrollbarAlwaysShow: true,
                                        dropdownDecoration:
                                            const BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(10.0))),
                                        alignment: AlignmentDirectional.center,
                                        itemPadding: EdgeInsets.zero,
                                        hint: Align(
                                          alignment: Alignment.centerRight,
                                          child: state.macros.isEmpty
                                              ? Text(translation(context).emptyMacros,
                                                  textAlign: TextAlign.end,
                                                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                                                  overflow: TextOverflow.ellipsis)
                                              : Text(translation(context).macros,
                                                  textAlign: TextAlign.end,
                                                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                                                  overflow: TextOverflow.ellipsis),
                                        ),
                                        value: isSelected,
                                        items: <DropdownMenuItem>[
                                          for (var i in state.macros)
                                            DropdownMenuItem<String>(
                                                value: i.action.value,
                                                onTap: () async {
                                                  await _cubit.changeDataMacro(i);
                                                  // _cubit.changeTitle(i.action.value);
                                                  txtWriteReplyController.text =
                                                      _cubit.changeEdittingAnswer(i.action.value, i.action.type);
                                                  controller.clear();
                                                  String replaceData = buildReplaceAll(i.answer, state);
                                                  controller.insertHtml(replaceData);
                                                },
                                                child: SizedBox(
                                                    width: 120.0,
                                                    child: Padding(
                                                        padding: const EdgeInsets.only(left: 8.0),
                                                        child:
                                                            Text(i.action.value, maxLines: 2, overflow: TextOverflow.ellipsis))))
                                        ],
                                        onChanged: (data) {
                                          setState(() {
                                            isSelected = data;
                                          });
                                        }),
                                  ),
                                  if (state.isSelectMacro)
                                    IconButton(
                                        icon: Icon(Icons.highlight_remove_rounded, size: 18.0),
                                        onPressed: () {
                                          setState(() {
                                            isSelected = null;
                                          });
                                          _cubit.clearHtml();
                                          _cubit.resetMacros();
                                          txtWriteReplyController.text = "";
                                        })
                                ])
                            ]),
                            Container(
                                color: kWhiteColor,
                                child: state.dataMic.action.type == 'public_reply' || state.dataMic.action.type == 'private_reply'
                                    ? TextFormField(
                                        enabled: checkDelete ? true : false,
                                        focusNode: focusNode,
                                        onTap: checkDelete
                                            ? () {
                                                _cubit.changeStateIsShowOption(true);
                                                if (focusNode.hasFocus == true) {}
                                              }
                                            : null,
                                        onChanged: (text) {
                                          if (text.isEmpty) {
                                            _cubit.isSend(valueNew: false);
                                            _cubit.changeUpdate(isComment: false);
                                          } else {
                                            _cubit.isSend(valueNew: true);
                                            _cubit.changeUpdate(isComment: true);
                                          }
                                        },
                                        controller: txtWriteReplyController,
                                        minLines: 1,
                                        maxLines: line,
                                        decoration: InputDecoration(
                                          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                                          focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey[350]!)),
                                          enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey[350]!)),
                                          hintText: translation(context).writeReply,
                                          hintStyle: TextStyle(fontSize: textMini, color: kD9D9D9),
                                          border: InputBorder.none,
                                        ),
                                      )
                                    : GestureDetector(
                                        onTap: () {
                                          if (!kIsWeb) {
                                            controller.clearFocus();
                                          }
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
                                                    controller: controller,
                                                    htmlEditorOptions: HtmlEditorOptions(
                                                        hint: 'Your text here...',
                                                        shouldEnsureVisible: true,
                                                        initialText: buildReplaceAll(state.dataMic.answer, state)),
                                                    htmlToolbarOptions: HtmlToolbarOptions(
                                                      toolbarItemHeight: 20,
                                                      toolbarPosition: ToolbarPosition.aboveEditor,
                                                      //by default
                                                      toolbarType: ToolbarType.nativeScrollable,
                                                      //by default
                                                      onButtonPressed: (ButtonType type, bool? status, Function? updateStatus) {
                                                        print(
                                                            "button '${describeEnum(type)}' pressed, the current selected status is $status");
                                                        return true;
                                                      },
                                                      onDropdownChanged: (DropdownType type, dynamic changed,
                                                          Function(dynamic)? updateSelectedItem) {
                                                        print("dropdown '${describeEnum(type)}' changed to $changed");
                                                        return true;
                                                      },
                                                      mediaLinkInsertInterceptor: (String url, InsertFileType type) {
                                                        print(url);
                                                        return true;
                                                      },
                                                    ),
                                                    otherOptions: const OtherOptions(height: 1000),
                                                    callbacks: Callbacks(onBeforeCommand: (String? currentHtml) {
                                                      print('html before change is $currentHtml');
                                                    },
                                                        //this is commented because it overrides the default Summernote handlers
                                                        /*onImageLinkInsert: (String? url) {
                                                              print(url ?? "unknown url");
                                                            },
                                                            onImageUpload: (FileUpload file) async {
                                                              print(file.name);
                                                              print(file.size);
                                                              print(file.type);
                                                              print(file.base64);
                                                            },*/
                                                        onImageUploadError:
                                                            (FileUpload? file, String? base64Str, UploadError error) {
                                                      print(describeEnum(error));
                                                      print(base64Str ?? '');
                                                      if (file != null) {
                                                        print(file.name);
                                                        print(file.size);
                                                        print(file.type);
                                                      }
                                                    }, onKeyDown: (int? keyCode) {
                                                      print('$keyCode key downed');
                                                      print('current character count: ${controller.characterCount}');
                                                    }, onKeyUp: (int? keyCode) {
                                                      print('$keyCode key released');
                                                    }, onMouseDown: () {
                                                      print('mouse downed');
                                                    }, onMouseUp: () {
                                                      print('mouse released');
                                                    }, onNavigationRequestMobile: (String url) {
                                                      print(url);
                                                      return NavigationActionPolicy.ALLOW;
                                                    }, onPaste: () {
                                                      print('pasted into editor');
                                                    }, onScroll: () {
                                                      print('editor scrolled');
                                                    }),
                                                    plugins: [
                                                      SummernoteAtMention(
                                                          getSuggestionsMobile: (String value) {
                                                            var mentions = <String>['test1', 'test2', 'test3'];
                                                            return mentions.where((element) => element.contains(value)).toList();
                                                          },
                                                          mentionsWeb: ['test1', 'test2', 'test3'],
                                                          onSelect: (String value) {
                                                            print(value);
                                                          })
                                                    ])))))
                          ])))),
              if (state.images.isNotEmpty) //&& _files.isEmpty
                Padding(
                  padding: const EdgeInsets.only(left: 15.0, bottom: 3.0, top: 3.0),
                  child: Text(
                    '${AppString.textAttachedFiles} ${state.images.length + state.files.length}',
                    style: const TextStyle(fontSize: 12.0), //+ _files.length
                  ),
                ),
              // _image.isEmpty
              //     ? Visibility(visible: visibility, child: const SizedBox())
              state.images.isNotEmpty
                  ? Container(
                      color: kF4F4F4,
                      height: 120.0,
                      child: GridView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: state.images.length,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 1,
                          ),
                          itemBuilder: (BuildContext contexts, int index) {
                            return HeroMode(
                                enabled: false,
                                child: Hero(
                                    tag: 'photo',
                                    child: InkWell(
                                        onTap: () {
                                          Navigator.push(context, CupertinoPageRoute(builder: (context) {
                                            return Scaffold(
                                                backgroundColor: kBlackColor,
                                                body: SafeArea(
                                                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                                  IconButton(
                                                      onPressed: () {
                                                        Navigator.pop(context);
                                                      },
                                                      icon: const Icon(
                                                        Icons.keyboard_backspace_rounded,
                                                        color: kWhiteColor,
                                                      )),
                                                  Center(
                                                      child: HeroMode(
                                                          enabled: false,
                                                          child: Hero(
                                                              tag: 'photo',
                                                              child: Image.file(File(state.images[index].path),
                                                                  fit: BoxFit.contain))))
                                                ])));
                                          }));
                                        },
                                        child: Stack(children: [
                                          Container(
                                              margin: const EdgeInsets.only(left: 20.0),
                                              child: Column(children: [
                                                Expanded(
                                                    flex: 5,
                                                    child: Container(
                                                        margin: const EdgeInsets.only(right: 4.0),
                                                        decoration: BoxDecoration(
                                                            borderRadius: const BorderRadius.all(Radius.circular(15.0)),
                                                            image: DecorationImage(
                                                                fit: BoxFit.cover,
                                                                image: FileImage(File(state.images[index].path)))))),
                                                Expanded(
                                                    flex: 1,
                                                    child: ConstrainedBox(
                                                        constraints: const BoxConstraints(maxWidth: 100),
                                                        child: Text(
                                                            '${File(state.images[index].path).toString().split('/').last}',
                                                            style: const TextStyle(fontSize: 9.0))))
                                              ])),
                                          Positioned(
                                              left: 95.0,
                                              child: GestureDetector(
                                                  onTap: () {
                                                    // removeImages(contexts, index, state);
                                                    _cubit.removeImage(index);
                                                    setState(() {});
                                                    if (state.images.isEmpty) {
                                                      _cubit.isSend(valueNew: false);
                                                    }
                                                  },
                                                  child: const Icon(Icons.remove_circle, color: Colors.red)))
                                        ]))));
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
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 1,
                    ),
                    itemBuilder: (BuildContext contexts, int index) {
                      // provider = XFile(state.images![index].path);

                      return Padding(
                        padding: const EdgeInsets.only(right: 5.0, top: 5.0),
                        child: Stack(
                          children: [
                            Center(
                              child: Column(
                                children: [
                                  GestureDetector(
                                      onTap: () {
                                        OpenFile.open(state.files[index].path);
                                      },
                                      child: Column(
                                        children: [
                                          result == true
                                              ? SvgPicture.asset(
                                                  'assets/icon/pdf-icon.svg',
                                                  height: 30.0,
                                                  width: 30.0,
                                                )
                                              : SvgPicture.asset(
                                                  'assets/icon/docx-icon.svg',
                                                  height: 30.0,
                                                  width: 30.0,
                                                ),
                                          Padding(
                                            padding: const EdgeInsets.only(left: 5.0),
                                            child: Container(
                                              width: 80,
                                              height: 25,
                                              child: Text('${File(state.files[index].path.split('/').last)}',
                                                  style: const TextStyle(overflow: TextOverflow.ellipsis, fontSize: 8.0),
                                                  maxLines: 3),
                                            ),
                                          )
                                        ],
                                      )),
                                ],
                              ),
                            ),
                            Positioned(
                              right: 4.0,
                              child: GestureDetector(
                                onTap: () {
                                  _cubit.removeFiles(index);
                                  setState(() {});
                                  if (state.files.isEmpty) {
                                    _cubit.isSend(valueNew: false);
                                  }
                                },
                                child: const Icon(
                                  size: 18.0,
                                  Icons.remove_circle,
                                  color: Colors.red,
                                ),
                              ),
                            )
                          ],
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(
                height: 15,
              ),
              if (state.isShowOption) _buildItemsOption(context, state)
            ],
          ),
        );
      },
    );
  }

  //*init value for HTML when create,edit ticket*/
  String buildReplaceAll(String data, TicketDetailState state) {
    return data
        .replaceAll("[HO_TEN_KH]", " ${state.ticket.requesterInfo.fullname.toUpperCase()}")
        .replaceAll("[SO_DIEN_THOAI_LH]",
            state.ticket.requesterInfo.phone == "" ? """<i>Thêm sdt</i>""" : " ${state.ticket.requesterInfo.phone}")
        .replaceAll("[EMAIL_LH]",
            " ${state.ticket.requesterInfo.email == "" ? """<i>Thêm email</i>""" : state.ticket.requesterInfo.email}")
        .replaceAll("[HO_TEN_LH]", ' ${state.ticket.requesterInfo.fullname.toUpperCase()}');
  }

  _buildItemsOption(BuildContext context, TicketDetailState state) {
    return Padding(
        padding: const EdgeInsets.only(left: 8.0, top: 0, bottom: 12),
        child: Row(children: [
          Expanded(
            flex: 3,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Expanded(
                  child: GestureDetector(
                      onTap: () {
                        loadingImage();
                      },
                      child: Image.asset(
                        'assets/images/gallery_4.png',
                        width: 22.0,
                        height: 22.0,
                        color: kGreyTextColor,
                      )),
                ),
                Expanded(
                    child: GestureDetector(
                        onTap: () {
                          getImageFromCamera();
                        },
                        child: Image.asset(
                          'assets/images/camera_4.png',
                          width: 22.0,
                          height: 22.0,
                          color: kGreyTextColor,
                        ))),
                Expanded(
                  child: GestureDetector(
                      onTap: () {
                        getFile();
                      },
                      child: Image.asset(
                        'assets/images/attachment_4.png',
                        width: 28.0,
                        height: 28.0,
                        color: kGreyTextColor,
                      )),
                ),
              ],
            ),
          ),
          Expanded(
              flex: 7,
              child: Container(
                  padding: const EdgeInsets.only(right: 14.0),
                  alignment: Alignment.centerRight,
                  child: Stack(children: [
                    InkWell(
                        onTap: () {
                          if (_formKey.currentState!.validate()) {
                            // _cubit.changeUpdate(isComment: true);
                            if (state.isSend == true) {
                              handleSubmited(state);
                            }
                          }
                        },
                        child: SvgPicture.asset(
                          AppString.sendIcon,
                          height: 22.0,
                          width: 22.0,
                          color: (state.isSend == true) ? Colors.blue : kGreyTextColor,
                        )),
                    if (state.isSend == true)
                      Positioned(
                          left: 9.0,
                          child: Container(
                              decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(10.0)),
                              height: 8.0,
                              width: 8.0))
                  ])))
        ]));
  }

  customSnackBar(BuildContext context, String phone) {
    if (MifoneService.instance.getStateRegistered().contains("RegistrationStateEnum.REGISTRATION_FAILED") ||
        MifoneService.instance.getStateRegistered().contains("RegistrationStateEnum.NONE") ||
        MifoneService.instance.getStateRegistered().contains("RegistrationStateEnum.UNREGISTERED")) {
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
                _handleCall(phone);
              }),
        ],
        cancelAction: CancelAction(
            title: Text(
          translation(context).cancel,
        )),
      );
    }
  }

  _handleCall(String phone) {
    if (MifoneService.instance.getStateRegistered().contains("RegistrationStateEnum.REGISTRATION_FAILED") ||
        MifoneService.instance.getStateRegistered().contains("RegistrationStateEnum.NONE") ||
        MifoneService.instance.getStateRegistered().contains("RegistrationStateEnum.UNREGISTERED")) {
      Fluttertoast.showToast(
        msg: "User is not logged in connection!",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: const Color.fromARGB(255, 109, 109, 109),
        textColor: Colors.white,
        fontSize: 16.0,
      );
    } else if (MifoneService.instance.getStateRegistered().contains("RegistrationStateEnum.REGISTERED")) {
      MifoneService.instance.makeCall(phone: phone); // 0768673001 // 0938790617
      // Navigator.push(
      //     context,
      //     CupertinoPageRoute(
      //       builder: (context) => CallScreenWidget(phone),
      //     ));
    }
  }

  void handleSubmited(TicketDetailState state) async {
    String content = '';
    if (state.isAnswerText == true) {
      content = txtWriteReplyController.text;
      //content = edittingAnswer.text;//
    } else {
      var getContent = await controller.getText();
      content = getContent;
    }
    _cubit.clearHtml();
    _cubit.updateTicketAll(
        category: state.idCategory,
        content: content,
        idAgent: state.idAgent,
        idRequester: state.idRequester,
        idTicket: state.ticket.id,
        priority: state.dataPriority,
        status: state.ticket.status,
        title: state.ticket.title);
    _cubit.changeUpdate(isSend: false);
    txtWriteReplyController.clear();
    _cubit.changeVisible(payload: true);
    setState(() {
      isSelected = null;
    });
  }

  dropdownCallback(String? selectedValue) {
    setState(() {
      dropdownValue = selectedValue!.toString();
    });
  }

  offsetPopup(
    ClassifyComment classifyComment,
    BuildContext context,
    TicketDetailState state,
  ) =>
      DropdownButtonHideUnderline(
        child: DropdownButton2<ClassifyComment>(
          dropdownDecoration: const BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(10.0))),
          iconEnabledColor: Colors.blue,
          itemPadding: const EdgeInsets.only(left: 10),
          offset: const Offset(0.0, 80.0),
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
                  child:
                      Text(FunctionCommon.getInternal(item.classify), style: const TextStyle(fontSize: 12, color: Colors.blue))))
              .toList(),
          onChanged: (value) {
            if (value != null) {
              _cubit.changeClassifyComment(value);
            }
          },
          buttonHeight: 30,
          //r  buttonWidth: MediaQuery.of(context).size.width * 0.3,
          itemHeight: 30,
        ),
      );

  void debouncing({required Function() function}) {
    timer?.cancel();
    timer = Timer(const Duration(milliseconds: 1000), function);
  }
}
