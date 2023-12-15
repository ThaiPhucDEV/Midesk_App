import 'dart:async';
import 'dart:convert';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:html_editor_enhanced/html_editor.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/action/actionStatus.dart';
import 'package:midesk/libs/widgets/nested_menu_dialog.dart';
import 'package:midesk/model/home/ticket/ticket/newcontact.dart';
import 'package:midesk/utils/funtion_common.dart';
import 'package:path/path.dart' as p;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:open_file/open_file.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import '../../../../../bloc/ticketNew_bloc/ticket_new_cubit.dart';
import '../../../../../components/text_customize.dart';
import '../../../../../lang/l10n/language_constant.dart';
import '../../../../../libs/widgets/nested_category_dialog.dart';
import '../../../../../model/home/contacts/contact.dart';
import '../../../../../model/home/ticket/ticket/category.dart';
import '../../../../../model/user/User.dart';
import '../../../../../model/user/user_locator.dart';
import '../../../../../service/service_location.dart';
import '../../../../../utils/app_string.dart';
import '../../../../../utils/preference_utils.dart';
import '../../setting/screen/Setting_screen.dart';

enum NewScreen { newticket, ticketprofile }

const kGreenColor = Color(0xFF6FC859);

// ignore: must_be_immutable
class ScreenNewTicket extends StatefulWidget {
  ScreenNewTicket(
      {Key? key,
      required this.newContact,
      this.newScreen = NewScreen.newticket})
      : super(key: key);
  Contact newContact;
  NewScreen newScreen;
  @override
  State<ScreenNewTicket> createState() => _ScreenNewTicketState();
  static String getInternal(String name) {
    switch (name) {
      case 'Internal Note':
        return translation(
                locator<NavigationService>().navigatorKey.currentContext!)
            .internal;
      case 'Public Reply':
        return translation(
                locator<NavigationService>().navigatorKey.currentContext!)
            .public;
      default:
        return "";
    }
  }

  static String titlePriority(String title) {
    switch (title) {
      case 'Urgent':
        return translation(
                locator<NavigationService>().navigatorKey.currentContext!)
            .urgent;
      case 'High':
        return translation(
                locator<NavigationService>().navigatorKey.currentContext!)
            .high;
      case 'Normal':
        return translation(
                locator<NavigationService>().navigatorKey.currentContext!)
            .normal;
      case 'Low':
        return translation(
                locator<NavigationService>().navigatorKey.currentContext!)
            .low;
      default:
        return "-";
    }
  }

  static String titleStatus(String title) {
    switch (title) {
      case 'New':
        return translation(
                locator<NavigationService>().navigatorKey.currentContext!)
            .news;
      case 'Open':
        return translation(
                locator<NavigationService>().navigatorKey.currentContext!)
            .open;
      case 'Pending':
        return "Pending";
      case 'Solved':
        return "Solved";
      default:
        return "-";
    }
  }
}

class _ScreenNewTicketState extends State<ScreenNewTicket> {
  GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  // var actions = action();
  late TicketNewCubit cubit;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _formKey2 = GlobalKey<FormState>();
  List persons = [];
  List original = [];
  TextEditingController edittingTitle = TextEditingController();
  TextEditingController edittingName = TextEditingController();
  TextEditingController edittingAnswer = TextEditingController();
  TextEditingController edittingSearch = TextEditingController();
  TextEditingController txtQuery = TextEditingController();
  TextEditingController txtRequesterName = TextEditingController();
  TextEditingController txtRequesterPhone = TextEditingController();
  TextEditingController txtRequesterEmail = TextEditingController();
  TextEditingController txtRequesterAddress = TextEditingController();
  var action = actionChangeStatus();
  Object? selectedRadioStatus;
  bool? resultShowItemFile;
  Object? selectedRadioPriority;
  late List<File> _files = [];
  final ImagePicker imagePicker = ImagePicker();
  List<XFile>? imageFileList = [];
  File? provider;
  var result;
  final _key = GlobalKey<FormState>();
  final List<String> items = [
    AppString.textInternalReply,
    AppString.textPublicReply,
  ];
  String? selectedValue;
  String _dbLabel = '';

  final _priority = ["Urgent", "High", "Normal", "Low"];
  final _colorPri = [
    kUrgentPriority,
    kHighPriority,
    kNormalPriority,
    kLowPriority
  ];

  // var dataAssignee = Ticket.fakeDataAssignee
  Timer? _debounceTimer;
  bool visibility = true;
  Future loadingImage() async {
    // ignore: invalid_use_of_visible_for_testing_member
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

    cubit.loadingImages(dataImage);
  }

  getImageFromGallery(BuildContext context) async {
    List<XFile>? selectedImages = await imagePicker.pickMultiImage();
    if (selectedImages.isNotEmpty) {
      imageFileList!.addAll(selectedImages);
    }
    setState(() {});
  }

  removeImages(BuildContext context, int index, TicketNewState state) {
    if (state.images.isNotEmpty) {
      state.images.removeAt(index);
    }
  }

  removeFile(BuildContext context, int index, TicketNewState state) async {
    if (state.files.isNotEmpty) {
      state.files.removeAt(index);
      setState(() {
        _files;
      });
    }
  }

  Future getImageFromCamera(BuildContext context) async {
    try {
      XFile? image = await ImagePicker().pickImage(source: ImageSource.camera);
      cubit.loadingImageCamera(imagePatch: image!);
    } on PlatformException catch (e) {
      print('object error');
    }
  }

  @override
  void initState() {
    // TODO: implement initState

    super.initState();
    cubit = BlocProvider.of<TicketNewCubit>(context);
    cubit.init();
    cubit.getMacros();
    cubit.initDropdown();
    if (widget.newScreen == NewScreen.ticketprofile) {
      if (locator.get<UserLocator>().getId() == widget.newContact.id) {
        cubit.changeRequest(
            requester: widget.newContact.fullname,
            idRequest: locator.get<UserLocator>().getId(),
            phone: widget.newContact.phone.first.toString());
      } else {
        if (widget.newContact.email.isNotEmpty ||
            widget.newContact.phone.isNotEmpty) {
          cubit.changeRequest(
              requester: widget.newContact.fullname,
              idRequest: widget.newContact.id,
              phone: widget.newContact.phone.first.toString());
        }
      }
    }
    selectedRadioStatus = '-';
    visibility = true;
    selectedRadioPriority = '-';
  }

  setSelectedRadioPriority(Object val) {
    setState(() {
      selectedRadioPriority = val;
      Navigator.pop(context);
    });
  }

  getFile(BuildContext context) async {
    FilePickerResult? rs = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['docx', 'pdf', 'xlsx', 'pptx', 'ppt']);
    var path = rs.toString();
    final extension = p.extension(path);
    result = extension.contains('pdf');

    print('extension');
    if (rs != null) {
      List<XFile> files = rs.paths.map((path) => XFile(path!)).toList();
      cubit.loadingFile(files);
    }
    //print(extension);
    // if (rs != null) {
    //   var p = <String>[];
    //   rs.paths.map((x) {
    //     return p.add(x!);
    //   }).toList();
    //   cubit.loadingFile(p);
    //   //_files!.addAll(rs);
    //   // print('length file ${_files.length}');
    //   // getFile(context);

