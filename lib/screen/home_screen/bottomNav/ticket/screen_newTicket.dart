import 'dart:convert';
import 'dart:math';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:file_picker/file_picker.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/appdata/HexColor.dart';
import 'package:midesk/appdata/size.dart';
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:path/path.dart' as p;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen_macro.dart';
import 'dart:io';
import 'package:open_file/open_file.dart';

import 'item_ticket/item_priority.dart';
import 'item_ticket/item_status_created.dart';

class NewTicketScreen extends StatefulWidget {
  const NewTicketScreen({Key? key}) : super(key: key);

  @override
  State<NewTicketScreen> createState() => _NewTicketScreenState();
}

class _NewTicketScreenState extends State<NewTicketScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List persons = [];
  List original = [];
  TextEditingController edittingTitle = TextEditingController();
  TextEditingController edittingName = TextEditingController();
  TextEditingController edittingAnswer = TextEditingController();
  TextEditingController edittingSearch = TextEditingController();

  Object? selectedRadioStatus;
  bool? resultShowItemFile;
  Object? selectedRadioPriority;

  late List<XFile> _image = [];
  late List<File> _files = [];
  final ImagePicker imagePicker = ImagePicker();
  List<XFile>? imageFileList = [];
  File? provider;
  final _key = GlobalKey<FormState>();
  String? _dbStatus = '';
  String _dbPriority = '';
  String _dbCategory = '';
  String _dbTag = '';
  String _dbLabel = '';
  String textAssignee = '-';
  var result;
  final List<String> items = [
    'Public Reply',
    'Internal Note',
  ];
  var req = 'Requester';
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
    'Thông báo và thu nhăc cước ',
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
  final _colorStatus = [
    '#B9B811'.ConvertHextoColor(),
    '#C80000'.ConvertHextoColor(),
    '#15BDE9'.ConvertHextoColor(),
    Colors.grey,
  ];
  final _priority = ["Urgent", "High", "Normal", "Low"];
  final _colorPri = [
    '#F83636'.ConvertHextoColor(),
    '#C8342A'.ConvertHextoColor(),
    '#65CC14'.ConvertHextoColor(),
    '#9715E7'.ConvertHextoColor(),
  ];
  final _tag = ['Midesk', 'MiCXM', 'MiPBX', 'MiPBX'];
  final _colorTag = [
    '#BCF2C5'.ConvertHextoColor(),
    '#239574'.ConvertHextoColor(),
    '#239574'.ConvertHextoColor(),
    '#B85BEA'.ConvertHextoColor()
  ];
  var dataAssignee = Ticket.fakeDataAssignee;
  final dataFake = Ticket.fakeData;

  bool visibility = true;
  final _random = Random();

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

  String formatTime(DateTime? time) {
    if (time != null) {
      String dateString = DateFormat('d/M/y').format(time);
      return dateString;
    }
    return 'n/a';
  }

  TextEditingController txtQuery = new TextEditingController();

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
    List result = [];
    persons.forEach((p) {
      var names = p["createby"].toString().toLowerCase();
      if (names.contains(query)) {
        result.add(p);
      }
    });
    persons = result;
    setState(() {});
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadData();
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
      child: Scaffold(
        key: _scaffoldKey,
        body: SafeArea(
          child: Column(children: [
            Container(
              color: '#69BC86'.ConvertHextoColor(),
              height: MediaQuery.of(context).size.height * 0.07,
              child: Row(
                children: [
                  Container(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        icon: const Icon(Icons.keyboard_backspace_rounded),
                        onPressed: () {
                          Navigator.maybePop(context);
                        },
                      )),
                  Expanded(
                    child: Align(
                      alignment: Alignment.center,
                      child: Text(
                        'New Ticket',
                        style: TextStyle(
                            fontSize: textMedium, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  GestureDetector(
                    child: Container(
                      padding: const EdgeInsets.only(right: 20.0),
                      alignment: Alignment.centerRight,
                      child: buildIconSend()
                          ? SvgPicture.asset(
                              'assets/icon/send_icon.svg',
                              height: 25.0,
                              width: 25.0,
                            )
                          : SvgPicture.asset(
                              'assets/icon/unsend_icon.svg',
                              height: 25.0,
                              width: 25.0,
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
                                  getTicketsDetail: null));
                        } catch (Exeption) {
                          print('eerrorr + $Exeption');
                        }
                        Navigator.pop(context);
                      } else {
                        return null;
                      }
                    },
                  )
                ],
              ),
            ),
            Container(
                decoration: BoxDecoration(
              border:
                  Border.all(color: const Color.fromARGB(255, 223, 223, 223)),
            )),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Padding(
                  padding: const EdgeInsets.only(left: 10.0, right: 10.0),
                  child: Form(
                    key: _key,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                            controller: edittingTitle,
                            maxLines: 10,
                            minLines: 1,
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Please, enter title';
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              hintText: 'Write a subject...',
                              hintStyle: TextStyle(
                                fontSize: texthintSubject,
                                fontStyle: FontStyle.italic,
                                color: ColorHex.subtitle.ConvertHextoColor(),
                              ),
                            ),
                            style:
                                TextStyle(color: Colors.black, fontSize: 15.0)),
                        InkWell(
                          onTap: () {
                            _buildActionRequest(
                              context: context,
                              title: 'Requester',
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(5.0),
                            child: req == 'Requester'
                                ? Row(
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
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.80,
                                          padding: const EdgeInsets.all(8.0),
                                          child: Text('${req}',
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                  fontSize: textRequester,
                                                  fontWeight: FontWeight.w500)))
                                    ],
                                  )
                                : Text('${req}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        color: '#69BC86'.ConvertHextoColor(),
                                        fontSize: 16.0,
                                        fontWeight: FontWeight.w500)),
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            _buildActionStatus(
                                context,
                                'Status',
                                _buildItemStatus(
                                    context, _status, _colorStatus));
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(5.0),
                            child: Row(
                              children: [
                                _dbStatus == ''
                                    ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: EdgeInsets.only(
                                                bottom: 8.0, top: 3.0),
                                            child: _buildStyleTitle('Status'),
                                          ),
                                          Padding(
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 10.0),
                                              child: _Line(context))
                                          // ItemStatusCreated(
                                          //     selectedRadioStatus:
                                          //         selectedRadioStatus),
                                        ],
                                      )
                                    : Container(
                                        padding: EdgeInsets.only(bottom: 20.0),
                                        width:
                                            MediaQuery.of(context).size.width -
                                                30,
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Container(
                                              padding:
                                                  EdgeInsets.only(bottom: 0.0),
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.3,
                                              child: _buildStyleTitle('Status'),
                                            ),
                                            Container(
                                                color: buildColorStatus(
                                                    context, _dbStatus!),
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 5.0,
                                                  vertical: 3.0,
                                                ),
                                                child: Text(
                                                    _dbStatus.toString(),
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                        color: Colors.white,
                                                        fontSize: textContent)))
                                            // ItemStatusCreated(
                                            //     selectedRadioStatus:
                                            //         selectedRadioStatus),
                                          ],
                                        ),
                                      ),
                              ],
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            _buildActionPriority(
                                context,
                                'Priority',
                                _buildItemPriority(
                                    context, _priority, _colorPri));
                          },
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(5.0),
                                child: _dbPriority == ''
                                    ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: EdgeInsets.only(
                                                bottom: 8.0, top: 3.0),
                                            child: _buildStyleTitle('Priority'),
                                          ),
                                          Padding(
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 10.0),
                                              child: _Line(context))
                                          // ItemStatusCreated(
                                          //     selectedRadioStatus:
                                          //         selectedRadioStatus),
                                        ],
                                      )
                                    : Container(
                                        padding: EdgeInsets.only(bottom: 20.0),
                                        width:
                                            MediaQuery.of(context).size.width -
                                                30,
                                        child: Row(
                                          children: [
                                            Container(
                                              padding:
                                                  EdgeInsets.only(bottom: 0.0),
                                              child:
                                                  _buildStyleTitle('Priority'),
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.3,
                                            ),
                                            Container(
                                              child: SizedBox(
                                                child: Container(
                                                    color: buildColorPriority(
                                                        context, _dbPriority),
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            vertical: 3.0,
                                                            horizontal: 5.0),
                                                    child: Text(
                                                        _dbPriority.toString(),
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: TextStyle(
                                                            fontSize:
                                                                textContent,
                                                            color:
                                                                Colors.white))),
                                              ),
                                            )
                                            // ItemStatusCreated(
                                            //     selectedRadioStatus:
                                            //         selectedRadioStatus),
                                          ],
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            _buildActionAssignee(context);
                          },
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(5.0),
                                child: textAssignee == '-'
                                    ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                              padding: EdgeInsets.only(
                                                  bottom: 8.0, top: 3.0),
                                              child:
                                                  _buildStyleTitle('Assignee')),
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                                vertical: 10.0),
                                            child: _Line(context),
                                          )
                                        ],
                                      )
                                    : Container(
                                        padding: EdgeInsets.only(bottom: 20.0),
                                        width:
                                            MediaQuery.of(context).size.width -
                                                30,
                                        child: Row(
                                          children: [
                                            Container(
                                              padding:
                                                  EdgeInsets.only(bottom: 0.0),
                                              child:
                                                  _buildStyleTitle('Assignee'),
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.3,
                                            ),
                                            SizedBox(
                                              child: Container(
                                                padding: EdgeInsets.symmetric(
                                                    vertical: 00.0),
                                                child: Text('${textAssignee}',
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                        color: '#69BC86'
                                                            .ConvertHextoColor(),
                                                        fontSize: textContent,
                                                        fontWeight:
                                                            FontWeight.w500)),
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                              )
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            _buildActionCategory(context);
                          },
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(5.0),
                                child: _dbCategory == ''
                                    ? Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                              padding: const EdgeInsets.only(
                                                  bottom: 8.0, top: 3.0),
                                              child:
                                                  _buildStyleTitle('Category')),
                                          Container(
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 10.0),
                                              child: _Line(context)),
                                        ],
                                      )
                                    : Container(
                                        padding: EdgeInsets.only(bottom: 20.0),
                                        width:
                                            MediaQuery.of(context).size.width -
                                                30,
                                        child: Row(
                                          children: [
                                            Container(
                                              padding:
                                                  EdgeInsets.only(bottom: 0.0),
                                              child:
                                                  _buildStyleTitle('Category'),
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.3,
                                            ),
                                            SizedBox(
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.6,
                                              child: Container(
                                                padding: EdgeInsets.symmetric(
                                                    vertical: 0.0),
                                                child: Text('${_dbCategory}',
                                                    maxLines: 10,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: textContent,
                                                    )),
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            _buildActionTag(context,
                                _buildItemTag(context, _tag, _colorTag));
                          },
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(5.0),
                                child: _dbTag == ''
                                    ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                              padding: EdgeInsets.only(
                                                  bottom: 8.0, top: 3.0),
                                              child: _buildStyleTitle('Tag')),
                                          Container(
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 15.0),
                                              child: _Line(context))
                                        ],
                                      )
                                    : Container(
                                        padding: EdgeInsets.only(bottom: 20.0),
                                        width:
                                            MediaQuery.of(context).size.width -
                                                30,
                                        child: Row(
                                          children: [
                                            Container(
                                              padding:
                                                  EdgeInsets.only(bottom: 0.0),
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.3,
                                              child: _buildStyleTitle('Tag'),
                                            ),
                                            SizedBox(
                                              child: Container(
                                                  padding: EdgeInsets.symmetric(
                                                      vertical: 00.0),
                                                  child: Container(
                                                    color: Colors.red,
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            vertical: 3.0,
                                                            horizontal: 5.0),
                                                    child: Text('${_dbTag}',
                                                        maxLines: 2,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: TextStyle(
                                                          color: Colors.white,
                                                          fontSize: textContent,
                                                        )),
                                                  )),
                                            )
                                          ],
                                        ),
                                      ),
                              )
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            _buildActionLabel(context);
                          },
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(5.0),
                                child: _dbLabel == ''
                                    ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                              padding: EdgeInsets.only(
                                                  bottom: 8.0, top: 3.0),
                                              child: _buildStyleTitle('Label')),
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                                vertical: 15.0),
                                            child: _Line(context),
                                          )
                                        ],
                                      )
                                    : Container(
                                        width:
                                            MediaQuery.of(context).size.width -
                                                30,
                                        child: Row(
                                          children: [
                                            Container(
                                              padding:
                                                  EdgeInsets.only(bottom: 0.0),
                                              child: _buildStyleTitle('Label'),
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.3,
                                            ),
                                            SizedBox(
                                              child: Container(
                                                  padding: EdgeInsets.symmetric(
                                                      vertical: 00.0),
                                                  child: Container(
                                                    color: Colors.purple,
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            horizontal: 5.0,
                                                            vertical: 3.0),
                                                    child: Text('${_dbLabel}',
                                                        maxLines: 2,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                          color: Colors.white,
                                                          fontSize: textContent,
                                                        )),
                                                  )),
                                            )
                                          ],
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            _buildBottom(context),
          ]),
        ),
      ),
    );
  }

  _Line(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.9,
      decoration: BoxDecoration(
          border: Border.all(width: 0.5, color: Colors.grey[350]!)),
    );
  }

  _buildStyleTitle(String title) => Text(title,
      style: TextStyle(
        fontWeight: FontWeight.bold,
      ));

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
          return StatefulBuilder(
            builder: (context, setStates) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius:
                          const BorderRadius.all(Radius.circular(15.0)),
                      color: '#F4F4F4'.ConvertHextoColor(),
                    ),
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
                              color: '#F4F4F4'.ConvertHextoColor(),
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 10.0),
                                // padding: const EdgeInsets.all(10.0),
                                child: TextFormField(
                                  onChanged: (_) {
                                    setStates(() {
                                      search(txtQuery.text.toString());
                                    });
                                  },
                                  controller: txtQuery,
                                  decoration: InputDecoration(
                                      hintText: 'Search',
                                      hintStyle: TextStyle(
                                          color: '#CFCFCF'.ConvertHextoColor()),
                                      suffixIcon: IconButton(
                                        icon: Icon(Icons.search),
                                        onPressed: () {},
                                      )),
                                ),
                              ),
                            ),
                            Container(
                              height: 400.0,
                              child: ListView.builder(
                                padding: EdgeInsets.zero,
                                itemBuilder: (context, index) {
                                  return Card(
                                    child: ListTile(
                                      onTap: () {
                                        Navigator.pop(context);
                                        setState(() {
                                          req = persons[index]['createby'];
                                        });
                                      },
                                      title: Text(
                                        persons[index]['createby'] ??
                                            persons[index]['createby']
                                                .toString(),
                                        // data[index],
                                        style: TextStyle(
                                          color: '#69BC86'.ConvertHextoColor(),
                                          fontSize: 16.0,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      leading: CircleAvatar(
                                        child: Text(persons[index]['createby']
                                                [0]
                                            .toString()),
                                        backgroundColor: Colors.primaries[
                                                _random.nextInt(
                                                    Colors.primaries.length)]
                                            [_random.nextInt(9) * 100],
                                      ),
                                      subtitle: const Text(
                                        'employee@mitek.com',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  );
                                },
                                itemCount: persons.length,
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
                                      onPressed: () {},
                                      child: Row(
                                        children: const [
                                          CircleAvatar(
                                            backgroundColor: Colors.blue,
                                            radius: 10.0,
                                            child: Icon(Icons.add, size: 14.0),
                                          ),
                                          Padding(
                                            child: Text('Add new'),
                                            padding: EdgeInsets.only(left: 5.0),
                                          )
                                        ],
                                      )),
                                  TextButton(
                                      onPressed: () {},
                                      child: const Text(
                                        'Take me',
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
          );
        });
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
                  color: '#F4F4F4'.ConvertHextoColor(),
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
                          color: '#F4F4F4'.ConvertHextoColor(),
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 10.0),

                            //    padding: const EdgeInsets.all(10.0),
                            child: TextFormField(
                              controller: edittingSearch,
                              decoration: InputDecoration(
                                  hintText: 'Search',
                                  hintStyle: TextStyle(
                                      color: '#CFCFCF'.ConvertHextoColor()),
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
                                    color: '#69BC86'.ConvertHextoColor(),
                                    fontSize: 16.0,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                leading: CircleAvatar(
                                  backgroundColor: Colors.primaries[_random
                                          .nextInt(Colors.primaries.length)]
                                      [_random.nextInt(9) * 100],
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
                              'Take me',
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
                            child: Text('Label',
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
                              color: '#EFEFEF'.ConvertHextoColor(),
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 10.0),
                                child: TextFormField(
                                  controller: edittingSearch,
                                  decoration: InputDecoration(
                                      hintText: 'Search',
                                      hintStyle: TextStyle(
                                          color: '#CFCFCF'.ConvertHextoColor()),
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
                    color: '#EFEFEF'.ConvertHextoColor(),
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
                            child: Text('Category',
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
                              color: '#F4F4F4'.ConvertHextoColor(),
                              child: Container(
                                padding:
                                    EdgeInsets.fromLTRB(10.0, 0.0, 10.0, 0),
                                child: TextFormField(
                                  controller: edittingSearch,
                                  decoration: InputDecoration(
                                      hintText: 'Search',
                                      hintStyle: TextStyle(
                                          color: '#CFCFCF'.ConvertHextoColor()),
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
                    color: '#F4F4F4'.ConvertHextoColor(),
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
                              color: '#F4F4F4'.ConvertHextoColor(),
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 10.0),
                                child: TextFormField(
                                  controller: edittingSearch,
                                  decoration: InputDecoration(
                                      hintText: 'Search',
                                      hintStyle: TextStyle(
                                          color: '#CFCFCF'.ConvertHextoColor()),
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
                    color: '#F4F4F4'.ConvertHextoColor(),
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
                              color: '#EFEFEF'.ConvertHextoColor(),
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 10.0),
                                child: TextFormField(
                                  controller: edittingSearch,
                                  decoration: InputDecoration(
                                      hintText: 'Search',
                                      hintStyle: TextStyle(
                                          color: '#CFCFCF'.ConvertHextoColor()),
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
                          Container(
                            padding: EdgeInsets.only(right: 15.0),
                            alignment: Alignment.centerRight,
                            child: TextButton(
                                onPressed: () {},
                                child: Text(
                                  'Properties',
                                  style: TextStyle(color: Colors.blue),
                                )),
                          )
                        ],
                      )),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(15.0)),
                    color: '#EFEFEF'.ConvertHextoColor(),
                  )),
            ),
          );
        });
  }

  _buildActionTag(BuildContext context, Widget widget) {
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
                            child: Text('Tag',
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
                              color: '#F4F4F4'.ConvertHextoColor(),
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 10.0),
                                child: TextFormField(
                                  controller: edittingSearch,
                                  decoration: InputDecoration(
                                      hintText: 'Search',
                                      hintStyle: TextStyle(
                                          color: '#CFCFCF'.ConvertHextoColor()),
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
                              child: widget,
                            ),
                          )
                        ],
                      )),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(15.0)),
                    color: '#F4F4F4'.ConvertHextoColor(),
                  )),
            ),
          );
        });
  }

  _buildActionStatus(BuildContext context, dynamic txt, Widget widget) {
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
                    color: '#F4F4F4'.ConvertHextoColor(),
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
                    color: '#F4F4F4'.ConvertHextoColor(),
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

  buildColorStatus(BuildContext context, String value) {
    Color color;
    if (value == 'Open') {
      color = '#C80000'.ConvertHextoColor();
    } else if (value == 'Solved') {
      color = Colors.grey;
    } else if (value == 'New') {
      color = '#B9B811'.ConvertHextoColor();
    } else if (value == 'Pending') {
      color = '#15BDE9'.ConvertHextoColor();
    } else {
      color = Colors.green;
    }
    return color;
  }

  buildColorPriority(BuildContext context, String value) {
    Color color;
    if (value == 'Urgent') {
      color = '#F83636'.ConvertHextoColor();
    } else if (value == 'High') {
      color = '#C8342A'.ConvertHextoColor();
    } else if (value == 'Normal') {
      color = '#65CC14'.ConvertHextoColor();
    } else if (value == 'Low') {
      color = '#9715E7'.ConvertHextoColor();
    } else {
      color = Colors.green;
    }
    return color;
  }

  _buildItemStatus(BuildContext context, List<dynamic> status, dynamic color) {
    var size = MediaQuery.of(context).size;
    return Container(
      height: size.height * 0.25,
      child: ListView.builder(
          padding: EdgeInsets.zero,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () {
                // ScaffoldMessenger.of(context).showSnackBar(
                //     SnackBar(content: Text(status[index].toString()F)));
                setState(() {
                  _dbStatus = status[index].toString();
                });
                Navigator.pop(context);
              },
              child: Container(
                  color: Colors.white,
                  margin: EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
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
          shrinkWrap: true),
    );
  }

  _buildItemTag(BuildContext context, List<dynamic> status, dynamic color) {
    return Container(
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
                  color: '#F4F4F4'.ConvertHextoColor(),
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
                          child: Text(
                            'Assignee',
                            style: TextStyle(
                                color: Colors.black,
                                fontSize: 18.0,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        Card(
                          elevation: 0,
                          color: '#F4F4F4'.ConvertHextoColor(),
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 10.0),
                            child: TextFormField(
                              controller: edittingSearch,
                              decoration: InputDecoration(
                                  hintText: 'Search',
                                  hintStyle: TextStyle(
                                      color: '#CFCFCF'.ConvertHextoColor()),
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
                                    color: '#69BC86'.ConvertHextoColor(),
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
                            onPressed: () {},
                            child: const Text(
                              'Take me',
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
          itemPadding: const EdgeInsets.symmetric(horizontal: 10.0),
          iconEnabledColor: Colors.blue,
          hint: const Text(
            'Public Reply',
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
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: ColorHex.colorBorderLine.ConvertHextoColor(),
                ),
              ),
            ),
            padding: const EdgeInsets.only(left: 15.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _offsetPopup(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: TextFormField(
                    onChanged: (text) {
                      setState(() {
                        edittingAnswer.text;
                      });
                    },
                    controller: edittingAnswer,
                    // validator: (value) {
                    //   if (value!.isEmpty) {
                    //     return null;
                    //   } else {
                    //     return null;
                    //   }
                    // },
                    maxLines: 3,
                    minLines: 1,
                    decoration: const InputDecoration(
                      hintText: 'Write the answers...',
                      hintStyle: TextStyle(
                          fontSize: 14.0, fontStyle: FontStyle.italic),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            )),
        _image.isEmpty && _files.isEmpty
            ? const SizedBox()
            : Padding(
                padding: const EdgeInsets.only(left: 5.0, bottom: 3.0),
                child: Text(
                  'Tệp đính kèm ${imageFileList!.length + _files.length}',
                ),
              ),
        _image.isEmpty
            ? const SizedBox()
            : SizedBox(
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
                            Navigator.push(context, MaterialPageRoute(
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
        const SizedBox(
          height: 5.0,
        ),
        _files.isEmpty
            ? Visibility(visible: visibility, child: Container())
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
        _buildItemsOption(context)
      ],
    );
  }

  _buildItemsOption(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, bottom: 5.0),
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
                      child: SvgPicture.asset(
                        'assets/icon/image-icon.svg',
                        width: 20.0,
                        height: 20.0,
                      )),
                ),
                Expanded(
                    child: GestureDetector(
                        onTap: () {
                          getImageFromCamera(context);
                        },
                        child: SvgPicture.asset(
                          'assets/icon/camera-icon.svg',
                          width: 20.0,
                          height: 20.0,
                        ))),
                Expanded(
                  child: GestureDetector(
                      onTap: () async {
                        getFile(context);
                      },
                      child: SvgPicture.asset(
                        'assets/icon/file-icon.svg',
                        width: 20.0,
                        height: 20.0,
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
                        MaterialPageRoute(
                            builder: (BuildContext context) =>
                                const MacroScreen()));
                  },
                  child: SvgPicture.asset(
                    'assets/icon/thunder-icon.svg',
                    width: 20.0,
                    height: 20.0,
                  )),
            ),
          )
        ],
      ),
    );
  }

  Widget fileDetails(PlatformFile file) {
    final kb = file.size / 1024;
    final mb = kb / 1024;
    final size = (mb >= 1)
        ? '${mb.toStringAsFixed(2)} MB'
        : '${kb.toStringAsFixed(2)} KB';
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('File Name: ${file.name}'),
          Text('File Size: $size'),
          Text('File Extension: ${file.extension}'),
          Text('File Path: ${file.path}'),
        ],
      ),
    );
  }
}
