import 'dart:convert';
import 'dart:math';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/model/home/contacts/contacts.dart';
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:midesk/action/actionStatus.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_status_detail.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/data2.dart';
import 'package:path/path.dart' as p;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:open_file/open_file.dart';

import '../../../../../bloc/ticketNew_bloc/ticket_new_cubit.dart';
import '../../../../../model/user/User.dart';
import '../../../../../utils/app_string.dart';
import '../../../../../utils/preference_utils.dart';
import 'screen_macro.dart';

const kGreenColor = Color(0xFF6FC859);

class ScreenNewTicket extends StatefulWidget {
  const ScreenNewTicket({Key? key}) : super(key: key);

  @override
  State<ScreenNewTicket> createState() => _ScreenNewTicketState();
}

class _ScreenNewTicketState extends State<ScreenNewTicket> {
  var userMap = jsonDecode(PreferenceUtils.getString('profile')!);
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  // var actions = action();
  late TicketNewCubit cubit;
  List persons = [];
  List original = [];
  TextEditingController edittingTitle = TextEditingController();
  TextEditingController edittingName = TextEditingController();
  TextEditingController edittingAnswer = TextEditingController();
  TextEditingController edittingSearch = TextEditingController();
  TextEditingController txtQuery = TextEditingController();

  TextEditingController NewRequesterName = TextEditingController();
  TextEditingController NewRequesterPhone = TextEditingController();
  TextEditingController NewRequesterEmail = TextEditingController();
  TextEditingController NewRequesterAddress = TextEditingController();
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
  // String? _dbStatus = '';
  String _dbPriority = '';
  String _dbCategory = '';
  String _dbTag = '';
  String _dbLabel = '';
  String textAssignee = '-';
  final List<String> items = [
    AppString.textPublicReply,
    AppString.textInternalReply
  ];
  String? selectedValue;
  List name = ['Kỳ trân', 'Hoàng Thiên', 'Thị minh', 'Tráng sỹ', 'Văn Hưng'];
  final List _email = [
    'mitek@mail.com',
    'mitek@mail.com',
    'mitek@mail.com',
    'mitek@mail.com',
    'mitek@mail.com'
  ];
  final _category = [
    'Tư vấn bán hàng',
    'Chăm sóc khách hàng',
    'Giải quyết sự cố',
    'Hỗ Trợ kỹ thuật',
    'Thông báo và thu nhăc cước '
  ];
  final _label = [
    'Bảo hành',
    'Khiếu nại',
    'Hỏi đáp sản phẩm',
    'Tư vấn',
  ];
  final _labelChild = ['Hết thời gian bảo hành', 'Còn thời gian bảo hành'];
  final _categorychild = [
    'Giải đáp thắc mắc',
    'Khảo sát chăm sóc khách hàng và yêu cầu nhân viên gọi hỗ trợ để đăng ký gói cước',
    'Hỗ trợ xuất hóa đơn',
    'Giải quyết khiếu nại'
  ];
  final _status = [
    "New",
    "Open",
    "Pending",
    "Solved",
  ];
  List<Color> _colorStatus = [
    kNewStatus,
    kOpenStatus,
    kPendingStatus,
    kSolvedStatus
  ];
  final _priority = ["Urgent", "High", "Normal", "Low"];
  final _colorPri = [
    kUrgentPriority,
    kHighPriority,
    kNormalPriority,
    kLowPriority
  ];
  final _tag = ['Midesk', 'MiCXM', 'MiPBX', 'MiPBX'];
  List<Color> _colorTag = [kMideskTag, kMiCXMTag, kMiPBXTag, kMisscallTag];
  var dataAssignee = Ticket.fakeDataAssignee;
  final dataFake = Ticket.fakeData;

  bool visibility = true;

  getImageFromGallery(BuildContext context) async {
    final List<XFile>? selectedImages = await imagePicker.pickMultiImage();
    if (selectedImages!.isNotEmpty) {
      imageFileList!.addAll(selectedImages);
      print('123123123' + selectedImages.first.path);
    }
    print("Image List Length:" + imageFileList!.length.toString());
    setState(() {
      _image = imageFileList!;
    });
  }