    // }
  }

  @override
  void dispose() {
    txtQuery.removeListener(_onSearchChange);
    _debounceTimer?.cancel();
    super.dispose();
  }

  String getMessAlert(String value) {
    if (value == "New creation failed, please try again!") {
      return translation(context).alertCreateTicketFail;
    }
    return '';
  }

  bool requestAPI = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: BlocConsumer<TicketNewCubit, TicketNewState>(
          listener: (context, state) {
        if (state.state == StateStatus.success) {
          if (widget.newContact.email.isEmpty &&
              widget.newScreen == NewScreen.ticketprofile &&
              widget.newContact.phone.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                behavior: SnackBarBehavior.floating,
                content: Text(
                    'Email and Phone is empty, please choose another contact!')));
          }
        }
        if (state.state == StateStatus.createRequesterSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Create Requester Successfully!')));
        }
        if (state.state == StateStatus.failure) {
          showDialog(
              context: context,
              builder: (context) {
                return AlertDialog(
                  title: Text(translation(context).fail),
                  content: Text(getMessAlert(state.message)),
                  actions: <Widget>[
                    TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: Text(translation(context).submit)),
                  ],
                );
              });

          // Navigator.of(context).pop<String>(state.message);/
        }

        if (state.state == StateStatus.submitted) {
          Navigator.of(context).pop();
        }
      }, builder: (context, state) {
        if (state.state == StateStatus.loadingImage) {
          return Stack(children: [
            buildBody(context, state),
            Scaffold(
                body: loadingWidget(title: translation(context).loading),
                backgroundColor: Colors.transparent)
          ]);
        }

        return Stack(children: [
          buildBody(context, state),
          // if (state.state == StateStatus.loadingData)
          //   Scaffold(
          //     backgroundColor: Color.fromARGB(179, 17, 16, 16),
          //     body: Center(
          //       child: Container(
          //         height: 200,
          //         width: 300,
          //         child: Dialog(
          //           shape: RoundedRectangleBorder(
          //               borderRadius: BorderRadius.circular(25)),
          //           child: Padding(
          //             padding: const EdgeInsets.only(top: 22.0),
          //             child: ItemLoading(title: 'Loading...'),
          //           ),
          //         ),
          //       ),
          //     ),
          //   )
        ]);
      }),
    );
  }

  Scaffold buildBody(BuildContext context, TicketNewState state) {
    return Scaffold(
        appBar: AppBar(
          elevation: 0,
          title: _buildAppBar(context),
          leading: IconButton(
            icon: const Icon(
              Icons.keyboard_backspace_rounded,
            ),
            onPressed: () => Navigator.of(context).pop(),
            // Navigator.popUntil(context, ModalRoute.withName(RoutePaths.screen_ticketDetail));
          ),
        ),
        key: _scaffoldKey,
        body: BlocBuilder<TicketNewCubit, TicketNewState>(
          builder: (context, state) {
            return Column(children: [
              Container(
                color: Colors.grey[50],
                padding: const EdgeInsets.symmetric(
                    vertical: 12.0, horizontal: 15.0),
                child: Form(
                  key: _formKey2,
                  child: TextFormField(
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    controller: edittingTitle,
                    onChanged: (value) {
                      edittingTitle.text;
                    },
                    minLines: 1,
                    maxLines: 2,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return AppString.textPleaseEnterSubject;
                      }
                    },
                    decoration: InputDecoration(
                      focusedBorder: UnderlineInputBorder(
                          borderSide: new BorderSide(color: Colors.grey[350]!)),
                      enabledBorder: UnderlineInputBorder(
                          borderSide: new BorderSide(color: Colors.grey[350]!)),
                      hintText: translation(context).textWriteSubject,
                      fillColor: Colors.grey[50],
                      filled: true,
                      hintStyle: TextStyle(
                          fontSize: textSmall,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.normal),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 15.0, vertical: 5.0),
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: Form(
                      key: _key,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(5.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                state.request == AppString.textRequester
                                    ? GestureDetector(
                                        onTap: () {
                                          _buildActionRequest(
                                            state: state,
                                            context: context,
                                            title:
                                                translation(context).requester,
                                          );
                                        },
                                        child: Row(
                                          children: [
                                            const CircleAvatar(
                                              minRadius: 3.0,
                                              backgroundColor: Colors.blue,
                                              child: Icon(
                                                Icons.add,
                                                color: Colors.white,
                                              ),
                                            ),
                                            Container(
                                              width: 5,
                                            ),
                                            RichText(
                                                text: TextSpan(
                                                    children: <TextSpan>[
                                                  TextSpan(
                                                      text: translation(context)
                                                          .requester,
                                                      style: TextStyle(
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          color: kBlackColor,
                                                          fontSize: textMedium,
                                                          fontWeight:
                                                              FontWeight.w500)),
                                                  TextSpan(
                                                      text: '*',
                                                      style: TextStyle(
                                                          color: kRedColor,
                                                          fontSize: textMedium,
                                                          fontWeight:
                                                              FontWeight.w500))
                                                ]))
                                          ],
                                        ),
                                      )
                                    : Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              _buildStyleTitle(
                                                  translation(context)
                                                      .requester),
                                              const Text(
                                                '*',
                                                style:
                                                    TextStyle(color: kRedColor),
                                              )
                                            ],
                                          ),
                                          Row(
                                            children: [
                                              _buildStyleTitle(
                                                  AppString.textFrom),
                                              GestureDetector(
                                                onTap: () {
                                                  _buildActionRequest(
                                                    state: state,
                                                    context: context,
                                                    title: translation(context)
                                                        .requester,
                                                  );
                                                },
                                                child: Chip(
                                                    padding: EdgeInsets.zero,
                                                    backgroundColor:
                                                        Colors.grey[50],
                                                    label: Container(
                                                        width: 135,
                                                        child: Text(
                                                          state.request,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ))),
                                              )
                                            ],
                                          )
                                        ],
                                      ),
                                state.department.isEmpty
                                    ? ElevatedButton(
                                        onPressed: () {
                                          // _buildActionAssignee(context);
                                          dialogAssigneeCreate(
                                              state: state, contextt: context);
                                        },
                                        style: ElevatedButton.styleFrom(
                                            backgroundColor: kBlueColor),
                                        child: RichText(
                                            text: TextSpan(children: [
                                          TextSpan(
                                            text: translation(context).assignee,
                                          ),
                                          // TextSpan(
                                          //     text: " *",
                                          //     style: TextStyle(
                                          //       color: kRedColor,
                                          //     ))
                                        ])),
                                      )
                                    : Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          _buildStyleTitle(
                                              translation(context).assignee),
                                          GestureDetector(
                                            onTap: () {
                                              dialogAssigneeCreate(
                                                  state: state,
                                                  contextt: context);
                                            },
                                            child: SizedBox(
                                              width: 135,
                                              child: Align(
                                                alignment: Alignment.topLeft,
                                                child: InputChip(
                                                    shape:
                                                        RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        3)),
                                                    deleteIconColor:
                                                        kWhiteColor,
                                                    onDeleted: () {
                                                      // _buildActionAssignee(context);
                                                      dialogAssigneeCreate(
                                                          state: state,
                                                          contextt: context);
                                                    },
                                                    label: Text(
                                                      state.department,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                          color:
                                                              kGreyTextColor),
                                                    )),
                                              ),
                                            ),
                                          )
                                        ],
                                      )
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              _buildActionPriority(
                                  context,
                                  translation(context).priority,
                                  _buildItemPriority(
                                      context, _priority, _colorPri));
                            },
                            child: Padding(
                                padding: const EdgeInsets.all(5.0),
                                child: state.dbPriority == ''
                                    ? itemColumn(context,
                                        title: _buildStyleTitle(
                                            translation(context).priority))
                                    : itemRow(context,
                                        state: state,
                                        title: _buildStyleTitle(
                                            translation(context).priority),
                                        widget: Text(
                                            ScreenNewTicket.titlePriority(
                                                state.dbPriority),
                                            // state.dbPriority.toString(),
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                                fontSize: textSmall,
                                                color: Colors.white)),
                                        color: state.dbPriority)),
                          ),
                          InkWell(
                            onTap: () async {
                              // _buildActionCategory(context);
                              handleTapCategory(context, state);
                              cubit.removeSelectedCategories();
                            },
                            child: Padding(
                                padding: const EdgeInsets.all(5.0),
                                child: state.onTapCategory.isEmpty
                                    ? itemColumn(context,
                                        title: _buildStyleTitle(
                                            translation(context).category))
                                    : ItemLine(context,
                                        title: _buildStyleTitle(
                                            translation(context).category),
                                        widget: Text(
                                            functionCommon.textCategory([
                                              if (state
                                                  .onTapCategory.isNotEmpty)
                                                for (var item
                                                    in state.onTapCategory)
                                                  item
                                            ]),
                                            maxLines: 10,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: textSmall,
                                            )))),
                          ),
                          InkWell(
                            onTap: () {
                              _buildActionTag(context, state);
                            },
                            child: Padding(
                                padding: const EdgeInsets.all(5.0),
                                child: state.tag == ''
                                    ? itemColumn(context,
                                        title:
                                            _buildStyleTitle(AppString.textTag))
                                    : itemRow(context,
                                        state: state,
                                        title:
                                            _buildStyleTitle(AppString.textTag),
                                        isTag: true,
                                        widget: Text(state.tag,
                                            maxLines: 2,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: textSmall,
                                            )),
                                        color: state.colorTag)),
                          ),
                          InkWell(
                            onTap: () async {
                              handleCallAPILabel(context, state);
                            },
                            child: Padding(
                                padding: const EdgeInsets.all(5.0),
                                child: state.label == ''
                                    ? itemColumn(context,
                                        title: _buildStyleTitle(
                                            translation(context).label))
                                    : itemRow(context,
                                        state: state,
                                        title: _buildStyleTitle(
                                            translation(context).label),
                                        widget: Text(state.label,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: textSmall,
                                            )),
                                        color: state.label)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              _buildBottom(context, state)
            ]);
          },
        ));
  }

  void handleCallAPILabel(BuildContext context, TicketNewState state) async {
    if (requestAPI == false) {
      try {
        //new
        requestAPI = true;
        List<NestedMenuItem> nestedMenuItems = state.labels;
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return BlocProvider.value(
              value: cubit,
              child: NestedMenuPage(
                cubit: state,
                menuItems: nestedMenuItems,
              ),
            );
          },
        );
      } catch (e) {
        print("e.toString()");
        print(e.toString());
        throw UnimplementedError();
      } finally {
        requestAPI = false;
      }
    }
  }

  void handleTapCategory(BuildContext context, TicketNewState state) async {
    if (requestAPI == false) {
      try {
        requestAPI = true;
        List<NestedCategoryItem> nestedMenuItems = state.categorys;

        // ignore: use_build_context_synchronously
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return BlocProvider.value(
              value: cubit,
              child: NestedCategoryPage(
                state: state,
                menuItems: nestedMenuItems,
              ),
            );
          },
        );
      } catch (e) {
        // Handle API call error
      } finally {
        requestAPI = false;
      }
    }
  }

  dialogAssigneeCreate(
      {required BuildContext contextt,
      required TicketNewState state,
      TextEditingController? editingController}) {
    var size = MediaQuery.of(context).size;
    bool loading = true;
    cubit = context.read<TicketNewCubit>();
    cubit.fetchDepartmentsCubit().then((value) => loading = false);
    return showGeneralDialog(
        context: contextt,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(contextt).modalBarrierDismissLabel,
        barrierColor: Colors.black45,
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (BuildContext buildContext, Animation animation,
            Animation secondaryAnimation) {
          return Center(
            child: BlocProvider.value(
              value: cubit,
              child: BlocBuilder<TicketNewCubit, TicketNewState>(
                builder: (context, state) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Container(
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(15.0)),
                        color: kF4F4F4,
                      ),
                      padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 5.0),
                      child: DefaultTextStyle(
                          style: const TextStyle(),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                margin: const EdgeInsets.only(bottom: 10.0),
                                alignment: Alignment.center,
                                child: Text(
                                  translation(context).assignee,
                                  style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 18.0,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              // Card(
                              //   elevation: 0,
                              //   color: kF4F4F4,
                              //   child: Container(
                              //     padding:
                              //         const EdgeInsets.symmetric(horizontal: 10.0),
                              //     child: TextFormField(
                              //       controller: editingController,
                              //       decoration: InputDecoration(
                              //           hintText: AppString.textSearch,
                              //           hintStyle: const TextStyle(color: kCFCFCF),
                              //           suffixIcon: IconButton(
                              //             icon: const Icon(Icons.search),
                              //             onPressed: () {},
                              //           )),
                              //     ),
                              //   ),
                              // )
                              const Divider(
                                  thickness: 1.0, color: Colors.black38),
                              SizedBox(
                                height: size.height * 0.4,
                                child: loading == false
                                    ? ListView.builder(
                                        padding: EdgeInsets.zero,
                                        itemBuilder: (context, index) {
                                          return Card(
                                            child: ListTile(
                                              onTap: () async {
                                                var data = await cubit
                                                    .fetchAgentByDepartmentsCubit(
                                                        id: state.departments[
                                                            index]['team_id']);
                                                Navigator.pop(context);
                                                // ignore: use_build_context_synchronously
                                                dialogAgent(
                                                  id: state.departments[index]
                                                      ['team_id'],
                                                  context: context,
                                                  // state: state,
                                                  data: data,
                                                );
                                              },
                                              title: Text(
                                                state.departments[index]
                                                        ['team_name']
                                                    .toString(),
                                                style: const TextStyle(
                                                  color: kAppBar,
                                                  fontSize: 16.0,
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              leading: CircleAvatar(
                                                  backgroundColor: Colors.amber,
                                                  child: Text(state
                                                      .departments[index]
                                                          ['team_name']
                                                      .toString()[0])),
                                              subtitle: state.departments[index]
                                                              ['countAgent'] ==
                                                          null ||
                                                      state.departments[index]
                                                              ['countAgent'] ==
                                                          0
                                                  ? const Text(
                                                      "0\tMembers",
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    )
                                                  : Text(
                                                      "${state.departments[index]['countAgent']}\tMembers",
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),

                                              //     trailing: const Icon(Icons.arrow_right_sharp),
                                            ),
                                          );
                                        },
                                        itemCount: state.departments.length,
                                        shrinkWrap: true,
                                      )
                                    : const Center(
                                        child: CircularProgressIndicator(
                                            color: kThemeApp)),
                              ),
                              TextButton(
                                  onPressed: () {
                                    cubit.changeAssign(
                                        id: locator.get<UserLocator>().getId(),
                                        data: locator
                                            .get<UserLocator>()
                                            .getUser()
                                            .data_user
                                            .fullname); //assign dung agent_id

                                    Navigator.pop(context);
                                  },
                                  child: Text(
                                    translation(context).takeme,
                                    style: const TextStyle(color: Colors.blue),
                                  ))
                            ],
                          )),
                    ),
                  );
                },
              ),
            ),
          );
        });
  }

  Container ItemLine(BuildContext context, {required title, required widget}) {
    return Container(
      padding: const EdgeInsets.only(bottom: 20.0),
      width: MediaQuery.of(context).size.width * 0.9,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          title,
          const SizedBox(
            height: 8,
          ),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.9,
            child: Container(child: widget),
          )
        ],
      ),
    );
  }

  itemRow(BuildContext context,
      {required title,
      required widget,
      required color,
      bool isTag = false,
      required TicketNewState state}) {
    return Container(
      padding: const EdgeInsets.only(bottom: 20.0),
      width: MediaQuery.of(context).size.width - 100,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
              padding: const EdgeInsets.only(bottom: 0.0),
              width: MediaQuery.of(context).size.width * 0.2,
              child: title),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
            decoration: BoxDecoration(
              color: isTag == false
                  ? buildColor(context, color)
                  : state.colorTag.HexToColor(),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                widget,
                const Padding(
                  padding: EdgeInsets.only(left: 2),
                  child: Icon(
                    Icons.highlight_remove_rounded,
                    size: 15,
                    color: kWhiteColor,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Column itemColumn(BuildContext context, {required title}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Padding(
                padding: const EdgeInsets.only(bottom: 8.0, top: 3.0),
                child: title),
            IconPlus()
          ],
        ),
        Padding(
            padding: const EdgeInsets.symmetric(vertical: 10.0),
            child: _Line(context))
      ],
    );
  }

  Icon IconPlus() {
    return const Icon(
      Icons.add,
      size: 15,
      color: k9E9E9E,
    );
  }

  _buildAppBar(BuildContext context) {
    return BlocBuilder<TicketNewCubit, TicketNewState>(
      builder: (context, state) {
        return Row(
          children: [
            Expanded(
                flex: 5,
                child: Align(
                    child: Text(translation(context).newTicket,
                        style: TextStyle(
                            fontSize: textMedium,
                            fontWeight: FontWeight.bold)))),
            Expanded(
              child: GestureDetector(
                child: Container(
                  //  padding: const EdgeInsets.only(right: 20.0),
                  alignment: Alignment.centerRight,
                  child: state.isSend
                      ? SvgPicture.asset(
                          AppString.sendIcon,
                          height: 20.0,
                          width: 20.0,
                          color: kWhiteColor,
                        )
                      : SvgPicture.asset(
                          'assets/icon/unsend_icon.svg',
                          height: 20.0,
                          color: kWhiteColor,
                          width: 20.0,
                        ),
                ),
                onTap: () async {
                  if (edittingAnswer.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(translation(context).alertDataInvalid)));
                  } else {
                    String content = '';
                    if (state.isAnswerText == true) {
                      content = edittingAnswer.text;
                    } else {
                      var dataa = await controller.getText();
                      content = dataa;
                    }
                    NewContact newContact = NewContact(
                        fullname: state.request,
                        phone: state.phone,
                        email: state.email);
                    if (_formKey2.currentState!.validate()) {
                      if (state.checkKindSend == false) {
                        cubit.createTicket(
                            contact: newContact,
                            content: content,
                            idAssign: state.idAgent,
                            idCategory: state.idCategory,
                            idLabel: state.idLabel,
                            idPriority: state.idPriority,
                            idTag: state.idTag,
                            title: edittingTitle.text);
                      }
                    }
                    if (_formKey2.currentState!.validate()) {
                      if (state.checkKindSend == true) {
                        cubit.createTicketTakeMe(
                            idAgent:
                                locator.get<UserLocator>().getId().toString(),
                            private: state.private,
                            content: content,
                            idAssign: state.idAgent,
                            idCategory: state.idCategory,
                            idLabel: state.idLabel,
                            idPriority: state.idPriority,
                            idTag: state.idTag,
                            title: edittingTitle.text);
                      }
                    }
                  }
                },
              ),
            )
          ],
        );
      },
    );
  }

  _Line(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.91,
      decoration: BoxDecoration(
          border: Border.all(width: 0.5, color: Colors.grey[350]!)),
    );
  }

  dialogAgent(
      {required BuildContext context,
      required int id,
      // required TicketNewState state
      required List<dynamic> data}) {
    cubit.fetchAgentByDepartmentsCubit(id: id);
    showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.black45,
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (BuildContext buildContext, Animation animation,
            Animation secondaryAnimation) {
          return Center(
              child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Container(
                      decoration: BoxDecoration(
                        borderRadius:
                            const BorderRadius.all(Radius.circular(15.0)),
                        color: '#F4F4F4'.HexToColor(),
                      ),

                      //  padding: EdgeInsets.all(15.0),   padding: EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 0.0),
                      padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 5.0),
                      child: DefaultTextStyle(
                          style: const TextStyle(),
                          child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Container(
                                  margin: const EdgeInsets.only(bottom: 10.0),
                                  alignment: Alignment.center,
                                  child: Text(
                                    translation(context).assignee,
                                    style: const TextStyle(
                                        color: Colors.black,
                                        fontSize: 18.0,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const Divider(
                                    thickness: 1.0, color: Colors.black26),
                                // Card(
                                //   elevation: 0,
                                //   color: '#F4F4F4'.HextoColor(),
                                //   child: Container(
                                //     padding: EdgeInsets.symmetric(horizontal: 10.0),

                                //     //    padding: const EdgeInsets.all(10.0),
                                //     child: TextFormField(
                                //       decoration: InputDecoration(
                                //           hintText: 'Search',
                                //           hintStyle:
                                //               TextStyle(color: '#CFCFCF'.HextoColor()),
                                //           suffixIcon: IconButton(
                                //             color: Colors.green,
                                //             icon: const Icon(Icons.search),
                                //             onPressed: () {},
                                //           )),
                                //     ),
                                //   ),
                                // ),
                                SizedBox(
                                    height: MediaQuery.of(context).size.height *
                                        0.4,
                                    child: Column(children: [
                                      Expanded(
                                        child: ListView.builder(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 5),
                                          itemBuilder: (context, index) {
                                            return Card(
                                              child: ListTile(
                                                onTap: () {
                                                  cubit.changeAssign(
                                                      data: data[index]
                                                          ['fullname'],
                                                      id: data[index]['id']);
                                                  Navigator.pop(context);
                                                },
                                                title: Text(
                                                  data[index]['fullname'] ??
                                                      "null name",
                                                  style: TextStyle(
                                                    color:
                                                        '#69BC86'.HexToColor(),
                                                    fontSize: 16.0,
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                leading: CircleAvatar(
                                                    backgroundColor: Colors.red,
                                                    child: Text(data[index]
                                                            ['fullname']
                                                        .toString()[0])),
                                                subtitle: Text(
                                                  data[index]['email'] ??
                                                      "null email",
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            );
                                          },
                                          itemCount: data.length,
                                          shrinkWrap: true,
                                        ),
                                      ),
                                      const SizedBox(height: 16.0)
                                    ]))
                              ])))));
        });
  }

  _buildStyleTitle(String title) => Text(title,
      style: const TextStyle(fontWeight: FontWeight.bold, color: k9E9E9E));

  _buildActionRequest(
      {required BuildContext context,
      required String title,
      required TicketNewState state}) {
    bool loading = true;
    cubit = context.read<TicketNewCubit>();
    cubit.fetchRequester().then((value) => loading = false);
    return showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.black45,
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (BuildContext buildContext, Animation animation,
            Animation secondaryAnimation) {
          return BlocProvider.value(
            value: cubit,
            child: BlocBuilder<TicketNewCubit, TicketNewState>(
              builder: (context, state) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Container(
                      decoration: const BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(15.0)),
                          color: kF4F4F4),
                      padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 0.0),
                      child: DefaultTextStyle(
                          style: const TextStyle(),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                child: Text(
                                  title.toString(),
                                  style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 18.0,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              Card(
                                elevation: 0,
                                color: kF4F4F4,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10.0),
                                  // padding: const EdgeInsets.all(10.0),
                                  child: TextFormField(
                                    onChanged: (_) {
                                      _onSearchChange();
                                    },
                                    controller: txtQuery,
                                    decoration: InputDecoration(
                                        hintText: translation(context).search,
                                        hintStyle:
                                            const TextStyle(color: kCFCFCF),
                                        suffixIcon: IconButton(
                                          icon: const Icon(
                                              Icons.highlight_remove_sharp),
                                          onPressed: () {
                                            txtQuery.clear();
                                          },
                                        )),
                                  ),
                                ),
                              ),
                              BlocBuilder<TicketNewCubit, TicketNewState>(
                                builder: (context, state) {
                                  if (state.state ==
                                      StateStatus.loadingDepartment) {
                                    return const SizedBox(
                                        height: 400.0,
                                        child: Center(
                                            child:
                                                CircularProgressIndicator()));
                                  }
                                  if (state.state == StateStatus.success) {
                                    return SizedBox(
                                      height: 400.0,
                                      child: loading
                                          ? const Center(
                                              child:
                                                  CircularProgressIndicator())
                                          : ListView.builder(
                                              padding: EdgeInsets.zero,
                                              itemBuilder: (context, index) {
                                                return Card(
                                                  child: ListTile(
                                                    onTap: () {
                                                      // state.copyWith(request: req);
                                                      cubit.changeKindSend(
                                                          value: false);
                                                      cubit.changeRequest(
                                                          requester: state
                                                              .contacts
                                                              .data[index]
                                                              .fullname,
                                                          phone: state
                                                              .contacts
                                                              .data[index]
                                                              .phone);
                                                      txtQuery.clear();
                                                      Navigator.pop(context);
                                                    },
                                                    title: Text(
                                                      state.contacts.data[index]
                                                          .fullname,
                                                      style: const TextStyle(
                                                        color: kAppBar,
                                                        fontSize: 16.0,
                                                      ),
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                    leading: CircleAvatar(
                                                      backgroundColor:
                                                          Colors.blue,
                                                      child: Text(state
                                                          .contacts
                                                          .data[index]
                                                          .fullname[0]
                                                          .toString()),
                                                    ),
                                                    subtitle: state
                                                                .contacts
                                                                .data[index]
                                                                .email ==
                                                            ""
                                                        ? Text(
                                                            translation(context)
                                                                .noEmail)
                                                        : Text(
                                                            state
                                                                .contacts
                                                                .data[index]
                                                                .email,
                                                            maxLines: 2,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                  ),
                                                );
                                              },
                                              itemCount:
                                                  state.contacts.data.length,
                                              shrinkWrap: true,
                                            ),
                                    );
                                  }

                                  if (state.state ==
                                      StateStatus.loadDepartmentFailed) {
                                    return SizedBox(
                                      height: 400,
                                      child: Center(
                                        child: Text(
                                          translation(context)
                                              .textSearchFailNameContact,
                                          style: TextStyleCustom
                                              .dynamicLightTextStyle(
                                                  fontStyle: FontStyle.italic,
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w300),
                                        ),
                                      ),
                                    );
                                  }
                                  return const SizedBox(
                                      height: 400.0,
                                      child: Center(
                                          child: CircularProgressIndicator()));
                                },
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8.0),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    TextButton(
                                        onPressed: () {
                                          Navigator.of(context).pop();
                                          addnewdialog();
                                        },
                                        child: Row(
                                          children: [
                                            CircleAvatar(
                                              backgroundColor: Colors.blue,
                                              radius: 10.0,
                                              child:
                                                  Icon(Icons.add, size: 14.0),
                                            ),
                                            Padding(
                                              padding:
                                                  EdgeInsets.only(left: 5.0),
                                              child: Text(
                                                  translation(context).addnew),
                                            )
                                          ],
                                        )),
                                    TextButton(
                                        onPressed: () {
                                          cubit.changeRequest(
                                              idRequest: locator
                                                  .get<UserLocator>()
                                                  .getUser()
                                                  .data_user
                                                  .agent_id,
                                              requester: locator
                                                  .get<UserLocator>()
                                                  .getUser()
                                                  .data_user
                                                  .fullname);
                                          cubit.changeKindSend(value: true);
                                          Navigator.pop(context);
                                        },
                                        child: Text(
                                          translation(context).takeme,
                                          style: const TextStyle(
                                              color: Colors.blue),
                                        ))
                                  ],
                                ),
                              )
                            ],
                          )),
                    ),
                  ),
                );
              },
            ),
          );
        }).whenComplete(() {
      txtQuery.clear();
    });
  }

  void debouncing({required Function() function, int waitForMs = 1000}) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(Duration(milliseconds: waitForMs), function);
  }

  void _onSearchChange() {
    debouncing(
      function: () {
        print('get search from keyword: ${txtQuery.text}');
        cubit.searchContactsCubit(data: txtQuery.text);
      },
    );
  }

  addnewdialog() async {
    return showDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.black45,
        builder: (context) {
          return BlocBuilder<TicketNewCubit, TicketNewState>(
              builder: (context, state) {
            return Dialog(
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(20.0))),
                backgroundColor: kF4F4F4,
                child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: DefaultTextStyle(
                        style: const TextStyle(),
                        child: Form(
                            key: _formKey,
                            child: SingleChildScrollView(
                                child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Container(
                                      alignment: Alignment.center,
                                      child: Text(translation(context).create,
                                          style: const TextStyle(
                                              color: kBlackColor,
                                              fontSize: 18.0,
                                              fontWeight: FontWeight.bold))),
                                  const Padding(
                                    padding: EdgeInsets.only(bottom: 12.0),
                                    child: Divider(
                                      color: kBlackColor,
                                      thickness: 2,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      _buildStyleTitle(
                                          translation(context).fullname),
                                      const Text('*',
                                          style: TextStyle(color: kRedColor))
                                    ],
                                  ),
                                  textFieldRequester(
                                      controller: txtRequesterName),
                                  Row(
                                    children: [
                                      _buildStyleTitle(
                                          translation(context).phone),
                                      const Text('*',
                                          style: TextStyle(color: kRedColor))
                                    ],
                                  ),
                                  textFieldRequester(
                                      type: TextInputType.number,
                                      controller: txtRequesterPhone),
                                  _buildStyleTitle(AppString.textEmail),
                                  textFieldNoCondition(
                                      controller: txtRequesterEmail,
                                      isEmail: true),
                                  _buildStyleTitle(
                                      translation(context).address),
                                  textFieldNoCondition(
                                      controller: txtRequesterAddress),
                                  Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(),
                                        TextButton(
                                            onPressed: () {
                                              if (_formKey.currentState!
                                                  .validate()) {
                                                NewContact data = NewContact(
                                                    fullname:
                                                        txtRequesterName.text,
                                                    phone:
                                                        txtRequesterPhone.text,
                                                    email:
                                                        txtRequesterEmail.text,
                                                    address: txtRequesterAddress
                                                        .text);

                                                cubit
                                                    .createRequester(data)
                                                    .then((value) {
                                                  // cubit.changeRequest(
                                                  //     data: data.fullname);

                                                  txtRequesterName.clear();
                                                  txtRequesterPhone.clear();
                                                  txtRequesterEmail.clear();
                                                  txtRequesterAddress.clear();
                                                  Navigator.pop(context);
                                                });
                                              }
                                            },
                                            child: Text(
                                                translation(context).submit,
                                                style: const TextStyle(
                                                    color: Colors.blue)))
                                      ])
                                ]))))));
          });
        });
  }

  final _numberOnlyRegex = RegExp(r'^[0-9]+$');
  bool containsNonNumeric(String text) {
    return !_numberOnlyRegex.hasMatch(text);
  }

  bool isValidEmail(String email) {
    String emailPattern = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
    RegExp regExp = RegExp(emailPattern);
    return regExp.hasMatch(email);
  }

  Widget textFieldRequester(
      {required TextEditingController controller, TextInputType? type}) {
    return SizedBox(
        child: Card(
            elevation: 0,
            color: kF4F4F4,
            child: TextFormField(
                keyboardType: type,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return translation(context).emptyData;
                  }
                  // return null;
                  if (type == TextInputType.number) {
                    bool hasNonNumeric = containsNonNumeric(value);
                    if (hasNonNumeric == true) {
                      return translation(context).alertContainCharacter;
                    }
                    if (value.length < 8 || value.length > 15) {
                      return translation(context).alertlengthPhone;
                    }
                  }
                },
                textInputAction: TextInputAction.next,
                controller: controller,
                style: const TextStyle(fontWeight: FontWeight.bold),
                onChanged: (_) {},
                decoration: InputDecoration(
                    suffixIcon: IconButton(
                        onPressed: () => controller.clear(),
                        icon: const Icon(Icons.highlight_remove_sharp)),
                    isDense: true,
                    focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey[350]!)),
                    enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey[350]!))))));
  }

  textFieldNoCondition(
      {required TextEditingController controller,
      TextInputType? type,
      bool? isEmail = false}) {
    return SizedBox(
      child: Card(
        elevation: 0,
        color: kF4F4F4,
        child: TextFormField(
            textInputAction: TextInputAction.next,
            controller: controller,
            style: const TextStyle(fontWeight: FontWeight.bold),
            onChanged: (_) {},
            validator: (value) {
              if (isEmail! && value != null) {
                if (!value.contains("@") && value.isNotEmpty) {
                  return translation(context).alertEmailContain;
                }
                if (isValidEmail(value) == false && value.isNotEmpty) {
                  return translation(context).alertEmailFormat;
                }
              }
            },
            decoration: InputDecoration(
                suffixIcon: IconButton(
                    onPressed: () {
                      controller.clear();
                    },
                    icon: const Icon(Icons.highlight_remove_sharp)),
                isDense: true,
                focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey[350]!)),
                enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey[350]!)))),
      ),
    );
  }

  _buildActionLabel(BuildContext context, TicketNewState state,
      List<dynamic> data, String title,
      {int idParent = 0}) {
    cubit = BlocProvider.of<TicketNewCubit>(context);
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
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Container(
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(15.0)),
                    color: kEFEFEF,
                  ),
                  child: DefaultTextStyle(
                      style: const TextStyle(color: Colors.black),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            alignment: Alignment.center,
                            padding:
                                const EdgeInsets.only(top: 20.0, bottom: 0.0),
                            child: Text(title,
                                style: const TextStyle(
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold)),
                          ),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 20.0),
                            child: Card(
                              elevation: 0,
                              color: kEFEFEF,
                              child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10.0),
                                  child: const Divider(
                                      thickness: 1.5, color: Colors.black26)
                                  // child: TextFormField(
                                  //   controller: edittingSearch,
                                  //   decoration: InputDecoration(
                                  //       hintText: AppString.textSearch,
                                  //       hintStyle:const  TextStyle(color: kCFCFCF),
                                  //       suffixIcon: IconButton(
                                  //         icon:const  Icon(Icons.search),
                                  //         onPressed: () {},
                                  //       )),
                                  // ),
                                  ),
                            ),
                          ),
                          Container(
                            height: MediaQuery.of(context).size.height * 0.286,
                            padding: const EdgeInsets.only(bottom: 15.0),
                            child: _buildItemLabel(
                              context,
                              translation(context).label,
                              data,
                              state,
                            ),
                          )
                        ],
                      ))),
            ),
          );
        });
  }

  _buildActionTag(BuildContext context, TicketNewState state) {
    cubit.getTags();
    edittingSearch.clear();
    return showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.black45,
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (BuildContext buildContext, Animation animation,
            Animation secondaryAnimation) {
          return BlocProvider.value(
            value: cubit,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Container(
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(15.0)),
                      color: kF4F4F4,
                    ),
                    child: DefaultTextStyle(
                        style: const TextStyle(color: Colors.black),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              alignment: Alignment.center,
                              padding:
                                  const EdgeInsets.only(top: 20.0, bottom: 0.0),
                              child: const Text(AppString.textTag,
                                  style: TextStyle(
                                      fontSize: 16.0,
                                      fontWeight: FontWeight.bold)),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20.0),
                              child: Card(
                                elevation: 0,
                                color: kF4F4F4,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10.0),
                                  // child: const Divider(
                                  //   thickness: 1.5,
                                  //   color: Colors.black26,
                                  // )
                                  child: TextFormField(
                                    onChanged: (data) {
                                      if (data.isEmpty) {
                                        cubit.getTags();
                                      }
                                      cubit.searchTagCubit(edittingSearch.text);
                                    },
                                    controller: edittingSearch,
                                    decoration: InputDecoration(
                                        hintText: translation(context).search,
                                        hintStyle:
                                            const TextStyle(color: kCFCFCF),
                                        suffixIcon: IconButton(
                                          icon: const Icon(
                                              Icons.highlight_remove_sharp),
                                          onPressed: () {
                                            edittingSearch.clear();
                                            cubit.getTags();
                                          },
                                        )),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              height:
                                  MediaQuery.of(context).size.height * 0.270,
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 15.0),
                                child: _buildItemTag(context),
                              ),
                            )
                          ],
                        ))),
              ),
            ),
          );
        });
  }

  _buildActionPriority(BuildContext context, dynamic txt, Widget widget) {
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
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Container(
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(15.0)),
                    color: kF4F4F4,
                  ),
                  child: DefaultTextStyle(
                      style: const TextStyle(color: Colors.black),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            alignment: Alignment.center,
                            padding:
                                const EdgeInsets.only(top: 20.0, bottom: 15.0),
                            child: Text(txt,
                                style: const TextStyle(
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold)),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20.0),
                            child: Divider(color: Colors.black),
                          ),
                          Container(
                            height: MediaQuery.of(context).size.height * 0.285,
                            padding: const EdgeInsets.only(bottom: 15.0),
                            child: widget,
                          )
                        ],
                      ))),
            ),
          );
        });
  }

  _buildItemLabel(BuildContext context, dynamic title, List<dynamic> data,
      TicketNewState state) {
    return ListView(shrinkWrap: true, padding: EdgeInsets.zero, children: [
      for (var item in data)
        GestureDetector(
          onTap: () async {
            if (item['childs'].isEmpty ||
                item['childs'] == null ||
                item['childs'] == []) {
              cubit.changeLabel(
                idLabel: item['id'].toString(),
                data: item['name'],
              );
              Navigator.pop(context);
            } else {
              Navigator.pop(context);
              var list2 = await cubit.getLabelsCubit(idParent: item['id']);
              _buildActionLabel(
                context,
                state,
                list2,
                item['name'],
                idParent: item['id'],
              );
            }
          },
          child: Container(
            color: Colors.white,
            margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
            padding: const EdgeInsets.all(10.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(item['name'].toString()),
                (item['childs'] == null || item['childs'].isEmpty)
                    ? const Icon(null)
                    : const Icon(Icons.arrow_right)
              ],
            ),
          ),
        )
    ]);
  }

  _buildItemLabelChild(
      BuildContext context, List title, List<dynamic> length, Widget widget) {
    return ListView.builder(
        padding: EdgeInsets.zero,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              setState(() {
                _dbLabel = title[index].toString();
              });
              Navigator.pop(context);
            },
            child: Container(
              color: Colors.white,
              margin:
                  const EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
              padding: const EdgeInsets.all(10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [Text(title[index].toString()), widget],
              ),
            ),
          );
        },
        itemCount: length.length,
        shrinkWrap: true);
  }

  buildColor(BuildContext context, var value) {
    dynamic color;
    if (value == AppString.textOpen) {
      color = kOpenStatus;
    } else if (value == AppString.textSolved) {
      color = kSolvedStatus;
    } else if (value == AppString.textNew) {
      color = kNewStatus;
    } else if (value == AppString.textPending) {
      color = kPendingStatus;
    } else if (value == AppString.textMidesk) {
      color = kMideskTag;
    } else if (value == AppString.textMiCXM) {
      color = kMiCXMTag;
    } else if (value == AppString.textMiPCX) {
      color = kMiPBXTag;
    } else if (value == AppString.textMisscall) {
      color = kMisscallTag;
    } else if (value == AppString.textUrgent) {
      color = kUrgentPriority;
    } else if (value == AppString.textHigh) {
      color = kHighPriority;
    } else if (value == AppString.textNormal) {
      color = kNormalPriority;
    } else if (value == AppString.textLow) {
      color = kLowPriority;
    } else {
      color = KOther;
    }
    return color;
  }

  _buildItemTag(BuildContext context) {
    return BlocBuilder<TicketNewCubit, TicketNewState>(
      builder: (context, state) {
        if (state.state == StateStatus.searchFailed) {
          return Column(children: [
            Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Center(
                    child: Text(translation(context).textSearchFailNameContact,
                        style: TextStyleCustom.dynamicLightTextStyle(
                            fontStyle: FontStyle.italic)))),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              Padding(
                  padding: const EdgeInsets.only(right: 24.0),
                  child: Text(translation(context).suggest,
                      style: TextStyleCustom.dynamicLightTextStyle(
                          fontStyle: FontStyle.italic,
                          fontSize: 13,
                          fontWeight: FontWeight.w400)))
            ]),
            Expanded(child: buildSuccess(state, context))
          ]);
        }
        return buildSuccess(state, context);
      },
    );
  }

  Scrollbar buildSuccess(TicketNewState state, BuildContext context) {
    return Scrollbar(
      child: ListView(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        children: [
          for (var item in state.tags)
            GestureDetector(
              onTap: () {
                cubit.changeTag(
                    data: item.name,
                    idTag: item.idTag.toString(),
                    colorTag: item.color);
                Navigator.pop(context);
              },
              child: Container(
                  color: Colors.white,
                  margin: const EdgeInsets.symmetric(
                      horizontal: 20.0, vertical: 5.0),
                  padding: const EdgeInsets.all(10.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(item.name),
                      Container(
                        color: item.color.toString().HexToColor(),
                        height: 20.0,
                        width: 20.0,
                      )
                    ],
                  )),
            ),
        ],
      ),
    );
  }

  _buildItemPriority(
      BuildContext context, List<dynamic> status, dynamic color) {
    return BlocBuilder<TicketNewCubit, TicketNewState>(
      builder: (context, state) {
        return ListView.builder(
            padding: EdgeInsets.zero,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () {
                  cubit.changePriority(status[index].toString());
                  cubit.changeIdPriority(index);
                  print(state.idPriority.toString());
                  Navigator.pop(context);
                },
                child: Container(
                    color: Colors.white,
                    margin: const EdgeInsets.symmetric(
                        horizontal: 20.0, vertical: 5.0),
                    padding: const EdgeInsets.all(10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(ScreenNewTicket.titlePriority(status[index])),
                        Container(
                          color: color[index],
                          height: 20.0,
                          width: 20.0,
                        )
                      ],
                    )),
              );
            },
            itemCount: status.length,
            shrinkWrap: true);
      },
    );
  }

  String? isSelected;
  // String initMic = "Báo giá";
  _offsetPopup(TicketNewState state) => DropdownButtonHideUnderline(
          child:
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        DropdownButton2(
            itemPadding: const EdgeInsets.only(left: 10),
            iconEnabledColor: Colors.blue,
            dropdownDecoration: const BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(10.0))),
            hint: Text(translation(context).internal,
                style: const TextStyle(fontSize: 12, color: Colors.blue)),
            items: items
                .map((item) => DropdownMenuItem<String>(
                    value: item,
                    child: Text(ScreenNewTicket.getInternal(item),
                        style: const TextStyle(
                            fontSize: 12.0, color: Colors.blue))))
                .toList(),
            value: selectedValue,
            onChanged: (value) {
              int data = (value == "Internal Note") ? 0 : 1;
              setState(() {
                selectedValue = value.toString();
                cubit.changePrivate(data: data);
              });
            },
            offset: const Offset(0.0, 80.0),
            buttonHeight: 30,
            itemHeight: 30),
        DropdownButton2(
            dropdownDecoration: const BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(10.0))),
            offset: const Offset(0.0, 12.0),
            dropdownMaxHeight: 100,
            alignment: AlignmentDirectional.center,
            itemPadding: EdgeInsets.zero,
            hint: state.macros.isEmpty
                ? Container(
                    child: const CircularProgressIndicator(),
                    width: 18.0,
                    height: 18.0)
                : Text(translation(context).macros,
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                    overflow: TextOverflow.ellipsis),
            value: isSelected,
            scrollbarAlwaysShow: true,
            items: <DropdownMenuItem>[
              for (var i in state.macros)
                DropdownMenuItem<String>(
                    value: i.action.value,
                    onTap: () async {
                      await cubit.changeDataMacro(i);
                      edittingTitle.text = cubit.changeTitle(i.action.value);
                      edittingAnswer.text = cubit.changeEdittingAnswer(
                          i.action.value, i.action.type);
                      controller.clear();
                      controller.insertHtml(i.answer);
                    },
                    child: SizedBox(
                        width: 120,
                        child: Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: Text(i.action.value,
                                maxLines: 2, overflow: TextOverflow.ellipsis))))
            ],
            onChanged: (data) {
              setState(() {
                isSelected = data;
              });
            })
      ]));

  final HtmlEditorController controller = HtmlEditorController();
  _buildBottom(BuildContext context, TicketNewState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
            decoration: const BoxDecoration(
              color: kF4F4F4,
              border: Border(
                top: BorderSide(color: kColorBorderLine),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _offsetPopup(state),
                Container(
                    color: kWhiteColor,
                    child: state.dataMic.action.type == 'public_reply' ||
                            state.dataMic.action.type == 'private_reply'
                        ? TextFormField(
                            onChanged: (value) {
                              if (value.isEmpty) {
                                cubit.isSend(false);
                              } else {
                                cubit.isSend(true);
                              }
                            },
                            controller: edittingAnswer,
                            maxLines: 3,
                            minLines: 1,
                            decoration: InputDecoration(
                              focusedBorder: UnderlineInputBorder(
                                  borderSide:
                                      BorderSide(color: Colors.grey[350]!)),
                              enabledBorder: UnderlineInputBorder(
                                  borderSide:
                                      BorderSide(color: Colors.grey[350]!)),
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              hintText:
                                  translation(context).textEnteradescription,
                              hintStyle: const TextStyle(
                                  fontSize: 13.0, color: kD9D9D9),
                              border: InputBorder.none,
                            ),
                          )
                        : GestureDetector(
                            onTap: () {
                              if (!kIsWeb) {
                                controller.clearFocus();
                              }
                            },
                            child: Container(
                              height: 200,
                              child: SingleChildScrollView(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    HtmlEditor(
                                      controller: controller,
                                      htmlEditorOptions: HtmlEditorOptions(
                                          hint: 'Your text here...',
                                          shouldEnsureVisible: true,
                                          initialText: state.dataMic.answer),
                                      htmlToolbarOptions: HtmlToolbarOptions(
                                        toolbarItemHeight: 20,
                                        toolbarPosition: ToolbarPosition
                                            .aboveEditor, //by default
                                        toolbarType: ToolbarType
                                            .nativeScrollable, //by default
                                        onButtonPressed: (ButtonType type,
                                            bool? status,
                                            Function? updateStatus) {
                                          print(
                                              "button '${describeEnum(type)}' pressed, the current selected status is $status");
                                          return true;
                                        },
                                        onDropdownChanged: (DropdownType type,
                                            dynamic changed,
                                            Function(dynamic)?
                                                updateSelectedItem) {
                                          print(
                                              "dropdown '${describeEnum(type)}' changed to $changed");
                                          return true;
                                        },
                                        mediaLinkInsertInterceptor:
                                            (String url, InsertFileType type) {
                                          print(url);
                                          return true;
                                        },
                                        mediaUploadInterceptor:
                                            (PlatformFile file,
                                                InsertFileType type) async {
                                          print(file.name); //filename
                                          print(file.size); //size in bytes
                                          print(file
                                              .extension); //file extension (eg jpeg or mp4)
                                          return true;
                                        },
                                      ),
                                      otherOptions:
                                          const OtherOptions(height: 350),
                                      callbacks: Callbacks(onBeforeCommand:
                                              (String? currentHtml) {
                                        print(
                                            'html before change is $currentHtml');
                                      }, onChangeContent: (String? changed) {
                                        print('content changed to $changed');
                                      }, onChangeCodeview: (String? changed) {
                                        print('code changed to $changed');
                                      }, onChangeSelection:
                                              (EditorSettings settings) {
                                        print(
                                            'parent element is ${settings.parentElement}');
                                        print(
                                            'font name is ${settings.fontName}');
                                      }, onDialogShown: () {
                                        print('dialog shown');
                                      }, onEnter: () {
                                        print('enter/return pressed');
                                      }, onFocus: () {
                                        print('editor focused');
                                      }, onBlur: () {
                                        print('editor unfocused');
                                      }, onBlurCodeview: () {
                                        print(
                                            'codeview either focused or unfocused');
                                      }, onInit: () {
                                        print('init');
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
                                          onImageUploadError: (FileUpload? file,
                                              String? base64Str,
                                              UploadError error) {
                                        print(describeEnum(error));
                                        print(base64Str ?? '');
                                        if (file != null) {
                                          print(file.name);
                                          print(file.size);
                                          print(file.type);
                                        }
                                      }, onKeyDown: (int? keyCode) {
                                        print('$keyCode key downed');
                                        print(
                                            'current character count: ${controller.characterCount}');
                                      }, onKeyUp: (int? keyCode) {
                                        print('$keyCode key released');
                                      }, onMouseDown: () {
                                        print('mouse downed');
                                      }, onMouseUp: () {
                                        print('mouse released');
                                      }, onNavigationRequestMobile:
                                              (String url) {
                                        print(url);
                                        return NavigationActionPolicy.ALLOW;
                                      }, onPaste: () {
                                        print('pasted into editor');
                                      }, onScroll: () {
                                        print('editor scrolled');
                                      }),
                                      plugins: [
                                        SummernoteAtMention(
                                            getSuggestionsMobile:
                                                (String value) {
                                              var mentions = <String>[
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
                                            onSelect: (String value) {
                                              print(value);
                                            }),
                                      ],
                                    ),
                                    // TextButton(
                                    //   style: TextButton.styleFrom(
                                    //       backgroundColor: Theme.of(context)
                                    //           .colorScheme
                                    //           .secondary),
                                    //   onPressed: () {
                                    //     controller.insertHtml(
                                    //         HtmlEditorExampleState.dataFake);
                                    //   },
                                    //   child: Text('Insert HTML',
                                    //       style:
                                    //           TextStyle(color: Colors.white)),
                                    // ),
                                  ],
                                ),
                              ),
                            ),
                          )),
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
                                                  tag: 'photo',
                                                  child: Image.file(
                                                    File(state
                                                        .images[index].path),
                                                    fit: BoxFit.contain,
                                                  )),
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
                                          margin:
                                              const EdgeInsets.only(right: 4.0),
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
                                        constraints:
                                            const BoxConstraints(maxWidth: 100),
                                        child: Text(
                                          maxLines: 1,
                                          '${File(state.images[index].path).toString().split('/').last}',
                                          style: const TextStyle(
                                              fontSize: 9.0,
                                              overflow: TextOverflow.ellipsis),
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
                                    cubit.removeItem(index);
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
        state.files.isEmpty
            ? Container()
            : Container(
                color: kF4F4F4,
                padding: const EdgeInsets.only(left: 15.0),
                height: MediaQuery.of(context).size.height * 0.075,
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
                                          padding:
                                              const EdgeInsets.only(left: 5.0),
                                          child: ConstrainedBox(
                                            constraints: const BoxConstraints(
                                              maxWidth: 120,
                                              maxHeight: 25,
                                            ),
                                            child: Text(
                                                '${File(state.files[index].path.split('/').last)}',
                                                style: const TextStyle(
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    fontSize: 8.0),
                                                maxLines: 2),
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
        _buildItemsOption(context, state),
      ],
    );
  }

  _buildItemsOption(BuildContext context, TicketNewState state) {
    return Container(
        color: kF4F4F4,
        padding: const EdgeInsets.only(right: 15, left: 8, top: 12, bottom: 12),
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
                        height: 20.0,
                        width: 20.0,
                        color: kGreyTextColor,
                      )),
                ),
                Expanded(
                    child: GestureDetector(
                        onTap: () {
                          getImageFromCamera(context);
                        },
                        child: Image.asset(
                          'assets/images/camera_4.png',
                          height: 28.0,
                          width: 28.0,
                          color: kGreyTextColor,
                        ))),
                Expanded(
                  child: GestureDetector(
                      onTap: () async {
                        getFile(context);
                      },
                      child: Image.asset(
                        'assets/images/attachment_4.png',
                        height: 28.0,
                        width: 28.0,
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
                        onTap: () async {
                          if (edittingAnswer.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content:
                                  Text(translation(context).alertDataInvalid),
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: kRedColor,
                            ));
                          } else {
                            String content = '';
                            if (state.isAnswerText == true) {
                              content = edittingAnswer.text;
                            } else {
                              var dataa = await controller.getText();
                              content = dataa;
                            }
                            NewContact newContact = NewContact(
                                fullname: state.request, phone: state.phone);
                            if (_formKey2.currentState!.validate()) {
                              if (state.checkKindSend == false) {
                                cubit.createTicket(
                                    contact: newContact,
                                    content: content,
                                    idAssign: state.idAgent,
                                    idCategory: state.idCategory,
                                    idLabel: state.idLabel,
                                    idPriority: state.idPriority,
                                    idTag: state.idTag,
                                    title: edittingTitle.text);
                              }
                            }
                            if (_formKey2.currentState!.validate()) {
                              if (state.checkKindSend == true) {
                                cubit.createTicketTakeMe(
                                    idAgent: locator
                                        .get<UserLocator>()
                                        .getId()
                                        .toString(),
                                    private: state.private,
                                    content: content,
                                    idAssign: state.idAgent,
                                    idCategory: state.idCategory,
                                    idLabel: state.idLabel,
                                    idPriority: state.idPriority,
                                    idTag: state.idTag,
                                    title: edittingTitle.text);
                              }
                            }
                          }
                        },
                        child: SvgPicture.asset(AppString.sendIcon,
                            height: 22.0,
                            width: 22.0,
                            color: (state.isSend == true)
                                ? Colors.blue
                                : kGreyTextColor)),
                    if (state.isSend == true)
                      Positioned(
                          left: 9.0,
                          child: Container(
                              decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(10.0)),
                              height: 8.0,
                              width: 8.0))
                  ])))
        ]));
  }
}
