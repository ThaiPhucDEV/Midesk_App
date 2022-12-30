import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get_connect/http/src/utils/utils.dart';
import 'package:image_picker/image_picker.dart';
import 'package:midesk/accessories/style/themes.dart' as Style;
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/action/actionDialogAssignee.dart';
import 'package:midesk/action/actionPriotiry.dart';
import 'package:midesk/components/text_customize.dart';
import 'package:midesk/model/home/ticket/ticket2/ticket_model.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_channel.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_comment.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_merge.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_priority.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_status_detail.dart';
import 'package:midesk/utils/changeColorItem.dart';
import 'package:midesk/utils/date_common.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as p;
import '../../../../../action/actionStatus.dart';
import '../../../../../bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import '../../../../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import '../../../../../libs/item_loading.dart';
import '../../../../../utils/app_string.dart';
import 'screen_macro.dart';
import 'screen_seemore.dart';
import 'package:midesk/utils/funtion_common.dart';

class DetailTicketScreen extends StatefulWidget {
  DetailTicketScreen(
      {Key? key, this.indexx, required this.id, required this.titleTicket})
      : super(key: key);
  int? indexx;
  String titleTicket;
  int id;

  @override
  State<DetailTicketScreen> createState() => _DetailTicketScreenState();
}

class _DetailTicketScreenState extends State<DetailTicketScreen> {
  late TicketDetailCubit _cubit;
  TextEditingController edittingAnswer = TextEditingController();
  final titleController = TextEditingController();
  final edittitleController = TextEditingController();
  List<dynamic>? dataImages;
  FocusNode focusNode = FocusNode();
  late List<XFile> _image = [];
  late List<XFile>? _files = [];
  List<XFile>? imageFileList = [];
  late bool isVisible = false;
  final ImagePicker imagePicker = ImagePicker();
  Object? selectedRadioStatus;
  XFile? provider;
  var result;
  bool visibility = true;
  Object? selectedRadioPriority;
  final key = GlobalKey<ScaffoldState>();
  final List<String> items = [
    AppString.textPublicReply,
    AppString.textInternalReply
  ];
  late TicketsCubit tickets;
  String dropdownValue = AppString.textInternalReply;
  dynamic index;
  bool isHiddenReply = false;
  bool isHiddenItem = false;

  String? selectedValue;
  var action = actionChangeStatus();
  List<String> itemsRequester = [
    AppString.textRequester,
  ];
  List<String> itemsName = [
    'Trương Thị Thu Thảo',
    'La Thanh Hải',
    'Nguyễn Thành Nam'
  ];
  final status = [
    "New",
    "Open",
    "Pending",
    "Solved",
  ];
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

  @override
  void initState() {
    super.initState();
    _cubit = context.read<TicketDetailCubit>();
    _cubit.fetchTicket(id: widget.id.toString()).whenComplete(() {
      _cubit.fetchDepartmentsCubit();
    }).whenComplete(() => _cubit.getCategorysCubit());
    titleController.text = widget.titleTicket;
    edittitleController.text = titleController.text;
    _cubit.changeStateIsShowOption(false);
    focusNode.addListener(() {
      if (!focusNode.hasFocus) {
        _cubit.changeStateIsShowOption(false);
      }
    });

    // _cubit.getCategorysCubit();
    // _cubit.fetchDepartmentsCubit();
  }