  removeImages(BuildContext context, int index) async {
    if (_image.isNotEmpty) {
      _image.removeAt(index);
      setState(() {
        _image;
      });
    }
  }

  removeFile(BuildContext context, int index) async {
    if (_files.isNotEmpty) {
      _files.removeAt(index);
      setState(() {
        _files;
      });
    }
  }

  Future getImageFromCamera(BuildContext context) async {
    try {
      final XFile? image =
          await ImagePicker().pickImage(source: ImageSource.camera);
      if (imageFileList != null) {
        imageFileList!.add(image!);
        setState(() {
          _image = imageFileList!;
        });
      }
    } on PlatformException catch (e) {
      print('object error');
    }
  }

  void loadData() {
    var db = [];
    var maps = {};
    dataFake.forEach((element) {
      maps = {
        "id": element.id,
        "createby": element.createby,
      };
      db.add(maps);
    });
    print(db.toList());
    //
    original = db;
    persons = db;
    setState(() {});
  }

  void search(String query) {
    if (query.isEmpty) {
      persons = original;
      setState(() {});
      return;
    }
    query = query.toLowerCase();
    print(query);
    List results = [];
    persons.forEach((p) {
      var names = p["createby"].toString().toLowerCase();
      if (names.contains(query)) {
        results.add(p);
      }
    });
    persons = results;
    setState(() {});
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadData();
    cubit = BlocProvider.of(context);
    cubit.fetchRequester();
    selectedRadioStatus = '-';
    visibility = true;
    selectedRadioPriority = '-';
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
        allowedExtensions: ['docx', 'pdf']);
    final path = rs.toString();
    final extension = p.extension(path);
    result = extension.contains('pdf');
    print('extension');
    if (rs != null) {
      _files = rs.paths.map((path) => File(path!)).cast<File>().toList();
      print('length file ${_files.length}');
      setState(() {
        _files;
      });
    } else {
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: BlocBuilder<TicketNewCubit, TicketNewState>(
        builder: (context, state) {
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
                  child: TextFormField(
                    style: TextStyle(fontWeight: FontWeight.bold),
                    controller: edittingTitle,
                    minLines: 1,
                    maxLines: 2,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return AppString.textPleaseEnterTitle;
                      }
                      return null;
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
                                  state.request == AppString.textRequester
                                      ? GestureDetector(
                                          onTap: () {
                                            _buildActionRequest(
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
                                                  text: TextSpan(children: <
                                                      TextSpan>[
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
                                                      context: context,
                                                      title: AppString
                                                          .textRequester,
                                                    );
                                                  },
                                                  child: Chip(
                                                      padding: EdgeInsets.zero,
                                                      backgroundColor:
                                                          Colors.grey[50],
                                                      label: Container(
                                                          width: 120,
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
                                  textAssignee == '-'
                                      ? ElevatedButton(
                                          onPressed: () {
                                            _buildActionAssignee(context);
                                          },
                                          child: Text(AppString.textAssign),
                                          style: ElevatedButton.styleFrom(
                                              primary: kBlueColor),
                                        )
                                      : Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            _buildStyleTitle(
                                                AppString.textAssignee),
                                            InputChip(
                                                shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            3)),
                                                deleteIconColor: kWhiteColor,
                                                onDeleted: () {
                                                  _buildActionAssignee(context);
                                                },
                                                label: Text(
                                                  textAssignee,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                      color: kGreyTextColor),
                                                ))
                                          ],
                                        )
                                ],
                              ),
                            ),
                            // ValueListenableBuilder(
                            //   valueListenable: _dbStatus,
                            //   builder: (_, value, child) {
                            //     return InkWell(
                            //       onTap: () {
                            //         action.actionshowDialog(
                            //             context,
                            //             AppString.textStatus,
                            //             action.buildItemStatus(context, _status,
                            //                 _colorStatus, _dbStatus));
                            //         // action.buildItemStatus(context, _status,
                            //         //     _colorStatus, _dbStatus));
                            //       },
                            //       child: Padding(
                            //           padding: const EdgeInsets.all(5.0),
                            //           child: value == ''
                            //               ? ItemColumn(context,
                            //                   title: Row(
                            //                     children: [
                            //                       _buildStyleTitle(
                            //                           AppString.textStatus),
                            //                       Text(
                            //                         '*',
                            //                         style:
                            //                             TextStyle(color: kRedColor),
                            //                       )
                            //                     ],
                            //                   ))
                            //               : ItemRow(
                            //                   context,
                            //                   color: value.toString(),
                            //                   title: Row(
                            //                     children: [
                            //                       _buildStyleTitle(
                            //                           AppString.textStatus),
                            //                       Text(
                            //                         '*',
                            //                         style:
                            //                             TextStyle(color: kRedColor),
                            //                       )
                            //                     ],
                            //                   ),
                            //                   widget: Text(
                            //                     value.toString(),
                            //                     style: TextStyle(color: kWhiteColor),
                            //                   ),
                            //                 )),
                            //     );
                            //   },
                            // ),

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
                                  child: _dbPriority == ''
                                      ? ItemColumn(context,
                                          title: _buildStyleTitle(
                                              AppString.textPriority))
                                      : ItemRow(context,
                                          title: _buildStyleTitle(
                                              AppString.textPriority),
                                          widget: Text(_dbPriority.toString(),
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                  fontSize: textSmall,
                                                  color: Colors.white)),
                                          color: _dbPriority)),
                            ),
                            InkWell(
                              onTap: () {
                                _buildActionCategory(context);
                              },
                              child: Padding(
                                  padding: const EdgeInsets.all(5.0),
                                  child: _dbCategory == ''
                                      ? ItemColumn(context,
                                          title: _buildStyleTitle(
                                              AppString.textCategory))
                                      : ItemLine(
                                          context,
                                          title: _buildStyleTitle(
                                              AppString.textCategory),
                                          widget: Text('${_dbCategory}',
                                              maxLines: 10,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: textSmall,
                                              )),
                                        )),
                            ),
                            InkWell(
                              onTap: () {
                                _buildActionTag(context);
                              },
                              child: Padding(
                                  padding: const EdgeInsets.all(5.0),
                                  child: _dbTag == ''
                                      ? ItemColumn(context,
                                          title: _buildStyleTitle(
                                              AppString.textTag))
                                      : ItemRow(context,
                                          title: _buildStyleTitle(
                                              AppString.textTag),
                                          widget: Text('',
                                              maxLines: 2,
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: textSmall,
                                              )),
                                          color: _dbTag)),
                            ),
                            InkWell(
                              onTap: () {
                                _buildActionLabel(context);
                              },
                              child: Padding(
                                  padding: const EdgeInsets.all(5.0),
                                  child: _dbLabel == ''
                                      ? ItemColumn(context,
                                          title: _buildStyleTitle(
                                              AppString.textLabel))
                                      : ItemRow(context,
                                          title: _buildStyleTitle(
                                              AppString.textLabel),
                                          widget: Text('',
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: textSmall,
                                              )),
                                          color: _dbLabel)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                _buildBottom(context)
              ]));
        },
      ),
    );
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
            child: Container(
                padding: EdgeInsets.symmetric(vertical: 0.0), child: widget),
          )
        ],
      ),
    );
  }

  Container ItemRow(BuildContext context,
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

  Icon Icondangerous() {
    return Icon(Icons.dangerous, size: 15, color: kWhiteColor);
  }

  Row _buildAppBar(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: Align(
            child: Text(
              AppString.textNewticket,
              style:
                  TextStyle(fontSize: textMedium, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        Expanded(
          child: GestureDetector(
            child: Container(
              //  padding: const EdgeInsets.only(right: 20.0),
              alignment: Alignment.centerRight,
              child: buildIconSend()
                  ? SvgPicture.asset(
                      'assets/icon/send_icon2.svg',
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
              if (_key.currentState!.validate()) {
                var lists = ['New', 'Open', 'Pending', 'Solved'];
                var listp = ['Low', 'High', 'Urgent', 'Normal'];
                Random _ran = Random();
                var _dataStatus = lists[_ran.nextInt(lists.length)];
                var _dataPri = listp[_ran.nextInt(lists.length)];
                try {
                  dataFake.insert(
                      0,
                      Ticket(
                        list: _image,
                        id: 1,
                        files: _files,
                        ticket_id: null,
                        title: edittingTitle.text,
                        priority: 1,
                        status: _dbStatus.toString() == ''
                            ? '-'
                            : _dbStatus.toString(),
                        //status: selectedRadioStatus.toString(),
                        category: 222,
                        assign_agent: 123,
                        assign_team: 321,
                        requester: 11,
                        groupid: 11,
                        createby: hashCode.toString(),
                        channel: _dbPriority.toString() == ''
                            ? '-'
                            : _dbPriority.toString(),
                        //  channel: selectedRadioPriority.toString(),
                        requester_type: 'assets/images/user_2.png',
                        datecreate: 34,
                        is_delete: 2,
                        is_delete_date: '-',
                        is_delete_creby: null,
                      ));
                } catch (Exeption) {
                  print('eerrorr + $Exeption');
                }
                Navigator.pop(context);
              } else {
                return null;
              }
            },
          ),
        )
      ],
    );
  }

  _Line(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.91,
      decoration: BoxDecoration(
          border: Border.all(width: 0.5, color: Colors.grey[350]!)),
    );
  }

  _buildStyleTitle(String title) => Text(title,
      style: TextStyle(fontWeight: FontWeight.bold, color: k9E9E9E));

  _buildActionRequest({
    required BuildContext context,
    required String title,
  }) {
    return showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.black45,
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (BuildContext buildContext, Animation animation,
            Animation secondaryAnimation) {
          return BlocBuilder<TicketNewCubit, TicketNewState>(
            builder: (context, state) {
              if (state.state == StateStatus.success) {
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
                                    onChanged: (_) {},
                                    controller: txtQuery,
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
                              SizedBox(
                                height: 400.0,
                                child: ListView.builder(
                                  padding: EdgeInsets.zero,
                                  itemBuilder: (context, index) {
                                    return Card(
                                      child: ListTile(
                                        onTap: () {
                                          // state.copyWith(request: req);
                                          cubit.changeRequest(state
                                              .contacts.data[index].fullname);
                                          Navigator.pop(context);
                                        },
                                        title: Text(
                                          state.contacts.data[index].fullname,
                                          style: TextStyle(
                                            color: kAppBar,
                                            fontSize: 16.0,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        leading: CircleAvatar(
                                          child: Text(state
                                              .contacts.data[index].fullname[0]
                                              .toString()),
                                          backgroundColor: Colors.blue,
                                        ),
                                        subtitle: Text(
                                          state.contacts.data[index].email,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    );
                                  },
                                  itemCount: state.contacts.data.length,
                                  shrinkWrap: true,
                                ),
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
                                              User.fromJson(userMap)
                                                  .data_user
                                                  .fullname);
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
              }
              return LoadingWidget(title: AppString.textLoading);
            },
          );
        });
  }

  addnewdialog() {
    return showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.black45,
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (BuildContext buildContext, Animation animation,
            Animation secondaryAnimation) {
          return BlocBuilder<TicketNewCubit, TicketNewState>(
            builder: (context, state) {
              return Center(
                  child: Padding(
                padding: const EdgeInsets.all(20),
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                child: Center(
                                  child: Text(
                                    AppString.textNewRequester,
                                    style: const TextStyle(
                                        color: kBlackColor,
                                        fontSize: 18.0,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 15),
                                child: Container(
                                  height: 1,
                                  color: kBlackColor,
                                ),
                              ),
                              SizedBox(height: 30),
                              Row(
                                children: [
                                  _buildStyleTitle(AppString.textFullName),
                                  Text('*', style: TextStyle(color: kRedColor))
                                ],
                              ),
                              _TextFieldNewRequester(
                                  controller: NewRequesterName),
                              Row(
                                children: [
                                  _buildStyleTitle(AppString.textPhone),
                                  Text('*', style: TextStyle(color: kRedColor))
                                ],
                              ),
                              _TextFieldNewRequester(
                                  controller: NewRequesterPhone),
                              _buildStyleTitle(AppString.textEmail),
                              _TextFieldNewRequester(
                                  controller: NewRequesterEmail),
                              _buildStyleTitle(AppString.textAddress),
                              _TextFieldNewRequester(
                                  controller: NewRequesterAddress),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(),
                                  TextButton(
                                      onPressed: () {
                                        Data22 data = Data22(
                                            fullname: NewRequesterName.text,
                                            phone: NewRequesterPhone.text,
                                            email: NewRequesterEmail.text,
                                            address: NewRequesterAddress.text);

                                        // cubit.createRequester(data).then((va) =>
                                        //     cubit.changeRequest(data.fullname));
                                        cubit
                                            .createRequester(data)
                                            .then((value) => cubit
                                                .changeRequest(data.fullname))
                                            .onError((error, stackTrace) =>
                                                cubit.changeRequest(
                                                    'Requester'));
                                        NewRequesterName.clear();
                                        NewRequesterPhone.clear();
                                        NewRequesterEmail.clear();
                                        NewRequesterAddress.clear();

                                        Navigator.pop(context);
                                        Navigator.pop(context);
                                      },
                                      child: const Text(
                                        AppString.textAdd,
                                        style: TextStyle(color: Colors.blue),
                                      )),
                                ],
                              )
                            ]))),
              ));
            },
          );
        });
  }

  Padding _TextFieldNewRequester({required controller}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Container(
        height: 45,
        child: Card(
          elevation: 0,
          color: kF4F4F4,
          child: TextFormField(
              autofocus: true,
              textInputAction: TextInputAction.next,
              controller: controller,
              style: TextStyle(fontWeight: FontWeight.bold),
              onChanged: (_) {},
              decoration: InputDecoration(
                  isDense: true,
                  focusedBorder: UnderlineInputBorder(
                      borderSide: new BorderSide(color: Colors.grey[350]!)),
                  enabledBorder: UnderlineInputBorder(
                      borderSide: new BorderSide(color: Colors.grey[350]!)))),
        ),
      ),
    );
  }

  _buildActionAssigneeToGroup({
    required BuildContext context,
    required String title,
  }) {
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
                decoration: BoxDecoration(
                    borderRadius: const BorderRadius.all(Radius.circular(15.0)),
                    color: kF4F4F4),

                //  padding: EdgeInsets.all(15.0),   padding: EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 0.0),
                padding: EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 5.0),

                child: DefaultTextStyle(
                    style: const TextStyle(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          alignment: Alignment.center,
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
                            padding: EdgeInsets.symmetric(horizontal: 10.0),

                            //    padding: const EdgeInsets.all(10.0),
                            child: TextFormField(
                              controller: edittingSearch,
                              decoration: InputDecoration(
                                  hintText: AppString.textSearch,
                                  hintStyle: TextStyle(color: kCFCFCF),
                                  suffixIcon: IconButton(
                                    icon: const Icon(Icons.search),
                                    onPressed: () {},
                                  )),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.4,
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            itemBuilder: (context, index) => Card(
                              child: ListTile(
                                onTap: () {
                                  setState(() {
                                    textAssignee = dataAssignee[index]
                                            .createby
                                            .toString() +
                                        "/" +
                                        name[index].toString();
                                  });
                                  Navigator.pop(context);
                                },
                                title: Text(
                                  name[index].toString(),
                                  style: TextStyle(
                                    color: kAppBar,
                                    fontSize: 16.0,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                leading: CircleAvatar(
                                  backgroundColor: Colors.blue,
                                ),
                                subtitle: Text(
                                  _email[index].toString(),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            itemCount: name.length,
                            shrinkWrap: true,
                          ),
                        ),
                        TextButton(
                            onPressed: () {},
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

  _buildActionLabel(BuildContext context) {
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
                            child: Text(AppString.textLabel,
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
                            child: _buildItemLabel(context, _label, _label,
                                Icon(Icons.arrow_right)),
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

  _buildActionCategory(BuildContext context) {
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
                            child: Text(AppString.textCategory,
                                style: TextStyle(
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold)),
                            alignment: Alignment.center,
                            padding:
                                const EdgeInsets.only(top: 20.0, bottom: 0.0),
                          ),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 20.0),
                            child: Card(
                              elevation: 0,
                              color: kF4F4F4,
                              child: Container(
                                padding:
                                    EdgeInsets.fromLTRB(10.0, 0.0, 10.0, 0),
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
                            height: MediaQuery.of(context).size.height * 0.3,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 18.0),
                              child: _buildItemCategory(context, _category),
                            ),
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

  _buildActionCategoryChild(BuildContext context, String title) {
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
              padding: EdgeInsets.symmetric(horizontal: 20.0),
              child: Container(
                  child: DefaultTextStyle(
                      style: TextStyle(color: Colors.black),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            child: Text(title.toString(),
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
                          Padding(
                            padding: EdgeInsets.only(bottom: 15.0),
                            child: _buildItemCategoryChild(
                              context,
                              _categorychild,
                              _categorychild,
                            ),
                          ),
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

  _buildActionLabelChild(BuildContext contextt, String title) {
    return showGeneralDialog(
        context: contextt,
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
                            child: Text(title.toString(),
                                style: TextStyle(
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold)),
                            alignment: Alignment.center,
                            padding: EdgeInsets.only(top: 20.0, bottom: 0.0),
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
                            height: MediaQuery.of(context).size.height * 0.13,
                            child: _buildItemLabelChild(
                                context, _labelChild, _labelChild, Container()),
                          ),
                        ],
                      )),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(15.0)),
                    color: kEFEFEF,
                  )),
            ),
          );
        });
  }

  _buildActionTag(BuildContext context) {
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
                            child: const Text(AppString.textTag,
                                style: TextStyle(
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold)),
                            alignment: Alignment.center,
                            padding:
                                const EdgeInsets.only(top: 20.0, bottom: 0.0),
                          ),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 20.0),
                            child: Card(
                              elevation: 0,
                              color: kF4F4F4,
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
                          SizedBox(
                            // height: MediaQuery.of(context).size.height * 0.267,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 15.0),
                              child: _buildItemTag(context, _tag, _colorTag),
                            ),
                          )
                        ],
                      )),
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(15.0)),
                    color: kF4F4F4,
                  )),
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

  _buildItemCategory(
    BuildContext context,
    List title,
  ) {
    return ListView.builder(
        padding: EdgeInsets.zero,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              Navigator.pop(context);
              _buildActionCategoryChild(context, title[index].toString());
              // Navigator.pop(context);
            },
            child: Container(
              color: Colors.white,
              margin: EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
              padding: EdgeInsets.all(10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(title[index].toString()),
                  Icon(Icons.arrow_right)
                ],
              ),
            ),
          );
        },
        itemCount: title.length,
        shrinkWrap: true);
  }

  _buildItemLabel(BuildContext context, dynamic title, List<dynamic> length,
      Widget widget) {
    return ListView.builder(
        padding: EdgeInsets.zero,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              Navigator.pop(context);
              // Navigator.pop(context);
              _buildActionLabelChild(context, _label[index].toString());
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

  _buildItemCategoryChild(
      BuildContext context, List<dynamic> title, List<dynamic> length) {
    return ListView.builder(
        padding: EdgeInsets.zero,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              // ScaffoldMessenger.of(context).showSnackBar(
              //     SnackBar(content: Text(_categorychild[index].toString())));
              setState(() {
                _dbCategory = _category[index].toString() +
                    ' / ' +
                    _categorychild[index].toString();
              });
              Navigator.pop(context);
              // Navigator.pop(context);
            },
            child: SizedBox(
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
                color: Colors.white,
                padding: EdgeInsets.all(10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: MediaQuery.of(context).size.width * 0.7,
                      child: Text(
                        title[index].toString(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    )
                  ],
                ),
              ),
            ),
          );
        },
        itemCount: length.length,
        shrinkWrap: true);
  }

  _buildItemLabelChild(
      BuildContext context, List title, List<dynamic> length, Widget widget) {
    return ListView.builder(
        padding: EdgeInsets.zero,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              //ScaffoldMessenger.of(context).showSnackBar(
              //   SnackBar(content: Text(_categorychild[index].toString())));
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

  _buildItemTag(BuildContext context, List<dynamic> status, dynamic color) {
    return SizedBox(
        child: ListView.builder(
            padding: EdgeInsets.zero,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () {
                  // ScaffoldMessenger.of(context).showSnackBar(
                  //     SnackBar(content: Text(status[index].toString())));
                  setState(() {
                    _dbTag = status[index].toString();
                  });
                  Navigator.pop(context);
                },
                child: Container(
                    color: Colors.white,
                    margin:
                        EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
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
  }

  _buildItemPriority(
      BuildContext context, List<dynamic> status, dynamic color) {
    return Container(
        child: ListView.builder(
            padding: EdgeInsets.zero,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () {
                  // ScaffoldMessenger.of(context).showSnackBar(
                  //     SnackBar(content: Text(status[index].toString())));
                  setState(() {
                    _dbPriority = status[index].toString();
                  });

                  Navigator.pop(context);
                },
                child: Container(
                    color: Colors.white,
                    margin:
                        EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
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
  }

  _buildActionAssignee(BuildContext context) {
    var size = MediaQuery.of(context).size;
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
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(Radius.circular(15.0)),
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
                          alignment: Alignment.center,
                          child: const Text(
                            AppString.textAssignee,
                            style: TextStyle(
                                color: Colors.black,
                                fontSize: 18.0,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        Card(
                          elevation: 0,
                          color: kF4F4F4,
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 10.0),
                            child: TextFormField(
                              controller: edittingSearch,
                              decoration: InputDecoration(
                                  hintText: AppString.textSearch,
                                  hintStyle: TextStyle(color: kCFCFCF),
                                  suffixIcon: IconButton(
                                    icon: const Icon(Icons.search),
                                    onPressed: () {},
                                  )),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: size.height * 0.4,
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            itemBuilder: (context, index) => Card(
                              child: ListTile(
                                onTap: () {
                                  Navigator.pop(context);
                                  _buildActionAssigneeToGroup(
                                    context: context,
                                    title:
                                        dataAssignee[index].createby.toString(),
                                  );
                                },
                                title: Text(
                                  dataAssignee[index].createby.toString(),
                                  style: TextStyle(
                                    color: kAppBar,
                                    fontSize: 16.0,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                leading: const CircleAvatar(
                                    backgroundColor: Colors.amber),
                                subtitle: Text(
                                  dataAssignee[index].title.toString(),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: const Icon(Icons.arrow_right_sharp),
                              ),
                            ),
                            itemCount: dataAssignee.length,
                            shrinkWrap: true,
                          ),
                        ),
                        TextButton(
                            onPressed: () {
                              setState(() {
                                textAssignee = User.fromJson(userMap)
                                        .departments
                                        .reduce((before, after) =>
                                            before['name'] +
                                            ',' +
                                            after['name']) +
                                    '/' +
                                    User.fromJson(userMap).data_user.fullname;
                                ;
                                Navigator.pop(context);
                              });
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

  buildIconSend() {
    if (edittingAnswer.text.isEmpty) {
      return true;
    }
    return false;
  }

  _offsetPopup() => DropdownButtonHideUnderline(
        child: DropdownButton2(
          itemPadding: const EdgeInsets.symmetric(horizontal: 0.0),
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
  Widget _buildBottom(BuildContext context) {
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
                    onChanged: (text) {
                      setState(() {
                        edittingAnswer.text;
                      });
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
                      hintText: AppString.textenteradescription,
                      hintStyle: TextStyle(fontSize: 13.0, color: kD9D9D9),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            )),
        _image.isEmpty && _files.isEmpty
            ? const SizedBox()
            : Container(
                color: kF4F4F4,
                padding: const EdgeInsets.only(left: 5.0, bottom: 3.0),
                child: Row(
                  children: [
                    Text(
                      '${AppString.textAttachedFiles} ${imageFileList!.length + _files.length}',
                    ),
                  ],
                ),
              ),
        _image.isEmpty
            ? const SizedBox()
            : Container(
                color: kF4F4F4,
                height: 120.0,
                child: GridView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: imageFileList!.length,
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
                                                color: Colors.black,
                                              )),
                                          HeroMode(
                                            enabled: false,
                                            child: Hero(
                                                child: Column(
                                                  children: [
                                                    Image.file(
                                                      File(imageFileList![index]
                                                          .path),
                                                      fit: BoxFit.contain,
                                                    ),
                                                  ],
                                                ),
                                                tag: 'photo'),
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
                              Center(
                                child: Column(
                                  children: [
                                    Expanded(
                                      flex: 5,
                                      child: Image.file(
                                        File(imageFileList![index].path),
                                        height: 80.0,
                                        width: 80.0,
                                      ),
                                    ),
                                    Expanded(
                                      flex: 1,
                                      child: ConstrainedBox(
                                        constraints:
                                            const BoxConstraints(maxWidth: 100),
                                        child: Text(
                                          '${File(imageFileList![index].path).toString().split('/').last}',
                                          style: const TextStyle(fontSize: 9.0),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Positioned(
                                width: 20.0,
                                right: 4.0,
                                child: GestureDetector(
                                  onTap: () {
                                    removeImages(contexts, index);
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
              ),
        _files.isEmpty
            ? Visibility(visible: visibility, child: SizedBox())
            : SizedBox(
                height: 100.0,
                child: GridView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _files.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 1,
                  ),
                  itemBuilder: (BuildContext contexts, int index) {
                    provider = File(_files[index].path);

                    return Padding(
                      padding: const EdgeInsets.only(right: 5.0),
                      child: Stack(
                        children: [
                          Center(
                            child: Column(
                              children: [
                                GestureDetector(
                                    onTap: () {
                                      OpenFile.open(_files[index].path);
                                    },
                                    child: Column(
                                      children: [
                                        // Image.file(provider!),
                                        result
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
                                                maxHeight:
                                                    MediaQuery.of(context)
                                                            .size
                                                            .height *
                                                        0.08,
                                                maxWidth: 100),
                                            child: Text(
                                                '${File(_files[index].toString().split('/').last)}',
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
                            width: 20.0,
                            right: 4.0,
                            child: GestureDetector(
                              onTap: () {
                                removeFile(contexts, index);
                              },
                              child: const Icon(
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
        _buildItemsOption(context),
      ],
    );
  }

  _buildItemsOption(BuildContext context) {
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
                        getImageFromGallery(context);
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
                // alignment: Alignment.centerRight,
                // child: GestureDetector(
                //     onTap: () {
                //       Navigator.push(
                //           context,
                //           CupertinoPageRoute(
                //               builder: (BuildContext context) => MacroScreen()));
                //     },
                //     child: SvgPicture.asset(
                //       'assets/icon/thunder-icon.svg',
                //       width: 20.0,
                //       height: 20.0,
                //       color: k9E9E9E,
                //     )),
                ),
          )
        ],
      ),
    );
  }
}
