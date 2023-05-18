import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/bloc/contact_bloc/cubit/contact_cubit.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/model/home/contacts/contacts.dart';
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:midesk/action/actionStatus.dart';
import 'package:midesk/model/home/ticket/ticket/newcontact.dart';
import 'package:midesk/utils/funtion_common.dart';
import 'package:path/path.dart' as p;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:open_file/open_file.dart';

import 'package:midesk/accessories/style/HexColor.dart';
import '../../../../../accessories/size/scale_size.dart';
import '../../../../../action/actionDialogAssignee.dart';
import '../../../../../bloc/ticketNew_bloc/ticket_new_cubit.dart';
import '../../../../../components/text_customize.dart';
import '../../../../../model/home/contacts/contact.dart';
import '../../../../../model/user/User.dart';
import '../../../../../utils/app_string.dart';
import '../../../../../utils/preference_utils.dart';

enum NewScreen { newticket, ticketprofile }

const kGreenColor = Color(0xFF6FC859);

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
}

class _ScreenNewTicketState extends State<ScreenNewTicket> {
  var userMap = jsonDecode(PreferenceUtils.getString('profile')!);
  GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  // var actions = action();
  late TicketNewCubit cubit;
  late TicketDetailCubit cubitDetails;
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
  var _dbStatus = ValueNotifier<String>('');
  late List<XFile> _image = [];
  late List<File> _files = [];
  final ImagePicker imagePicker = ImagePicker();
  List<XFile>? imageFileList = [];
  File? provider;
  var result;
  final _key = GlobalKey<FormState>();
  // String? _dbStatus = '';R
  String _dbCategory = '';
  String _dbLabel = '';
  final List<String> items = [
    AppString.textPublicReply,
    AppString.textInternalReply
  ];
  String? selectedValue;

  final _status = [
    "New",
    "Open",
    "Pending",
    "Solved",
  ];

  final _priority = ["Urgent", "High", "Normal", "Low"];
  final _colorPri = [
    kUrgentPriority,
    kHighPriority,
    kNormalPriority,
    kLowPriority
  ];
  final _tag = ['Midesk', 'MiCXM', 'MiPBX', 'miscall'];
  final List<Color> _colorTag = [
    kMideskTag,
    kMiCXMTag,
    kMiPBXTag,
    kMisscallTag
  ];
  // var dataAssignee = Ticket.fakeDataAssignee
  Timer? _debounceTimer;
  bool visibility = true;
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