  Widget appbar({required String title, required Widget body}) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: kAppBar,
        leading: IconButton(
          icon: const Icon(Icons.keyboard_backspace_rounded),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        //   automaticallyImplyLeading: false,
        title: Text(
          title,
          style: const TextStyle(fontSize: 14.0),
        ),
        centerTitle: true,
      ),
      body: body,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: BlocConsumer<TicketDetailCubit, TicketDetailState>(
            listener: (context, state) {
          if (state.ticketstatus == TicketDetailStatus.loading) {}
        }, builder: (context, state) {
          // if (state.ticketstatus == TicketDetailStatus.failure) {
          //   return appbar(
          //       body: const Center(
          //         child: Text('Vui lòng kiểm tra lại kết nối mạng!!!'),
          //       ),
          //       title: "Lỗi kết nối");
          // }
          if (state.ticketstatus == TicketDetailStatus.loadingImage) {
            return Stack(
              children: [
                Scaffold(
                    appBar: AppBar(
                      elevation: 0,
                      backgroundColor: kAppBar,
                      leading: IconButton(
                        icon: const Icon(
                          Icons.keyboard_backspace_rounded,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      //   automaticallyImplyLeading: false,
                      title: _buildAppbar(
                          context, state.ticket, state, edittingAnswer),
                    ),
                    key: key,
                    body: RefreshIndicator(
                        onRefresh: () async {
                          BlocProvider.of<TicketDetailCubit>(context)
                              .fetchTicket(
                                  id: widget.id.toString(), refresh: true);
                        },
                        child: Column(
                          children: [
                            buildContent(context, state),
                            buildBottom(context, state),
                          ],
                        ))),
                Scaffold(
                  body: LoadingWidget(title: AppString.textUpdating),
                  backgroundColor: Colors.transparent,
                )
              ],
            );
          }
          if (state.ticketstatus == TicketDetailStatus.loading) {
            return appbar(
                body: Center(
                  child: ItemLoading(title: AppString.textLoading),
                ),
                title: "Loading...");
          }
          if (state.ticketstatus == TicketDetailStatus.success) {
            return Scaffold(
                appBar: AppBar(
                  elevation: 0,
                  backgroundColor: kAppBar,
                  leading: IconButton(
                    icon: const Icon(
                      Icons.keyboard_backspace_rounded,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  //   automaticallyImplyLeading: false,
                  title: _buildAppbar(
                      context, state.ticket, state, edittingAnswer),
                ),
                key: key,
                body: RefreshIndicator(
                    onRefresh: () async {
                      _cubit.fetchTicket(
                          id: widget.id.toString(), refresh: true);
                      _cubit.getCategorysCubit(idParent: 0);
                    },
                    child: Column(
                      children: [
                        buildContent(context, state),
                        buildBottom(context, state),
                      ],
                    )));
          }
          return const Card(child: Center(child: Text('Error load detail ticket')));
        }));
  }

  _buildAppbar(BuildContext context, Ticketdetail states,
      TicketDetailState state, TextEditingController controller) {
    return Container(
      color: kAppBar,
      height: MediaQuery.of(context).size.height * 0.07,
      child: Row(
        // key: UniqueKey(),
        children: [
          const Expanded(
            child: SizedBox(),
            flex: 1,
          ),
          Expanded(
            flex: 6,
            child: Text(
              '${states.ticketId}',
              style:
                  TextStyle(fontWeight: FontWeight.bold, fontSize: textMedium),
            ),
          ),
          Expanded(
            flex: 2,
            child: IconButton(
                alignment: Alignment.centerLeft,
                onPressed: () {
                  _cubit
                      .classifyCommentCubit(
                          id: widget.id.toString(),
                          classifyComment: state.classify,
                          content: controller.text,
                          idTicket: widget.id)
                      .whenComplete(() {
                    // sendImage(state.ticket.id);
                    //_cubit.sendImageToServer(state.ticket.id);
                    edittingAnswer.clear();
                    // _cubit.fetchTicket(id: widget.id.toString());
                  }).then((va) => _cubit.sendFileToServe(state.ticket.id));
                  // Navigator.pop(context);
                },
                icon: SvgPicture.asset(
                  'assets/icon/send_icon.svg',
                  height: 22.0,
                  width: 22.0,
                  color: kWhiteColor,
                )),
          ),
          Expanded(
              flex: 2,
              child: Stack(
                children: [
                  IconButton(
                    icon: SvgPicture.asset(
                      'assets/icon/share-icon.svg',
                      color: kWhiteColor,
                      height: 15.0,
                      width: 15.0,
                    ),
                    onPressed: () {
                      _buildActionCon(context);
                    },
                  ),
                  Positioned(
                    left: 20.0,
                    top: 6.0,
                    child: CircleAvatar(
                        backgroundColor: Colors.red,
                        radius: 6.9,
                        child: Center(
                            child: index != null && index! % 3 == 0
                                ? Text('1',
                                    style: TextStyle(fontSize: textMiniSmall))
                                : Text('3',
                                    style:
                                        TextStyle(fontSize: textMiniSmall)))),
                  ),
                ],
              )),
          Expanded(flex: 2, child: _popupMenu(context, states, state)),
        ],
      ),
    );
  }

  _buildActionCon(BuildContext context) {
    return showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.black45,
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (BuildContext buildContext, Animation animation,
            Animation secondaryAnimation) {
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
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                            content:
                                                Text('Hello i am Snackbar')));
                                  },
                                )
                              : Column(children: [
                                  _buildConTicket(
                                      'Open',
                                      '#1992',
                                      '31 minutes ago',
                                      'Tư vấn chăm sóc khách hàng',
                                      'Chỉ định xử lí:',
                                      'Mặc định/Ngọc Thùy',
                                      kOpenStatus),
                                  _buildConTicket(
                                      'Pending',
                                      '#1992',
                                      '44 minutes ago',
                                      'Chăm sóc khách hàng của doanh nghiệp và dịch vụ, vexere ,tân cảng và một số doanh nghiệp khác',
                                      'Chỉ định xử lí:',
                                      'Mặc định/Hiếu Hồ',
                                      kPendingStatus),
                                  _buildConTicket(
                                      'Open',
                                      '#1992',
                                      '28 minutes ago',
                                      'Tư vấn chăm sóc khách hàng',
                                      'Chỉ định xử lí:',
                                      'Mặc định/Ngọc Thùy',
                                      kOpenStatus)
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

  _buildConTicket(String status, String id, String minutes, String title,
      String action, String nameAssignee, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Container(
        decoration: const BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(10.0)),
            color: kE7E7E7),
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(
              children: [
                Container(
                  width: MediaQuery.of(context).size.width * 0.135,
                  color: color,
                  child: Center(
                    child: Text(
                      status,
                      style: TextStyle(
                          color: Colors.white, fontSize: textMiniSmall),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 4.0, vertical: 2.0),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: DefaultTextStyle(
                    style: const TextStyle(),
                    child: Text(
                      id,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 12.0),
                  child: DefaultTextStyle(
                    style: const TextStyle(),
                    child: Text(
                      minutes,
                      style: const TextStyle(
                          fontStyle: FontStyle.italic,
                          fontSize: 12.0,
                          color: kAppBar),
                    ),
                  ),
                )
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10.0),
              child: DefaultTextStyle(
                style: const TextStyle(),
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.w500,
                      color: k009C50),
                ),
              ),
            ),
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 10.0),
                  child: DefaultTextStyle(
                    style: const TextStyle(),
                    child: Text(action, style: const TextStyle(color: kAppBar)),
                  ),
                ),
                DefaultTextStyle(
                  style: const TextStyle(),
                  child: Text(nameAssignee,
                      style: const TextStyle(
                          fontWeight: FontWeight.w500, color: k242424)),
                )
              ],
            )
          ]),
        ),
      ),
    );
  }

  _buildActionMerge(BuildContext context) {
    return showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.black45,
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (BuildContext buildContext, Animation animation,
            Animation secondaryAnimation) {
          return Center(
            child: Container(
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(15.0)),
                color: kBackGroundParentChild,
              ),
              width: MediaQuery.of(context).size.width - 40,
              height: MediaQuery.of(context).size.height * 0.6,
              padding: const EdgeInsets.all(20),
              child: DefaultTextStyle(
                style: const TextStyle(),
                child: Material(
                  child: Container(
                    color: kBackGroundParentChild,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.pop(context);
                                },
                                child: const Icon(
                                  Icons.keyboard_backspace_rounded,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                  AppString.textMerge + AppString.textTicket,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      fontSize: textMedium)),
                              flex: 7,
                            ),
                            Expanded(
                              child: GestureDetector(
                                child: SvgPicture.asset(
                                  'assets/icon/send_icon.svg',
                                  height: 22.0,
                                  width: 22.0,
                                ),
                              ),
                            )
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 10.0),
                          child: Row(
                            children: [
                              Container(
                                width: 140.0,
                                margin:
                                    const EdgeInsets.symmetric(vertical: 5.0),
                                decoration: BoxDecoration(
                                    border: Border.all(
                                        color: Colors.black, width: 1.0)),
                                child: DropdownButtonHideUnderline(
                                    child: DropdownButton2(
                                  hint: Padding(
                                    padding: const EdgeInsets.only(left: 5.0),
                                    child: Text(
                                      AppString.textRequester,
                                      style: TextStyle(
                                        fontSize: 12.0,
                                        color: Theme.of(context).hintColor,
                                      ),
                                    ),
                                  ),
                                  items: itemsRequester
                                      .map((itemm) => DropdownMenuItem<String>(
                                            value: itemm,
                                            child: SizedBox(
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.15,
                                              child: Text(
                                                itemm,
                                                style: const TextStyle(
                                                  fontSize: 13.0,
                                                ),
                                              ),
                                            ),
                                          ))
                                      .toList(),
                                  value: selectedValue,
                                  onChanged: (value) {
                                    setState(() {
                                      selectedValue = value as String;
                                    });
                                  },
                                  buttonHeight: 25.0,
                                  itemHeight: 35.0,
                                )),
                              ),
                              Container(
                                width: 180.0,
                                margin: const EdgeInsets.only(
                                    bottom: 5.0, top: 5.0, left: 5.0),
                                decoration: BoxDecoration(
                                    border: Border.all(
                                        color: Colors.black, width: 1.0)),
                                child: DropdownButtonHideUnderline(
                                    child: DropdownButton2(
                                  hint: Container(
                                    padding: const EdgeInsets.only(left: 0),
                                    child: Text(
                                      'Nguyễn Thị Thu Thảo',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.0,
                                        color: Theme.of(context).hintColor,
                                      ),
                                    ),
                                  ),
                                  items: itemsName
                                      .map((itemm) => DropdownMenuItem<String>(
                                            value: itemm,
                                            child: SizedBox(
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.28,
                                              child: Text(
                                                itemm,
                                                style: const TextStyle(
                                                  fontSize: 13.0,
                                                ),
                                              ),
                                            ),
                                          ))
                                      .toList(),
                                  value: selectedValue,
                                  onChanged: (value) {
                                    setState(() {
                                      selectedValue = value as String;
                                    });
                                  },
                                  buttonHeight: 25.0,
                                  itemHeight: 45.0,
                                )),
                              ),
                            ],
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 15.0),
                          child: Divider(
                            thickness: 1.0,
                            color: Colors.black,
                          ),
                        ),
                        Container(
                          height: 30.0,
                          child: Row(
                            children: [
                              Checkbox(
                                side: const BorderSide(color: Colors.grey),
                                checkColor: Colors.grey,
                                value: true,
                                activeColor: Colors.white,
                                onChanged: (_) {},
                              ),
                              const Text(AppString.textGetAllContentTicket,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                  )),
                            ],
                          ),
                        ),
                        Container(
                          height: 30.0,
                          child: Row(
                            children: [
                              Checkbox(
                                side: const BorderSide(color: Colors.grey),
                                checkColor: Colors.grey,
                                value: false,
                                activeColor: Colors.white,
                                onChanged: (_) {},
                              ),
                              const Text(AppString.textGetAllEventTicket,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                  )),
                            ],
                          ),
                        ),
                        Flexible(
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            itemBuilder: (context, index) {
                              return const ItemMerge();
                            },
                            itemCount: 5,
                            shrinkWrap: true,
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        });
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
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(20))),
            insetPadding:
                const EdgeInsets.only(top: 10, bottom: 10, left: 10, right: 10),
            title: const Text('Subject'),
            content: TextFormField(
              autofocus: true,
              maxLines: 4,
              controller: edittitleController,
              decoration: const InputDecoration(
                border: InputBorder.none,
                fillColor: kWhiteColor,
                filled: true,
              ),
              onChanged: (value) {
                _onSearchChanged(state, edittitleController.text);
              },
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(bottom: 15, right: 15),
                child: GestureDetector(
                  onTap: () {
                    edittitleController.text = titleController.text;
                    Navigator.pop(context);
                  },
                  child: Text(
                    AppString.textCancel,
                    style: TextStyle(
                        color: kBlueColor,
                        fontWeight: FontWeight.bold,
                        fontSize: textSmall),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 20, bottom: 15),
                child: GestureDetector(
                  onTap: () {
                    titleController.text = edittitleController.text;
                    Navigator.pop(context);
                  },
                  child: Text(
                    'Ok',
                    style: TextStyle(
                        color: kBlueColor,
                        fontWeight: FontWeight.bold,
                        fontSize: textSmall),
                  ),
                ),
              )
            ],
          );
        });
  }

  _popupMenu(
      BuildContext context, Ticketdetail states, TicketDetailState state) {
    return PopupMenuButton<int>(
      itemBuilder: (context) => [
        PopupMenuItem(
          onTap: () {
            // Navigator.pop(context);
            Future(() => showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: const Text(AppString.textAlertDelete),
                    content: SingleChildScrollView(
                      child: ListBody(children: [
                        const Text(AppString.textTitleAlertDelete),
                      ]),
                    ),
                    actions: [
                      ElevatedButton(
                        style: ButtonStyle(
                          backgroundColor:
                              MaterialStateProperty.resolveWith((states) {
                            // If the button is pressed, return green, otherwise blue
                            if (states.contains(MaterialState.pressed)) {
                              return Colors.green;
                            }
                            return Colors.grey[200];
                          }),
                        ),
                        child: const Text(
                          'Ok',
                          style: TextStyle(color: Colors.black),
                        ),
                        onPressed: () {
                          context
                              .read<TicketDetailCubit>()
                              .deleteTicket(id: states.id);
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(AppString.textDeleteSuccess),
                                  behavior: SnackBarBehavior.floating));

                          Navigator.pop(context);
                        },
                      ),
                      ElevatedButton(
                        style: ButtonStyle(
                          backgroundColor:
                              MaterialStateProperty.resolveWith((states) {
                            // If the button is pressed, return green, otherwise blue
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
                          setState(() {});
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
            AppString.textDelete,
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
          ),
        ),
        PopupMenuItem(
          onTap: () {
            Future(
              () {
                _buildActionMerge(context);
              },
            );
          },
          value: 2,
          child: const Text(
            AppString.textMerge,
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
          ),
        ),
        const PopupMenuItem(
          value: 2,
          child: Text(
            AppString.textLink,
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
          ),
        ),
        if (widget.indexx != null && widget.indexx! % 3 != 0)
          const PopupMenuItem(
            value: 2,
            child: Text(
              AppString.textParentChild,
              style:
                  TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
            ),
          )
      ],
      icon: const Icon(
        Icons.more_vert_rounded,
        color: kWhiteColor,
      ),
      offset: const Offset(40, 50.0),
    );
  }

  Future LoadingImage(int id) async {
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
    FilePickerResult? rs = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['docx', 'pdf']);
    var path = rs.toString();
    final extension = p.extension(path);
    result = extension.contains('pdf');

    print('extension');

    //print(extension);
    if (rs != null) {
      var p = <String>[];
      rs.paths.map((x) {
        return p.add(x!);
      }).toList();
      _cubit.loadingFile(p);
      //_files!.addAll(rs);
      // print('length file ${_files.length}');
      // getFile(context);

    }
  }

  // sendImage(int id) async {
  //   if (db == null) {
  //     print('value patch');
  //     return;
  //   }
  //   print("this is data of image list" + db.toString());
  //   await _cubit.getImages(db.map((e) => e.path).toList(), id);
  // }
  //_cubit.getImages(dataImage.map((e) => e.path).toList(), id);
  // getImageFromGallery(BuildContext context) async {
  //   final List<XFile>? selectedImages = await imagePicker.pickMultiImage();
  //   if (selectedImages!.isNotEmpty) {
  //     imageFileList!.addAll(selectedImages);
  //   }
  //   print("Image List Length:" + imageFileList!.length.toString());
  //   setState(() {
  //     _image = imageFileList!;
  //   });
  // }

  removeImages(BuildContext context, int index, TicketDetailState state) {
    if (state.images.isNotEmpty) {
      state.images.removeAt(index);
    }
  }

  removeFile(BuildContext context, int index, TicketDetailState state) async {
    if (state.files.isNotEmpty) {
      state.files.removeAt(index);
      setState(() {
        _files;
      });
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

  Timer? _debounce;
  _onSearchChanged(TicketDetailState state, String value) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      String valueNew = value;
      _cubit.updateTicketCubit2(data: valueNew, id: state.ticket.id);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    focusNode.removeListener(() {});
    super.dispose();
  }

  buildContent(BuildContext context, TicketDetailState state) {
    return Expanded(
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        //physics: BouncingScrollPhysics,
        child: Column(
          children: [
            Container(
              color: kF4F4F4,
              child: Column(children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: MediaQuery.of(context).size.width,
                      padding: const EdgeInsets.only(left: 10),
                      child: TextFormField(
                        onTap: () {
                          _dialogtextformfield(context, state);
                        },
                        maxLines: 2,
                        controller: titleController,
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
                        onChanged: (value) {
                          _onSearchChanged(state, titleController.text);
                        },

                        // initialValue: '${state.ticket.title}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w500, fontSize: 15.0),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 15.0),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 6,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 7.0),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              // ignore: prefer_const_literals_to_create_immutables
                              children: [
                                RichText(
                                    text: TextSpan(children: <TextSpan>[
                                  const TextSpan(
                                    text: 'by ',
                                    style: TextStyle(color: k9E9E9E),
                                  ),
                                  TextSpan(
                                      text:
                                          '${state.ticket.requesterInfo.fullname} ',
                                      style: const TextStyle(
                                          color: kBlackColor,
                                          overflow: TextOverflow.ellipsis,
                                          fontSize: 13.0))
                                ])),
                                Container(
                                  width:
                                      MediaQuery.of(context).size.width * 0.9,
                                  padding: const EdgeInsets.only(top: 0),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                          DateCommon.formatTime(
                                              state.ticket.datecreate),
                                          style: TextStyle(
                                            fontSize: textTime,
                                            color: k9E9E9E,
                                          )),
                                      Row(
                                        children: const [
                                           Text(
                                            '12h ',
                                            style: TextStyle(
                                                color: kGreenColor,
                                                fontWeight: FontWeight.bold),
                                          ),
                                           Icon(
                                            Icons.circle,
                                            color: kGreenColor,
                                            size: 15,
                                          )
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                                const SizedBox(
                                  height: 10.0,
                                ),
                                const Text(AppString.textCategory,
                                    style: TextStyle(
                                        color: k9E9E9E, fontSize: 13.0)),
                                InkWell(
                                  onTap: () {
                                    action.actionshowDialog(
                                        context,
                                        AppString.textCategory,
                                        DialogAssignee().buildItemCategory(
                                            categorys: state.categorys,
                                            context: context));
                                  },
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      state.ticket.getTicketCategory
                                                  .childrenLevel1.name !=
                                              ''
                                          ? Expanded(
                                              flex: 8,
                                              child: Text(
                                                functionCommon.textCategory(
                                                  state.ticket.getTicketCategory
                                                      .childrenLevel1.name,
                                                  state.ticket.getTicketCategory
                                                      .childrenLevel2.name,
                                                  state.ticket.getTicketCategory
                                                      .childrenLevel3.name,
                                                ),
                                                style:
                                                    const TextStyle(fontSize: 13.0),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            )
                                          : const Text('-'),
                                      const Padding(
                                        padding:
                                            EdgeInsets.only(right: 15),
                                        child: Icon(
                                          Icons.edit,
                                          color: k9E9E9E,
                                          size: 15,
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ]),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 12, right: 15, left: 15),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 5, bottom: 5),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 5.0),
                              child: Text(
                                AppString.textStatus,
                                style: TextStyle(
                                    fontSize: textMini, color: k9E9E9E),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                action.actionshowDialog(
                                    context,
                                    AppString.textStatus,
                                    ActionPriorityChange(
                                      state: state,
                                      status: status,
                                      color: colorStatus,
                                    ));
                              },
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 5),
                                padding: const EdgeInsets.symmetric(horizontal: 5),
                                height: 20,
                                decoration: BoxDecoration(
                                    color: changeColorStatus(
                                        state.ticket.status.toString()),
                                    borderRadius: BorderRadius.circular(15)),
                                child: Row(
                                  children: [
                                    ItemStatusDetail(
                                        selectedRadioStatus:
                                            state.ticket.status.toString()),
                                    const Padding(
                                      padding: EdgeInsets.only(left: 2),
                                      child: Icon(
                                        Icons.dangerous,
                                        size: 15,
                                        color: kWhiteColor,
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            )
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              AppString.textPriority,
                              style:
                                  TextStyle(fontSize: textMini, color: k9E9E9E),
                            ),
                            GestureDetector(
                              onTap: () {
                                action.actionshowDialog(
                                    context,
                                    AppString.textPriority,
                                    ActionPriorityChange(
                                      state: state,
                                      color: colorPriority,
                                    ));
                              },
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 5),
                                padding: const EdgeInsets.symmetric(horizontal: 5),
                                height: 20,
                                decoration: BoxDecoration(
                                    color: changeColorPriority(
                                        state.ticket.priority.toString()),
                                    borderRadius: BorderRadius.circular(15)),
                                child: Row(
                                  children: [
                                    ItemPriority(
                                        selectedRadioPriority:
                                            state.ticket.priority.toString()),
                                    const Padding(
                                      padding: EdgeInsets.only(left: 2),
                                      child: Icon(
                                        Icons.dangerous,
                                        size: 15,
                                        color: kWhiteColor,
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            )
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              AppString.textChannel,
                              style:
                                  TextStyle(fontSize: textMini, color: k9E9E9E),
                            ),
                            Container(
                              margin: const EdgeInsets.symmetric(horizontal: 5),
                              padding: const EdgeInsets.symmetric(horizontal: 5),
                              height: 20,
                              decoration: BoxDecoration(
                                  color: changeColorChannel(
                                      state.ticket.channel.toString()),
                                  borderRadius: BorderRadius.circular(15)),
                              child: Row(
                                children: [
                                  ItemChannelDetail(
                                      selectedRadioChannel:
                                          state.ticket.channel.toString()),
                                ],
                              ),
                            )
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20.0, vertical: 2.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                                padding: EdgeInsets.only(bottom: 0.0),
                                child: Text(
                                  AppString.textAssignee,
                                  style:
                                      TextStyle(fontSize: 13, color: k9E9E9E),
                                )),
                            Row(
                              children: [
                                state.ticket.getTicketAssign.fullname.isNotEmpty
                                    ? GestureDetector(
                                        onTap: () {
                                          DialogAssignee().dialogAssigneeDetail(
                                              state: state,
                                              context: context,
                                              editingController:
                                                  edittingAnswer);
                                        },
                                        child: InputChip(
                                          deleteIconColor: kWhiteColor,
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(5)),
                                          labelPadding: const EdgeInsets.symmetric(
                                              horizontal: 3),
                                          label: Text(
                                            state.ticket.getTicketAssign
                                                .fullname,
                                            style: TextStyle(
                                                color: kGreyTextColor,
                                                fontSize: textSmall),
                                          ),
                                          onDeleted: () {},
                                        ),
                                      )
                                    : SizedBox(
                                        height: 32,
                                        child: ElevatedButton(
                                          child: const Text(
                                              '${"+ " + AppString.textAssign}'),
                                          style: ElevatedButton.styleFrom(
                                              primary: kBlueColor),
                                          onPressed: () {
                                            DialogAssignee()
                                                .dialogAssigneeDetail(
                                                    state: state,
                                                    context: context,
                                                    editingController:
                                                        edittingAnswer);
                                          },
                                        ),
                                      ),
                              ],
                            )
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 15.0, top: 15.0),
                      child: TextButton(
                        child: Text(
                          AppString.textSeemore,
                          style: TextStyle(
                              color: Colors.blue, fontSize: textSeemore),
                        ),
                        onPressed: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => BlocProvider.value(
                                      value: BlocProvider.of<TicketsCubit>(
                                          context),
                                      child: SeemoreScreen(
                                          id: widget.id.toString()))

                                  // SeemoreScreen();
                                  ));
                        },
                      ),
                    )
                  ],
                ),
              ]),
            ),
            Visibility(
              visible: !isVisible,
              child: Padding(
                  padding:
                      const EdgeInsets.only(left: 22.0, right: 22.0, top: 22.0),
                  child: ItemComment(
                      date: state.ticket.getTicketsDetail.first.dateCreate,
                      private: state.ticket.getTicketsDetail.first.private,
                      states: state.ticket,
                      image: state.ticket.getTicketsDetail.first
                                  .getTicketCreator !=
                              null
                          ? state.ticket.getTicketsDetail.first.getTicketCreator
                              .path
                          : "",
                      name: state.ticket.getTicketsDetail.first.getTicketCreator
                          .fullname
                          .toString(),
                      file: state.ticket.getTicketsDetail.first.attaments,
                      title: state.ticket.getTicketsDetail.first.content
                          .toString())),
            ),
            state.ticket.getTicketsDetail.length > 2
                ? Container(
                    padding: EdgeInsets.symmetric(
                      vertical: 0.5,
                      horizontal: MediaQuery.of(context).size.width * 0.1,
                    ),
                    child: Visibility(
                      visible: !isVisible,
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            isVisible = !isVisible;
                          });
                        },
                        // ignore: sort_child_properties_last
                        child: Stack(children: [
                          Container(
                              decoration: BoxDecoration(
                            border: Border.all(
                                color:
                                    const Color.fromARGB(255, 168, 168, 168)),
                          )),
                          Container(
                            padding: const EdgeInsets.only(
                                left: 10.0, bottom: 5.0, top: 5.0),
                            child: CircleAvatar(
                              radius: 16.0,
                              backgroundColor: kD9D9D9,
                              child: Text(
                                '${state.ticket.getTicketsDetail.length - 2}',
                                style: const TextStyle(
                                    fontSize: 13.0, color: Colors.black),
                              ),
                            ),
                          )
                        ], alignment: AlignmentDirectional.centerStart),
                      ),
                    ),
                  )
                : Container(
                    height: 15.0,
                  ),
            Visibility(
              visible: isVisible,
              child: Container(
                padding: const EdgeInsets.only(
                  left: 12.0,
                  right: 12.0,
                  bottom: 12.0,
                ),
                child: ListView.builder(
                  reverse: true,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    return Container(
                      padding: const EdgeInsets.only(
                          top: 10.0, left: 10.0, right: 10.0),
                      child: Column(
                        children: [
                          ItemComment(
                              date: state
                                  .ticket.getTicketsDetail[index].dateCreate,
                              private:
                                  state.ticket.getTicketsDetail[index].private,
                              states: state.ticket,
                              name: state.ticket.getTicketsDetail[index]
                                  .getTicketCreator.fullname
                                  .toString(),
                              title: state
                                  .ticket.getTicketsDetail[index].content
                                  .toString(),
                              image: state.ticket.getTicketsDetail[index]
                                          .getTicketCreator !=
                                      null
                                  ? state.ticket.getTicketsDetail[index]
                                      .getTicketCreator.path
                                      .toString()
                                  : "",
                              file: state
                                  .ticket.getTicketsDetail[index].attaments),
                        ],
                      ),
                    );
                  },
                  itemCount: state.ticket.getTicketsDetail.length,
                ),
              ),
            ),
            Visibility(
              visible: !isVisible,
              child: Padding(
                padding: const EdgeInsets.only(
                    left: 22.0, right: 22.0, bottom: 20.0),
                child: state.ticket.getTicketsDetail.length == 1
                    ? Container()
                    : ItemComment(
                        date: state.ticket.getTicketsDetail.last.dateCreate,
                        private: state.ticket.getTicketsDetail.last.private,
                        states: state.ticket,
                        image: state.ticket.getTicketsDetail.last
                                    .getTicketCreator !=
                                null
                            ? state.ticket.getTicketsDetail.last
                                .getTicketCreator.path
                                .toString()
                            : "",
                        name: state.ticket.getTicketsDetail.last
                            .getTicketCreator.fullname
                            .toString(),
                        file: state.ticket.getTicketsDetail.last.attaments,
                        title: state.ticket.getTicketsDetail.last.content
                            .toString(),
                      ),
              ),
            )
          ],
        ),
      ),
    );
  }

  buildBottom(BuildContext context, TicketDetailState state) {
    return Container(
      color: kF4F4F4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: kColorBorderLine,
                  ),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 15.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  offsetPopup(state.classify, context, state),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Container(
                      color: kWhiteColor,
                      child: TextFormField(
                        focusNode: focusNode,
                        onTap: () {
                          _cubit.changeStateIsShowOption(true);
                        },
                        onChanged: (text) {
                          setState(() {
                            edittingAnswer.text;
                          });
                        },
                        controller: edittingAnswer,
                        maxLines: 3,
                        minLines: 1,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                          focusedBorder: UnderlineInputBorder(
                              borderSide:
                                  new BorderSide(color: Colors.grey[350]!)),
                          enabledBorder: UnderlineInputBorder(
                              borderSide:
                                  new BorderSide(color: Colors.grey[350]!)),
                          hintText: AppString.textWriteaReply,
                          hintStyle:
                              TextStyle(fontSize: textMini, color: kD9D9D9),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                ],
              )),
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
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 1,
                    ),
                    itemBuilder: (BuildContext contexts, int index) {
                      return HeroMode(
                        enabled: false,
                        child: Hero(
                          tag: 'photo',
                          child: InkWell(
                            onTap: () {
                              Navigator.push(context, CupertinoPageRoute(
                                builder: (context) {
                                  return Scaffold(
                                    backgroundColor: kBlackColor,
                                    body: SafeArea(
                                      child: SingleChildScrollView(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            IconButton(
                                                onPressed: () {
                                                  Navigator.pop(context);
                                                },
                                                icon: const Icon(
                                                  Icons
                                                      .keyboard_backspace_rounded,
                                                  color: kWhiteColor,
                                                )),
                                            Center(
                                              child: HeroMode(
                                                enabled: false,
                                                child: Hero(
                                                    child: Image.file(
                                                      File(state
                                                          .images[index].path),
                                                      fit: BoxFit.contain,
                                                    ),
                                                    tag: 'photo'),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ));
                            },
                            child: Stack(
                              children: [
                                Container(
                                  margin: const EdgeInsets.only(left: 20.0),
                                  child: Column(
                                    children: [
                                      Expanded(
                                          flex: 5,
                                          child: Container(
                                            margin: const EdgeInsets.only(
                                                right: 4.0),
                                            decoration: BoxDecoration(
                                                borderRadius:
                                                    const BorderRadius.all(
                                                        Radius.circular(15.0)),
                                                image: DecorationImage(
                                                    fit: BoxFit.cover,
                                                    image: FileImage(File(state
                                                        .images[index].path)))),
                                          )),
                                      Expanded(
                                        flex: 1,
                                        child: ConstrainedBox(
                                          constraints: const BoxConstraints(
                                              maxWidth: 100),
                                          child: Text(
                                            '${File(state.images[index].path).toString().split('/').last}',
                                            style:
                                                const TextStyle(fontSize: 9.0),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Positioned(
                                  left: 95.0,
                                  child: GestureDetector(
                                    onTap: () {
                                      removeImages(contexts, index, state);
                                      _cubit.removeItem(index);
                                    },
                                    child: const Icon(
                                      Icons.remove_circle,
                                      color: Colors.red,
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                )
              : const SizedBox(),
          const SizedBox(
            height: 10.0,
          ),
          state.files.isEmpty
              ? Container()
              : Container(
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
                        padding: const EdgeInsets.only(right: 5.0),
                        child: Stack(
                          children: [
                            Center(
                              child: Column(
                                children: [
                                  GestureDetector(
                                      onTap: () {
                                        OpenFile.open(state.files[index]);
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
                                            padding: const EdgeInsets.only(
                                                left: 5.0),
                                            child: ConstrainedBox(
                                              constraints: BoxConstraints(
                                                  maxHeight:
                                                      MediaQuery.of(context)
                                                              .size
                                                              .height *
                                                          0.08,
                                                  maxWidth: 100),
                                              child: Text(
                                                  '${File(state.files[index].toString().split('/').last)}',
                                                  style: const TextStyle(
                                                      fontSize: 9.0)),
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
                                  removeFile(contexts, index, state);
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
          // if (state.isShowOption)
          _buildItemsOption(context, state)
        ],
      ),
    );
  }

  _buildItemsOption(BuildContext context, TicketDetailState state) {
    return Padding(
      padding: const EdgeInsets.only(left: 15.0, bottom: 5.0),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Expanded(
                  child: GestureDetector(
                      onTap: () {
                        LoadingImage(state.ticket.id);
                      },
                      child: Image.asset(
                        'assets/images/image_2.png',
                        // width: 20.0,
                        // height: 20.0,
                      )),
                ),
                Expanded(
                    child: GestureDetector(
                        onTap: () {
                          getImageFromCamera();
                        },
                        child: Image.asset(
                          'assets/images/camera_2.png',
                          // width: 20.0,
                          // height: 20.0,
                        ))),
                Expanded(
                  child: GestureDetector(
                      onTap: () {
                        getFile();
                      },
                      child: Image.asset(
                        'assets/images/file_2.png',
                        // width: 20.0,
                        // height: 20.0,
                      )),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 7,
            child: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 25.0),
              child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                        context,
                        CupertinoPageRoute(
                            builder: (BuildContext context) =>
                                const MacroScreen()));
                  },
                  child: SvgPicture.asset(
                    'assets/icon/thunder-icon.svg',
                    width: 20.0,
                    height: 20.0,
                    color: k9E9E9E,
                  )),
            ),
          )
        ],
      ),
    );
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
          iconEnabledColor: Colors.blue,
          itemPadding: const EdgeInsets.symmetric(horizontal: 10.0),
          hint: const Text(
            AppString.textPublicReply,
            style: TextStyle(
              fontSize: 12.0,
              color: Colors.blue,
            ),
          ),
          value: classifyComment,
          items: ClassifyComment.values
              .map((item) => DropdownMenuItem(
                    value: item,
                    child: Text(
                      item.classify,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.blue,
                      ),
                    ),
                  ))
              .toList(),

          onChanged: (value) {
            if (value != null) {
              BlocProvider.of<TicketDetailCubit>(context)
                  .changeClassifyComment(value);
            }
          },
          buttonHeight: 30,
          //r  buttonWidth: MediaQuery.of(context).size.width * 0.3,
          itemHeight: 30,
        ),
      );
}