    cubit.loadingImages(dataImage);
  }

  getImageFromGallery(BuildContext context) async {
    List<XFile>? selectedImages = await imagePicker.pickMultiImage();
    if (selectedImages.isNotEmpty) {
      imageFileList!.addAll(selectedImages);
    }
    setState(() {
      _image = imageFileList!;
    });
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

    var userMap = jsonDecode(PreferenceUtils.getString("profile")!);
    var user = User.fromJson(userMap!);
    var id = user.data_user.agent_id;
    cubit = BlocProvider.of<TicketNewCubit>(context);
    cubit.init();
    if (widget.newScreen == NewScreen.ticketprofile) {
      if (id == widget.newContact.id) {
        cubit.changeRequest(
            requester: widget.newContact.fullname,
            idRequest: id,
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

  showCategories(
      {int? ticketId,
      required int parentId,
      required List<dynamic> list,
      required BuildContext context}) {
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
                  // ignore: sort_child_properties_last
                  child: DefaultTextStyle(
                      style: const TextStyle(color: Colors.black),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            child: const Text(AppString.textCategory,
                                style: TextStyle(
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold)),
                            alignment: Alignment.center,
                            padding:
                                const EdgeInsets.only(top: 20.0, bottom: 0.0),
                          ),
                          Container(
                            margin:
                                const EdgeInsets.symmetric(horizontal: 30.0),
                            child: Card(
                              elevation: 0,
                              color: kEFEFEF,
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 10.0),
                                child: TextFormField(
                                  controller: edittingSearch,
                                  decoration: InputDecoration(
                                      hintText: AppString.textSearch,
                                      hintStyle: TextStyle(color: kCFCFCF),
                                      suffixIcon: IconButton(
                                        icon: Icon(Icons.search),
                                        onPressed: () {},
                                      )),
                                ),
                              ),
                            ),
                          ),
                          Container(
                            height: MediaQuery.of(context).size.height * 0.286,
                            padding: const EdgeInsets.only(bottom: 15.0),
                            child: ListView(
                              padding: EdgeInsets.only(top: 5.0),
                              shrinkWrap: true,
                              children: [
                                for (var item in list)
                                  Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 20.0),
                                    child: Card(
                                      child: InkWell(
                                        onTap: () async {
                                          if (item['childs'] == null ||
                                              item['childs'].isEmpty) {
                                            cubit.onTapCategoryCubit(
                                              item['name'].toString(),
                                            );
                                            cubit
                                                .changeCategory(
                                                    data:
                                                        item['name'].toString(),
                                                    idcate:
                                                        item['id'].toString())
                                                .whenComplete(() =>
                                                    Navigator.of(context)
                                                        .pop());
                                            cubit.onTapCategoryCubit(
                                              item['name'].toString(),
                                            );
                                          } else {
                                            Navigator.of(context).pop();
                                            var list2 =
                                                await cubit.getCategorysCubit(
                                                    idParent: item['id']);
                                            cubit.onTapCategoryCubit(
                                              item['name'].toString(),
                                            );
                                            // ignore: use_build_context_synchronously
                                            showCategories(
                                                context: context,
                                                ticketId: ticketId,
                                                parentId: item['id'],
                                                list: list2);
                                          }
                                        },
                                        child: Container(
                                          color: Colors.white,
                                          margin: EdgeInsets.symmetric(
                                              horizontal: 5.0, vertical: 5.0),
                                          padding: EdgeInsets.all(10.0),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              SizedBox(
                                                width: SizeExtension.maxWidth *
                                                    0.55,
                                                child: Text(item['name'],
                                                    overflow:
                                                        TextOverflow.ellipsis),
                                              ),
                                              (item['childs'] == null ||
                                                      item['childs'].isEmpty)
                                                  ? Icon(null)
                                                  : Icon(Icons.arrow_right)
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                              ],
                            ),
                          )
                        ],
                      )),
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.all(Radius.circular(15.0)),
                    color: kEFEFEF,
                  )),
            ),
          );
        });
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
              SnackBar(content: Text('Create Requester Successfully!')));
        }
        if (state.state == StateStatus.failure) {
          showDialog(
              context: context,
              builder: (context) {
                return CupertinoAlertDialog(
                  title: Text('Failed'),
                  content: Text(state.message),
                  actions: <Widget>[
                    TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: Text('OK')),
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
          return Stack(
            children: [
              Scaffold(
                  appBar: AppBar(
                    elevation: 0,
                    title: _buildAppBar(context),
                    backgroundColor: kAppBar,
                    leading: IconButton(
                      icon: Icon(
                        Icons.keyboard_backspace_rounded,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  body: Column(children: [
                    Container(
                      color: Colors.grey[50],
                      padding: const EdgeInsets.symmetric(
                          vertical: 12.0, horizontal: 15.0),
                      child: Form(
                        // key: _formKey,
                        child: TextFormField(
                          style: TextStyle(fontWeight: FontWeight.bold),
                          controller: edittingTitle,
                          onChanged: (value) {
                            edittingTitle.text;
                          },
                          minLines: 1,
                          maxLines: 2,
                          validator: (value) {
                            // if (_formKey.currentState!.validate()) {

                            // }
                          },
                          decoration: InputDecoration(
                            focusedBorder: UnderlineInputBorder(
                                borderSide:
                                    new BorderSide(color: Colors.grey[350]!)),
                            enabledBorder: UnderlineInputBorder(
                                borderSide:
                                    new BorderSide(color: Colors.grey[350]!)),
                            // hintText: AppString.textWriteSubject,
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
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      state.request ==
                                                  AppString.textRequester ||
                                              widget.newScreen ==
                                                  NewScreen.newticket
                                          ? GestureDetector(
                                              onTap: () {},
                                              child: Row(
                                                children: [
                                                  const CircleAvatar(
                                                    minRadius: 3.0,
                                                    backgroundColor:
                                                        Colors.blue,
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
                                                            text: state.request,
                                                            style: TextStyle(
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                                color:
                                                                    kBlackColor,
                                                                fontSize:
                                                                    textMedium,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500)),
                                                        TextSpan(
                                                            text: '*',
                                                            style: TextStyle(
                                                                color:
                                                                    kRedColor,
                                                                fontSize:
                                                                    textMedium,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500))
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
                                                    _buildStyleTitle(AppString
                                                        .textRequester),
                                                    const Text(
                                                      '*',
                                                      style: TextStyle(
                                                          color: kRedColor),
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
                                                          title: AppString
                                                              .textRequester,
                                                        );
                                                      },
                                                      child: Chip(
                                                          padding:
                                                              EdgeInsets.zero,
                                                          backgroundColor:
                                                              Colors.grey[50],
                                                          label: SizedBox(
                                                              width: 135,
                                                              child: Text(
                                                                state.request,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                              ))),
                                                    )
                                                  ],
                                                )
                                              ],
                                            ),
                                      state.department.isEmpty
                                          ? ElevatedButton(
                                              onPressed: () {},
                                              child: Text(AppString.textAssign),
                                              style: ElevatedButton.styleFrom(
                                                  primary: kBlueColor),
                                            )
                                          : Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                _buildStyleTitle(
                                                    AppString.textAssignee),
                                                GestureDetector(
                                                  onTap: () {},
                                                  child: SizedBox(
                                                    width: 135,
                                                    child: Align(
                                                      alignment:
                                                          Alignment.topLeft,
                                                      child: InputChip(
                                                          shape: RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          3)),
                                                          deleteIconColor:
                                                              kWhiteColor,
                                                          onDeleted: () {
                                                            // _buildActionAssignee(context);
                                                          },
                                                          label: Text(
                                                            state.department,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style: TextStyle(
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
                                  onTap: () {},
                                  child: Padding(
                                      padding: const EdgeInsets.all(5.0),
                                      child: state.dbPriority == ''
                                          ? ItemColumn(context,
                                              title: _buildStyleTitle(
                                                  AppString.textPriority))
                                          : ItemRow(context,
                                              title: _buildStyleTitle(
                                                  AppString.textPriority),
                                              widget: Text(
                                                  state.dbPriority.toString(),
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                      fontSize: textSmall,
                                                      color: Colors.white)),
                                              color: state.dbPriority)),
                                ),
                                InkWell(
                                    onTap: () async {
                                      // _buildActionCategory(context);
                                    },
                                    child: Padding(
                                        padding: const EdgeInsets.all(5.0),
                                        child: state.onTapCategory.isEmpty
                                            ? ItemColumn(context,
                                                title: _buildStyleTitle(
                                                    AppString.textCategory))
                                            : Text(functionCommon.textCategory([
                                                if (state
                                                    .onTapCategory.isNotEmpty)
                                                  for (var item
                                                      in state.onTapCategory)
                                                    item
                                              ])))),
                                InkWell(
                                  onTap: () {},
                                  child: Padding(
                                      padding: const EdgeInsets.all(5.0),
                                      child: state.tag == ''
                                          ? ItemColumn(context,
                                              title: _buildStyleTitle(
                                                  AppString.textTag))
                                          : ItemRow(context,
                                              title: _buildStyleTitle(
                                                  AppString.textTag),
                                              widget: Text(state.tag,
                                                  maxLines: 2,
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: textSmall,
                                                  )),
                                              color: state.tag)),
                                ),
                                InkWell(
                                  onTap: () {},
                                  child: Padding(
                                      padding: const EdgeInsets.all(5.0),
                                      child: state.label == ''
                                          ? ItemColumn(context,
                                              title: _buildStyleTitle(
                                                  AppString.textLabel))
                                          : ItemRow(context,
                                              title: _buildStyleTitle(
                                                  AppString.textLabel),
                                              widget: Text(state.label,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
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
                  ])),
              Scaffold(
                body: loadingWidget(title: AppString.textUpdating),
                backgroundColor: Colors.transparent,
              )
            ],
          );
        }

        return Scaffold(
            appBar: AppBar(
              elevation: 0,
              title: _buildAppBar(context),
              backgroundColor: kAppBar,
              leading: IconButton(
                icon: Icon(
                  Icons.keyboard_backspace_rounded,
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            key: _scaffoldKey,
            body: Column(children: [
              Container(
                color: Colors.grey[50],
                padding: const EdgeInsets.symmetric(
                    vertical: 12.0, horizontal: 15.0),
                child: Form(
                  key: _formKey2,
                  child: TextFormField(
                    style: TextStyle(fontWeight: FontWeight.bold),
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
                      hintText: AppString.textWriteSubject,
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
                                            title: AppString.textRequester,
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
                                                      text: state.request,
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
                                                  AppString.textRequester),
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
                                                    title:
                                                        AppString.textRequester,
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
                                        child: RichText(
                                            text: TextSpan(children: [
                                          TextSpan(
                                            text: AppString.textAssign,
                                          ),
                                          // TextSpan(
                                          //     text: "*",
                                          //     style: TextStyle(
                                          //       color: kRedColor,
                                          //     ))
                                        ])),
                                        style: ElevatedButton.styleFrom(
                                            primary: kBlueColor),
                                      )
                                    : Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          _buildStyleTitle(
                                              AppString.textAssignee),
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
                                                      style: TextStyle(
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
                                  AppString.textPriority,
                                  _buildItemPriority(
                                      context, _priority, _colorPri));
                            },
                            child: Padding(
                                padding: const EdgeInsets.all(5.0),
                                child: state.dbPriority == ''
                                    ? ItemColumn(context,
                                        title: _buildStyleTitle(
                                            AppString.textPriority))
                                    : ItemRow(context,
                                        title: _buildStyleTitle(
                                            AppString.textPriority),
                                        widget: Text(
                                            state.dbPriority.toString(),
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                                fontSize: textSmall,
                                                color: Colors.white)),
                                        color: state.dbPriority)),
                          ),
                          InkWell(
                            onTap: () async {
                              // _buildActionCategory(context);
                              handleOneTapCategory(context);
                              cubit.removeSelectedCategories();
                            },
                            child: Padding(
                                padding: const EdgeInsets.all(5.0),
                                child: state.onTapCategory.isEmpty
                                    ? ItemColumn(context,
                                        title: _buildStyleTitle(
                                            AppString.textCategory))
                                    : ItemLine(context,
                                        title: _buildStyleTitle(
                                            AppString.textCategory),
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
                                    ? ItemColumn(context,
                                        title:
                                            _buildStyleTitle(AppString.textTag))
                                    : ItemRow(context,
                                        title:
                                            _buildStyleTitle(AppString.textTag),
                                        widget: Text(state.tag,
                                            maxLines: 2,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: textSmall,
                                            )),
                                        color: state.tag)),
                          ),
                          InkWell(
                            onTap: () async {
                              await cubit.getLabelsCubit().then((value) {
                                _buildActionLabel(
                                    context, state, value, AppString.textLabel);
                              });
                            },
                            child: Padding(
                                padding: const EdgeInsets.all(5.0),
                                child: state.label == ''
                                    ? ItemColumn(context,
                                        title: _buildStyleTitle(
                                            AppString.textLabel))
                                    : ItemRow(context,
                                        title: _buildStyleTitle(
                                            AppString.textLabel),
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
            ]));
      }),
    );
  }

  void handleOneTapCategory(BuildContext context) async {
    if (requestAPI == false) {
      try {
        requestAPI = true;
        var list = await cubit.getCategorysCubit();
        // ignore: use_build_context_synchronously
        showCategories(parentId: 0, list: list, context: context);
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
    var user = User.fromJson(userMap);
    int idContact = user.data_user.contactId;
    int idAgent = user.data_user.agent_id;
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
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Container(
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(15.0)),
                  color: kF4F4F4,
                ),
                padding: EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 5.0),
                child: DefaultTextStyle(
                    style: const TextStyle(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          margin: EdgeInsets.only(bottom: 10.0),
                          alignment: Alignment.center,
                          child: const Text(
                            AppString.textAssignee,
                            style: TextStyle(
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
                        Divider(thickness: 1.0, color: Colors.black38),
                        SizedBox(
                          height: size.height * 0.4,
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            itemBuilder: (context, index) => Card(
                              child: ListTile(
                                onTap: () async {
                                  var data =
                                      await cubit.fetchAgentByDepartmentsCubit(
                                          id: state.departments[index]
                                              ['team_id']);
                                  Navigator.pop(context);
                                  dialogAgent(
                                    id: state.departments[index]['team_id'],
                                    context: context,
                                    // state: state,
                                    data: data,
                                  );
                                },
                                title: Text(
                                  state.departments[index]['team_name']
                                      .toString(),
                                  style: const TextStyle(
                                    color: kAppBar,
                                    fontSize: 16.0,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                leading: CircleAvatar(
                                    child: Text(state.departments[index]
                                            ['team_name']
                                        .toString()[0]),
                                    backgroundColor: Colors.amber),
                                subtitle: Text(
                                  state.departments[index]['countAgent']
                                          .toString() +
                                      "\tMembers",
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                //     trailing: const Icon(Icons.arrow_right_sharp),
                              ),
                            ),
                            itemCount: state.departments.length,
                            shrinkWrap: true,
                          ),
                        ),
                        TextButton(
                            onPressed: () {
                              cubit.changeAssign(
                                  id: idAgent,
                                  data: User.fromJson(userMap)
                                      .data_user
                                      .fullname); //assign dung agent_id

                              Navigator.pop(context);
                            },
                            child: const Text(
                              AppString.btnTakeme,
                              style: TextStyle(color: Colors.blue),
                            ))
                      ],
                    )),
              ),
            ),
          );
        });
  }

  Container ItemLine(BuildContext context, {required title, required widget}) {
    return Container(
      padding: EdgeInsets.only(bottom: 20.0),
      width: MediaQuery.of(context).size.width * 0.9,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          title,
          SizedBox(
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

  ItemRow(BuildContext context,
      {required title, required widget, required color}) {
    return Container(
      padding: EdgeInsets.only(bottom: 20.0),
      width: MediaQuery.of(context).size.width - 100,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
              padding: EdgeInsets.only(bottom: 0.0),
              width: MediaQuery.of(context).size.width * 0.2,
              child: title),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 5, vertical: 3),
            decoration: BoxDecoration(
              color: buildColor(context, color),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                widget,
                Padding(
                  padding: const EdgeInsets.only(left: 2),
                  child: Icon(
                    Icons.dangerous,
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

  Column ItemColumn(BuildContext context, {required title}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Padding(
                padding: EdgeInsets.only(bottom: 8.0, top: 3.0), child: title),
            IconPlus()
          ],
        ),
        Padding(
            padding: EdgeInsets.symmetric(vertical: 10.0),
            child: _Line(context))
      ],
    );
  }

  Icon IconPlus() {
    return Icon(
      Icons.add,
      size: 15,
      color: k9E9E9E,
    );
  }

  _buildAppBar(BuildContext context) {
    var user = User.fromJson(userMap);
    String idAgent = user.data_user.agent_id.toString();
    return BlocBuilder<TicketNewCubit, TicketNewState>(
      builder: (context, state) {
        return Row(
          children: [
            Expanded(
              flex: 5,
              child: Align(
                child: Text(
                  AppString.textNewticket,
                  style: TextStyle(
                      fontSize: textMedium, fontWeight: FontWeight.bold),
                ),
              ),
            ),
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
                onTap: () {
                  if (edittingAnswer.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text(AppString.textErrorNull)));
                  } else {
                    NewContact newContact = NewContact(
                        fullname: state.request,
                        phone: state.phone,
                        email: state.email);
                    if (_formKey2.currentState!.validate()) {
                      if (state.checkKindSend == false) {
                        cubit.createTicket(
                            contact: newContact,
                            content: edittingAnswer.text,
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
                            idAgent: idAgent,
                            content: edittingAnswer.text,
                            idAssign: state.idAgent,
                            idCategory: state.idCategory,
                            idLabel: state.idLabel,
                            idPriority: state.idPriority,
                            idTag: state.idTag,
                            title: edittingTitle.text);
                      }
                    }
                  }

                  //  else {

                  // }

                  // } else {
                  //   return;
                  // }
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
                  borderRadius: const BorderRadius.all(Radius.circular(15.0)),
                  color: '#F4F4F4'.HextoColor(),
                ),

                //  padding: EdgeInsets.all(15.0),   padding: EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 0.0),
                padding: EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 5.0),

                child: DefaultTextStyle(
                    style: const TextStyle(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          margin: EdgeInsets.only(bottom: 10.0),
                          alignment: Alignment.center,
                          child: const Text(
                            'Agent',
                            style: TextStyle(
                                color: Colors.black,
                                fontSize: 18.0,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        Divider(thickness: 1.0, color: Colors.black26),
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
                          height: MediaQuery.of(context).size.height * 0.4,
                          child: Column(
                            children: [
                              Expanded(
                                child: ListView.builder(
                                  padding: EdgeInsets.symmetric(vertical: 5),
                                  itemBuilder: (context, index) {
                                    return Card(
                                      child: ListTile(
                                        onTap: () {
                                          cubit.changeAssign(
                                              data: data[index]['fullname'],
                                              id: data[index]['id']);
                                          Navigator.pop(context);
                                        },
                                        title: Text(
                                          data[index]['fullname'] ??
                                              "null name",
                                          style: TextStyle(
                                            color: '#69BC86'.HextoColor(),
                                            fontSize: 16.0,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        leading: CircleAvatar(
                                            backgroundColor: Colors.red,
                                            child: Text(data[index]['fullname']
                                                .toString()[0])),
                                        subtitle: Text(
                                          data[index]['email'] ?? "null email",
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    );
                                  },
                                  itemCount: data.length,
                                  shrinkWrap: true,
                                ),
                              ),
                              const SizedBox(height: 16.0)
                            ],
                          ),
                        ),
                      ],
                    )),
              ),
            ),
          );
        });
  }

  _buildStyleTitle(String title) => Text(title,
      style: TextStyle(fontWeight: FontWeight.bold, color: k9E9E9E));

  _buildActionRequest(
      {required BuildContext context,
      required String title,
      required TicketNewState state}) {
    var user = User.fromJson(userMap);

    var inforAgent = user.data_user;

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
                      decoration: BoxDecoration(
                          borderRadius:
                              const BorderRadius.all(Radius.circular(15.0)),
                          color: kF4F4F4),
                      padding: EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 0.0),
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
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 10.0),
                                  // padding: const EdgeInsets.all(10.0),
                                  child: TextFormField(
                                    onChanged: (_) {
                                      _onSearchChange();
                                    },
                                    controller: txtQuery,
                                    decoration: InputDecoration(
                                        hintText: AppString.textSearch,
                                        hintStyle: TextStyle(color: kCFCFCF),
                                        suffixIcon: IconButton(
                                          icon: Icon(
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
                                    return SizedBox(
                                        child: Center(
                                            child: CircularProgressIndicator()),
                                        height: 400.0);
                                  }
                                  if (state.state == StateStatus.success) {
                                    return SizedBox(
                                      height: 400.0,
                                      child: loading
                                          ? Center(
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
                                                      style: TextStyle(
                                                        color: kAppBar,
                                                        fontSize: 16.0,
                                                      ),
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                    leading: CircleAvatar(
                                                      child: Text(state
                                                          .contacts
                                                          .data[index]
                                                          .fullname[0]
                                                          .toString()),
                                                      backgroundColor:
                                                          Colors.blue,
                                                    ),
                                                    subtitle: Text(
                                                      state.contacts.data[index]
                                                          .email,
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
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
                                          AppString.textSearchFailNameContact,
                                          style: TextStyleCustom
                                              .dynamicLightTextStyle(
                                                  fontStyle: FontStyle.italic,
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w300),
                                        ),
                                      ),
                                    );
                                  }
                                  return SizedBox(
                                      child: Center(
                                          child: CircularProgressIndicator()),
                                      height: 400.0);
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
                                          children: const [
                                            CircleAvatar(
                                              backgroundColor: Colors.blue,
                                              radius: 10.0,
                                              child:
                                                  Icon(Icons.add, size: 14.0),
                                            ),
                                            Padding(
                                              child: Text(AppString.btnAddnew),
                                              padding:
                                                  EdgeInsets.only(left: 5.0),
                                            )
                                          ],
                                        )),
                                    TextButton(
                                        onPressed: () {
                                          cubit.changeRequest(
                                              idRequest: inforAgent.agent_id,
                                              requester: inforAgent.fullname);
                                          cubit.changeKindSend(value: true);
                                          Navigator.pop(context);
                                        },
                                        child: const Text(
                                          AppString.btnTakeme,
                                          style: TextStyle(color: Colors.blue),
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

  addnewdialog() {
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
                  shape: RoundedRectangleBorder(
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
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    alignment: Alignment.center,
                                    child: const Text(
                                      AppString.textNewRequester,
                                      style: TextStyle(
                                          color: kBlackColor,
                                          fontSize: 18.0,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.only(bottom: 12.0),
                                    child: Divider(
                                      color: kBlackColor,
                                      thickness: 2,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      _buildStyleTitle(AppString.textFullName),
                                      const Text('*',
                                          style: TextStyle(color: kRedColor))
                                    ],
                                  ),
                                  _TextFieldNewRequester(
                                      controller: txtRequesterName),
                                  Row(
                                    children: [
                                      _buildStyleTitle(AppString.textPhone),
                                      Text('*',
                                          style: TextStyle(color: kRedColor))
                                    ],
                                  ),
                                  _TextFieldNewRequester(
                                      type: TextInputType.number,
                                      controller: txtRequesterPhone),
                                  _buildStyleTitle(AppString.textEmail),
                                  _TextFieldNoCondition(
                                      controller: txtRequesterEmail),
                                  _buildStyleTitle(AppString.textAddress),
                                  _TextFieldNoCondition(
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
                                                  phone: txtRequesterPhone.text,
                                                  email: txtRequesterEmail.text,
                                                  address:
                                                      txtRequesterAddress.text);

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
                                          child: const Text(
                                            AppString.textSubmit,
                                            style:
                                                TextStyle(color: Colors.blue),
                                          )),
                                    ],
                                  )
                                ]),
                          ),
                        )),
                  ));
            },
          );
        });
  }

  _TextFieldNewRequester(
      {required TextEditingController controller, TextInputType? type}) {
    return SizedBox(
      child: Card(
        elevation: 0,
        color: kF4F4F4,
        child: TextFormField(
            keyboardType: type,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter value';
              }
              return null;
            },
            textInputAction: TextInputAction.next,
            controller: controller,
            style: TextStyle(fontWeight: FontWeight.bold),
            onChanged: (_) {},
            decoration: InputDecoration(
                suffixIcon: IconButton(
                    onPressed: () {
                      controller.clear();
                    },
                    icon: Icon(Icons.highlight_remove_sharp)),
                isDense: true,
                focusedBorder: UnderlineInputBorder(
                    borderSide: new BorderSide(color: Colors.grey[350]!)),
                enabledBorder: UnderlineInputBorder(
                    borderSide: new BorderSide(color: Colors.grey[350]!)))),
      ),
    );
  }

  _TextFieldNoCondition(
      {required TextEditingController controller, TextInputType? type}) {
    return SizedBox(
      child: Card(
        elevation: 0,
        color: kF4F4F4,
        child: TextFormField(
            keyboardType: type,
            textInputAction: TextInputAction.next,
            controller: controller,
            style: TextStyle(fontWeight: FontWeight.bold),
            onChanged: (_) {},
            decoration: InputDecoration(
                suffixIcon: IconButton(
                    onPressed: () {
                      controller.clear();
                    },
                    icon: Icon(Icons.highlight_remove_sharp)),
                isDense: true,
                focusedBorder: UnderlineInputBorder(
                    borderSide: new BorderSide(color: Colors.grey[350]!)),
                enabledBorder: UnderlineInputBorder(
                    borderSide: new BorderSide(color: Colors.grey[350]!)))),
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
                  child: DefaultTextStyle(
                      style: const TextStyle(color: Colors.black),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            child: Text(title,
                                style: TextStyle(
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold)),
                            alignment: Alignment.center,
                            padding:
                                const EdgeInsets.only(top: 20.0, bottom: 0.0),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20.0),
                            child: Card(
                              elevation: 0,
                              color: kEFEFEF,
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 10.0),
                                child: TextFormField(
                                  controller: edittingSearch,
                                  decoration: InputDecoration(
                                      hintText: AppString.textSearch,
                                      hintStyle: TextStyle(color: kCFCFCF),
                                      suffixIcon: IconButton(
                                        icon: Icon(Icons.search),
                                        onPressed: () {},
                                      )),
                                ),
                              ),
                            ),
                          ),
                          Container(
                            height: MediaQuery.of(context).size.height * 0.286,
                            padding: EdgeInsets.only(bottom: 15.0),
                            child: _buildItemLabel(
                              context,
                              AppString.textLabel,
                              data,
                              state,
                            ),
                          )
                        ],
                      )),
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.all(Radius.circular(15.0)),
                    color: kEFEFEF,
                  )),
            ),
          );
        });
  }

  _buildActionTag(BuildContext context, TicketNewState state) {
    return showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.black45,
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (BuildContext buildContext, Animation animation,
            Animation secondaryAnimation) {
          return Container(
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.0),
                child: Container(
                    child: DefaultTextStyle(
                        style: TextStyle(color: Colors.black),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              child: Text(AppString.textTag,
                                  style: TextStyle(
                                      fontSize: 16.0,
                                      fontWeight: FontWeight.bold)),
                              alignment: Alignment.center,
                              padding: EdgeInsets.only(top: 20.0, bottom: 0.0),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20.0),
                              child: Card(
                                elevation: 0,
                                color: kF4F4F4,
                                child: Container(
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 10.0),
                                  child: TextFormField(
                                    controller: edittingSearch,
                                    decoration: InputDecoration(
                                        hintText: AppString.textSearch,
                                        hintStyle: TextStyle(color: kCFCFCF),
                                        suffixIcon: IconButton(
                                          icon: Icon(Icons.search),
                                          onPressed: () {},
                                        )),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              // height: MediaQuery.of(context).size.height * 0.267,
                              child: Padding(
                                padding: EdgeInsets.only(bottom: 15.0),
                                child: _buildItemTag(
                                    context, _tag, _colorTag, state),
                              ),
                            )
                          ],
                        )),
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(15.0)),
                      color: kF4F4F4,
                    )),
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
                  child: DefaultTextStyle(
                      style: TextStyle(color: Colors.black),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            child: Text(txt,
                                style: TextStyle(
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold)),
                            alignment: Alignment.center,
                            padding: EdgeInsets.only(top: 20.0, bottom: 15.0),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20.0),
                            child: Divider(color: Colors.black),
                          ),
                          Container(
                            height: MediaQuery.of(context).size.height * 0.266,
                            padding: const EdgeInsets.only(bottom: 15.0),
                            child: widget,
                          )
                        ],
                      )),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(15.0)),
                    color: kF4F4F4,
                  )),
            ),
          );
        });
  }

  _buildItemLabel(BuildContext context, dynamic title, List<dynamic> data,
      TicketNewState state) {
    return ListView(children: [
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
            margin: EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
            padding: EdgeInsets.all(10.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(item['name'].toString()),
                (item['childs'] == null || item['childs'].isEmpty)
                    ? Icon(null)
                    : Icon(Icons.arrow_right)
              ],
            ),
          ),
        )
    ], shrinkWrap: true);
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
              margin: EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
              padding: EdgeInsets.all(10.0),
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

  _buildItemTag(BuildContext context, List<dynamic> status, dynamic color,
      TicketNewState state) {
    return ListView(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      children: [
        for (final item in state.tags)
          GestureDetector(
            onTap: () {
              cubit.changeTag(
                  data: item['name'].toString(), idTag: item['id'].toString());
              Navigator.pop(context);
            },
            child: Container(
                color: Colors.white,
                margin: EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
                padding: EdgeInsets.all(10.0),
                child: Row(
                  children: [
                    Text(item['name'].toString()),
                    Container(
                      color: item['color'].toString().HextoColor(),
                      height: 20.0,
                      width: 20.0,
                    )
                  ],
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                )),
          ),
      ],
    );
  }

  _buildItemPriority(
      BuildContext context, List<dynamic> status, dynamic color) {
    return BlocBuilder<TicketNewCubit, TicketNewState>(
      builder: (context, state) {
        return Container(
            child: ListView.builder(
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
                        margin: EdgeInsets.symmetric(
                            horizontal: 20.0, vertical: 5.0),
                        padding: EdgeInsets.all(10.0),
                        child: Row(
                          children: [
                            Text(status[index].toString()),
                            Container(
                              color: color[index],
                              height: 20.0,
                              width: 20.0,
                            )
                          ],
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        )),
                  );
                },
                itemCount: status.length,
                shrinkWrap: true));
      },
    );
  }

  _offsetPopup() => DropdownButtonHideUnderline(
        child: DropdownButton2(
          itemPadding: const EdgeInsets.only(left: 10),
          iconEnabledColor: Colors.blue,
          hint: const Text(
            AppString.textPublicReply,
            style: TextStyle(
              fontSize: 12,
              color: Colors.blue,
            ),
          ),
          items: items
              .map((item) => DropdownMenuItem<String>(
                    value: item,
                    child: Text(
                      item,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.blue,
                      ),
                    ),
                  ))
              .toList(),
          value: selectedValue,
          onChanged: (value) {
            setState(() {
              selectedValue = value.toString();
            });
          },
          buttonHeight: 30,
          itemHeight: 30,
        ),
      );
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
                _offsetPopup(),
                Container(
                  color: kWhiteColor,
                  child: TextFormField(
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
                          borderSide: new BorderSide(color: Colors.grey[350]!)),
                      enabledBorder: UnderlineInputBorder(
                          borderSide: new BorderSide(color: Colors.grey[350]!)),
                      contentPadding: EdgeInsets.symmetric(horizontal: 10),
                      hintText: AppString.textEnteradescription,
                      hintStyle: TextStyle(fontSize: 13.0, color: kD9D9D9),
                      border: InputBorder.none,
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
              style: TextStyle(fontSize: 12.0), //+ _files.length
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
                                            constraints: BoxConstraints(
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
                        loadingImage();
                      },
                      child: Image.asset(
                        'assets/images/gallery_4.png',
                        width: 20.0,
                        height: 20.0,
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
                          width: 20.0,
                          height: 20.0,
                          color: kGreyTextColor,
                        ))),
                Expanded(
                  child: GestureDetector(
                      onTap: () async {
                        getFile(context);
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
              child: Stack(
                children: [
                  InkWell(
                      onTap: () {
                        var user = User.fromJson(userMap);
                        String idAgent = user.data_user.agent_id.toString();
                        if (edittingAnswer.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('The data is invalid!')));
                        } else {
                          NewContact newContact = NewContact(
                              fullname: state.request, phone: state.phone);
                          if (_formKey2.currentState!.validate()) {
                            if (state.checkKindSend == false) {
                              cubit.createTicket(
                                  contact: newContact,
                                  content: edittingAnswer.text,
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
                                  idAgent: idAgent,
                                  content: edittingAnswer.text,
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
                      child: SvgPicture.asset(
                        AppString.sendIcon,
                        height: 22.0,
                        width: 22.0,
                        color: (state.isSend == true)
                            ? Colors.blue
                            : kGreyTextColor,
                      )),
                  if (state.isSend == true)
                    Positioned(
                      left: 9.0,
                      child: Container(
                        decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10.0)),
                        height: 8.0,
                        width: 8.0,
                      ),
                    )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
