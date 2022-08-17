import 'dart:io';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import 'package:midesk/accessories/style/themes.dart' as Style;
import 'package:midesk/appdata/HexColor.dart';
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_priority.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_status_detail.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen_edit_ticket.dart';
import 'package:open_file/open_file.dart';

import 'package:path/path.dart' as p;
import 'item_ticket/item_content_detai.dart';
import 'item_ticket/item_ticket.dart';
import 'screen_macro.dart';
import 'screen_seemore.dart';

class DetailTicketScreen extends StatefulWidget {
  DetailTicketScreen({Key? key, required this.itemTicket, this.indexx})
      : super(key: key);

  Ticket itemTicket;
  int? indexx;
  @override
  State<DetailTicketScreen> createState() => _DetailTicketScreenState();
}

class _DetailTicketScreenState extends State<DetailTicketScreen> {
  final ValueNotifier<bool> _counter = ValueNotifier<bool>(false);
  TextEditingController edittingAnswer = TextEditingController();
  late List<XFile> _image = [];
  late List<File> _files = [];
  List<XFile>? imageFileList = [];
  late bool isVisible = false;
  late final ColorHex colorHex;
  final ImagePicker imagePicker = ImagePicker();
  Object? selectedRadioStatus;
  File? provider;
  var result;
  bool visibility = true;
  Object? selectedRadioPriority;
  final key = GlobalKey<ScaffoldState>();
  final List<String> items = [
    'Public Reply',
    'Internal Note',
  ];
  String dropdownValue = 'Internal Note';
  dynamic index;
  bool isHiddenReply = false;
  bool isHiddenItem = false;
  var datas = Ticket.fakeData;
  List<String> itemsRequester = [
    'Người yêu cầu',
  ];
  List<String> itemsName = [
    'Trương Thị Thu Thảo',
    'La Thanh Hải',
    'Nguyễn Thành Nam'
  ];
  String? selectedValue;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        key: key,
        body: SafeArea(child: _buildBody(context)),
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    //_image = widget.itemTicket.list!;
    _files = widget.itemTicket.files!;
    imageFileList = widget.itemTicket.list!;
    selectedRadioStatus = widget.itemTicket.status;
    selectedRadioPriority = widget.itemTicket.channel;
    index = widget.indexx;
  }

  _buildConTicket(String status, String id, String minutes, String title,
      String action, String nameAssignee, String color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(10.0)),
            color: '#E7E7E7'.ConvertHextoColor()),
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(
              children: [
                Container(
                  width: MediaQuery.of(context).size.width * 0.135,
                  color: color.ConvertHextoColor(),
                  child: DefaultTextStyle(
                    style: TextStyle(),
                    child: DefaultTextStyle(
                      style: TextStyle(),
                      child: Center(
                        child: Text(
                          status,
                          style: TextStyle(color: Colors.white, fontSize: 10.0),
                        ),
                      ),
                    ),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: DefaultTextStyle(
                    style: TextStyle(),
                    child: Text(
                      id,
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 12.0),
                  child: DefaultTextStyle(
                    style: TextStyle(),
                    child: Text(
                      minutes,
                      style: TextStyle(
                          fontStyle: FontStyle.italic,
                          fontSize: 12.0,
                          color: ColorHex.subtitle.ConvertHextoColor()),
                    ),
                  ),
                )
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10.0),
              child: DefaultTextStyle(
                style: TextStyle(),
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.w500,
                      color: '#009C50'.ConvertHextoColor()),
                ),
              ),
            ),
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 10.0),
                  child: DefaultTextStyle(
                    style: TextStyle(),
                    child: Text(action,
                        style: TextStyle(
                            color: ColorHex.subtitle.ConvertHextoColor())),
                  ),
                ),
                DefaultTextStyle(
                  style: TextStyle(),
                  child: Text(nameAssignee,
                      style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: '#242424'.ConvertHextoColor())),
                )
              ],
            )
          ]),
        ),
      ),
    );
  }

  _buildAppbar(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.07,
      child: Row(
        children: [
          index != null && index! % 3 == 0
              ? Expanded(
                  flex: 3,
                  child: Container(
                    padding: EdgeInsets.only(left: 10.0),
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: Icon(
                        Icons.keyboard_backspace_rounded,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      color: Colors.black,
                    ),
                  ),
                )
              : Expanded(
                  flex: 2,
                  child: Container(
                    padding: EdgeInsets.only(left: 10.0),
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: Icon(
                        Icons.keyboard_backspace_rounded,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      color: Colors.black,
                    ),
                  ),
                ),
          Expanded(
            flex: 5,
            child: Center(
              child: Text(
                '#${widget.itemTicket.id}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  fontSize: 16.0,
                ),
              ),
            ),
          ),
          Expanded(
              child: Stack(
            children: [
              IconButton(
                icon: SvgPicture.asset('assets/icon/share-icon.svg'),
                onPressed: () {
                  _buildActionCon(context);
                },
              ),
              Positioned(
                left: 22.0,
                top: 6.0,
                child: CircleAvatar(
                    backgroundColor: Colors.red,
                    radius: 6.9,
                    child: Center(
                        child: index != null && index! % 3 == 0
                            ? Text('1', style: TextStyle(fontSize: 10.0))
                            : Text('3', style: TextStyle(fontSize: 10.0)))),
              ),
            ],
          )),
          Expanded(flex: 1, child: _popupMenu(context)),
          Expanded(
            flex: 1,
            child: IconButton(
                alignment: Alignment.centerLeft,
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: SvgPicture.asset(
                  'assets/icon/send_icon.svg',
                  height: 25.0,
                  width: 25.0,
                )),
          ),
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
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(15.0)),
                color: '#F4F4F4'.ConvertHextoColor(),
              ),
              width: MediaQuery.of(context).size.width - 40,
              height: MediaQuery.of(context).size.height * 0.6,
              padding: EdgeInsets.all(20),
              child: DefaultTextStyle(
                style: TextStyle(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildItemChaCon(context),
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
                                      '#808080'),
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
                                      '#C80000'),
                                  _buildConTicket(
                                      'Pending',
                                      '#1992',
                                      '44 minutes ago',
                                      'Chăm sóc khách hàng của doanh nghiệp và dịch vụ, vexere ,tân cảng và một số doanh nghiệp khác',
                                      'Chỉ định xử lí:',
                                      'Mặc định/Hiếu Hồ',
                                      '#15BDE9'),
                                  _buildConTicket(
                                      'Open',
                                      '#1992',
                                      '28 minutes ago',
                                      'Tư vấn chăm sóc khách hàng',
                                      'Chỉ định xử lí:',
                                      'Mặc định/Ngọc Thùy',
                                      '#C80000')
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
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(15.0)),
                color: '#F4F4F4'.ConvertHextoColor(),
              ),
              width: MediaQuery.of(context).size.width - 40,
              height: MediaQuery.of(context).size.height * 0.6,
              padding: EdgeInsets.all(20),
              child: DefaultTextStyle(
                style: TextStyle(),
                child: Material(
                  child: Container(
                    color: '#F4F4F4'.ConvertHextoColor(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                child: Icon(
                                  Icons.keyboard_backspace_rounded,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                  'Merge ticket #${widget.itemTicket.id}',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 16.0)),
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
                                margin: EdgeInsets.symmetric(
                                    vertical: 5.0, horizontal: 15.0),
                                decoration: BoxDecoration(
                                    border: Border.all(
                                        color: Colors.black, width: 1.0)),
                                child: DropdownButtonHideUnderline(
                                    child: DropdownButton2(
                                  hint: Padding(
                                    padding: EdgeInsets.only(left: 10.0),
                                    child: SizedBox(
                                      width: MediaQuery.of(context).size.width *
                                          0.2,
                                      child: Text(
                                        'Người yêu cầu',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13.0,
                                          color: Theme.of(context).hintColor,
                                        ),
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
                                                  0.2,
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
                                  buttonHeight: 20,
                                  itemHeight: 25,
                                )),
                              ),
                              Container(
                                margin: EdgeInsets.symmetric(
                                    vertical: 5.0, horizontal: 15.0),
                                decoration: BoxDecoration(
                                    border: Border.all(
                                        color: Colors.black, width: 1.0)),
                                child: DropdownButtonHideUnderline(
                                    child: DropdownButton2(
                                  hint: Padding(
                                    padding: EdgeInsets.only(left: 10.0),
                                    child: SizedBox(
                                      width: MediaQuery.of(context).size.width *
                                          0.3,
                                      child: Text(
                                        'Nguyễn Thị Thu Thảo',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13.0,
                                          color: Theme.of(context).hintColor,
                                        ),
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
                                                  0.3,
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
                                  buttonHeight: 20.0,
                                  itemHeight: 25.0,
                                )),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15.0),
                          child: Divider(
                            thickness: 1.0,
                            color: Colors.black,
                          ),
                        ),
                        Container(
                          height: 30.0,
                          child: Row(
                            children: [
                              Checkbox(value: true, onChanged: (_) {}),
                              Text('Lấy tất cả nội dung của phiếu',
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
                              Checkbox(value: true, onChanged: (_) {}),
                              Text('Lấy tất cả sự kiện của phiếu',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                  )),
                            ],
                          ),
                        ),
                        Container(
                          height: MediaQuery.of(context).size.height * 0.35,
                          child: ListView.builder(
                            itemBuilder: (context, index) {
                              return itemMerge();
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

  Widget itemMerge() {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 5.0),
      padding: EdgeInsets.all(10.0),
      decoration: BoxDecoration(
          border: Border.all(width: 0.5),
          borderRadius: BorderRadius.all(Radius.circular(8.0))),
      child: Container(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 5.0, vertical: 3.0),
                    color: "#C1C000".ConvertHextoColor(),
                    child: Text("New"),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: Text('#1941',
                        style: TextStyle(
                            fontSize: 12.0, fontWeight: FontWeight.w500)),
                  ),
                ],
              ),
              ValueListenableBuilder(
                builder: (context, value, child) {
                  return GestureDetector(
                    onTap: () {
                      _counter.value = !_counter.value;
                    },
                    child: _counter.value == false
                        ? Icon(Icons.add_circle, color: Colors.grey)
                        : Icon(Icons.check_circle, color: Colors.green),
                  );
                },
                valueListenable: _counter,
              )
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
            child: Text("Tư vấn",
                style: TextStyle(
                    color: Colors.green, fontWeight: FontWeight.w500)),
          ),
          Text("Từ: Thảo - 23/06/2022 11:30pm",
              style: TextStyle(fontSize: 12.0, fontStyle: FontStyle.italic))
        ]),
      ),
    );
  }

  _buildItemChaCon(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
        'Parent-child relationship ticket',
        style: TextStyle(
          color: Colors.black,
          decoration: TextDecoration.none,
          fontWeight: FontWeight.bold,
          fontSize: 20.0,
        ),
      ),
      Divider(
        color: Colors.black,
      ),
      Padding(
        padding: EdgeInsets.only(bottom: 8.0, top: 5.0),
        child: index != null && index! % 3 == 0
            ? Text(
                'Parent ticket',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16.0,
                  fontWeight: FontWeight.w500,
                  decoration: TextDecoration.none,
                ),
              )
            : Text(
                '3 Child ticket',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16.0,
                  fontWeight: FontWeight.w500,
                  decoration: TextDecoration.none,
                ),
              ),
      ),
    ]);
  }

  _popupMenu(BuildContext context) {
    return PopupMenuButton<int>(
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 1,
          onTap: () {
            Future(
              () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => ScreenEditTicket(
                          ticket: widget.itemTicket,
                        )),
              ),
            );
          },
          child: Text(
            "Edit",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
          ),
        ),
        PopupMenuItem(
          onTap: () {
            // Navigator.pop(context);
            Future(() => showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: const Text('Delete Ticket?'),
                    content: SingleChildScrollView(
                      child: ListBody(children: [
                        const Text('Do you want to delete this Ticket?'),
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
                          //     datas.remove();
                          setState(() {});
                          // });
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
                          'Canel',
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
          child: Text(
            "Delete",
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
          child: Text(
            "Merge",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
          ),
        ),
        PopupMenuItem(
          value: 2,
          child: Text(
            "Link",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
          ),
        ),
        widget.indexx != null && widget.indexx! % 3 == 0
            ? PopupMenuItem(
                value: 2,
                child: Text(
                  "Parent-child",
                  style: TextStyle(
                      color: Colors.black, fontWeight: FontWeight.w500),
                ),
              )
            : PopupMenuItem(
                child: Container(),
                enabled: false,
              ),
      ],
      icon: Icon(
        Icons.more_vert_rounded,
        color: '#D9D9D9'.ConvertHextoColor(),
      ),
      offset: Offset(40, 50.0),
    );
  }

  getImageFromGallery(BuildContext context) async {
    final List<XFile>? selectedImages = await imagePicker.pickMultiImage();
    if (selectedImages!.isNotEmpty) {
      imageFileList!.addAll(selectedImages);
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
      String dateString = DateFormat('dd/MM/yyyy').format(time);
      return dateString;
    }
    return 'n/a';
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

    //print(extension);
    if (rs != null) {
      _files = rs.paths.map((path) => File(path!)).cast<File>().toList();
      //_files!.addAll(rs);
      print('length file ${_files.length}');
      // getFile(context);

      setState(() {
        _files;
      });
    } else {
      return;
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

  Widget _buildBody(BuildContext context) {
    return Column(
      children: [
        _buildAppbar(context),
        buildLine(),
        _buildContent(context),
        _buildBottom(context),
      ],
    );
  }

  Container buildLine() {
    return Container(
        decoration: BoxDecoration(
      border: Border.all(color: Color.fromARGB(255, 223, 223, 223)),
    ));
  }

  Expanded _buildContent(BuildContext context) {
    return Expanded(
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        //physics: BouncingScrollPhysics,
        child: Column(
          children: [
            Container(
              color: '#F4F4F4'.ConvertHextoColor(),
              child: Column(children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: MediaQuery.of(context).size.width,
                      padding: const EdgeInsets.all(20.0),
                      child: Text(
                        '${widget.itemTicket.title}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18.0),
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
                              Container(
                                width: MediaQuery.of(context).size.width * 0.8,
                                padding: const EdgeInsets.only(bottom: 5.0),
                                child: Text('${widget.itemTicket.createby}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: '#69BC86'.ConvertHextoColor(),
                                      fontSize: 16.0,
                                    )),
                              ),
                              Text(formatTime(DateTime.now()),
                                  style: TextStyle(
                                    fontSize: 13.0,
                                    color: '#9E9E9E'.ConvertHextoColor(),
                                  ))
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () {},
                        child: Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(15.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    child: const Text('Status'),
                                    width: 60.0,
                                    padding: const EdgeInsets.only(bottom: 5.0),
                                  ),
                                  ItemStatusDetail(
                                      selectedRadioStatus: selectedRadioStatus)
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                      InkWell(
                        child: Padding(
                          padding: const EdgeInsets.all(15.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    child: const Text('Priority'),
                                    width: 60.0,
                                    padding: const EdgeInsets.only(bottom: 5.0),
                                  ),
                                  ItemPriority(
                                      selectedRadioPriority:
                                          selectedRadioPriority),
                                ],
                              ),
                              // Container(
                              //   child: Text('Thấp'),
                              // )
                            ],
                          ),
                        ),
                      ),
                      InkWell(
                        //   onTap: _showBottomSheetAssignee,
                        child: Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(15.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    child: const Text('Chanel'),
                                    width: 60.0,
                                    padding: const EdgeInsets.only(bottom: 5.0),
                                  ),
                                  Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10.0, vertical: 3.0),
                                      color: '#03A9F4'.ConvertHextoColor(),
                                      child: const Text(
                                        'Zalo',
                                        style: TextStyle(color: Colors.white),
                                      ))
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                                padding: EdgeInsets.only(bottom: 5.0),
                                child: Text('Assignee')),
                            Text('${widget.itemTicket.is_delete_date ?? '-'}',
                                style: TextStyle(color: Colors.grey))
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 20.0, top: 15.0),
                      child: TextButton(
                        child: const Text(
                          'See more',
                          style: TextStyle(color: Colors.blue, fontSize: 13),
                        ),
                        onPressed: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => SeemoreScreen(
                                    itemTicket:
                                        ItemTicket(ticket: widget.itemTicket)),
                              ));
                        },
                      ),
                    )
                  ],
                ),
              ]),
            ),
            Padding(
              padding: EdgeInsets.only(
                  left: 22.0, right: 22.0, top: 20.0, bottom: 0.0),
              child: _buildItemChat(context,
                  date: null,
                  image: widget.itemTicket.requester_type,
                  name: widget.itemTicket.createby,
                  title: widget.itemTicket.getTicketsDetail![0].content),
            ),
            Container(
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
                  child: Stack(children: [
                    Container(
                        decoration: BoxDecoration(
                      border: Border.all(
                          color: const Color.fromARGB(255, 168, 168, 168)),
                    )),
                    Container(
                      padding: const EdgeInsets.only(
                          left: 10.0, bottom: 5.0, top: 5.0),
                      child: CircleAvatar(
                        radius: 16.0,
                        backgroundColor: '#D9D9D9'.ConvertHextoColor(),
                        child: const Text(
                          '5',
                          style: TextStyle(fontSize: 13.0, color: Colors.black),
                        ),
                      ),
                    )
                  ], alignment: AlignmentDirectional.centerStart),
                ),
              ),
            ),
            Visibility(
              visible: isVisible,
              child: Container(
                padding: const EdgeInsets.only(
                  left: 12.0,
                  right: 12.0,
                  bottom: 12.0,
                ),
                child: Column(
                  children: [
                    SizedBox(
                      child: Scrollbar(
                        child: ItemContentDetail(
                          ticket: Ticket(
                              id: null,
                              list: null,
                              ticket_id: null,
                              title: null,
                              priority: null,
                              status: 'assets/images/user_5.png',
                              category: null,
                              assign_agent: null,
                              assign_team: null,
                              requester: null,
                              groupid: null,
                              createby: widget.itemTicket.createby,
                              channel:
                                  '''<div class="col-12 col-md-8 order-lg-2"><article class="story story--secondary "><figure class="story__thumb"><a href="/nghi-quyet-cua-bo-chinh-tri-ve-phuong-huong-phat-trien-thu-do-ha-noi.html" title="Nghị quyết của Bộ Chính trị về phương hướng phát triển Thủ đô Hà Nội"><img class="img-fluid lazy loaded" src="https://static.kinhtedothi.vn/633x356/images/upload/2022/05/05/ha-noi-hom-nay.jpg" alt="Nghị quyết của Bộ Chính trị về phương hướng phát triển Thủ đô Hà Nội" title="Nghị quyết của Bộ Chính trị về phương hướng phát triển Thủ đô Hà Nội" style=""></a></figure>
				<header class="story__header"><h3 class="story__title"></h3><h3 class="story__title"><a class="" href="https://kinhtedothi.vn/nghi-quyet-cua-bo-chinh-tri-ve-phuong-huong-phat-trien-thu-do-ha-noi.html" title="Nghị quyết của Bộ Chính trị về phương hướng phát triển Thủ đô Hà Nội">Nghị quyết của Bộ Chính trị về phương hướng phát triển Thủ đô Hà Nội</a></h3>
					<div class="story__summary">Kinhtedothi - Ngày 5/5, Tổng Bí thư Nguyễn Phú Trọng đã ký ban hành Nghị quyết số 15-NQ/TW của Bộ Chính trị về phương hướng, nhiệm vụ phát triển Thủ đô Hà Nội đến năm 2030, tầm nhìn đến năm 2045.</div>
					<div class="story__meta"><time>20:53 05/05/2022</time></div></header></article></div>''',
                              requester_type: 'assets/images/user_4.png',
                              datecreate: null,
                              is_delete: null,
                              is_delete_date: null,
                              is_delete_creby: null,
                              getTicketsDetail: null),
                        ),
                        thickness: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: 22.0, right: 22.0, bottom: 10.0),
              child: _buildItemChat(context,
                  date: null,
                  image: 'assets/images/user_2.png',
                  name: 'Nguyễn Chí Vi',
                  title:
                      'Only specify the bloc if you wish to provide a bloc that '
                      ' is otherwise not accessible via BlocProvider and the current BuildContext.'),
            )
          ],
        ),
      ),
    );
  }

  _buildItemChat(BuildContext context,
      {required dynamic name,
      required dynamic title,
      required dynamic date,
      required dynamic image}) {
    return InkWell(
      onTap: () {
        setState(() {
          isVisible = !isVisible;
        });
      },
      child: Container(
        decoration: BoxDecoration(
            border: Border.all(
              width: 0.3,
              color: ColorHex.borderMessage.ConvertHextoColor(),
            ),
            borderRadius: const BorderRadius.all(Radius.circular(17.0))),
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundImage: AssetImage(image),
                ),
                Container(
                  padding: const EdgeInsets.only(
                    left: 13.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: MediaQuery.of(context).size.width * 0.5,
                        padding: const EdgeInsets.only(bottom: 5.0),
                        child: Text(name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: '#69BC86'.ConvertHextoColor(),
                              fontSize: 16.0,
                            )),
                      ),
                      Text(formatTime(DateTime.now()),
                          style: TextStyle(
                            fontSize: 13.0,
                            color: '#9E9E9E'.ConvertHextoColor(),
                          )),
                    ],
                  ),
                )
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 10.0),
              child: Text(
                title,
                style: TextStyle(
                  color: ColorHex.comment.ConvertHextoColor(),
                  // overflow: TextOverflow.ellipsis
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _buildItemImageFile(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 10.0),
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                IconButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    icon: const Icon(
                                      Icons.keyboard_backspace_rounded,
                                      color: Colors.black,
                                    )),
                                HeroMode(
                                  enabled: false,
                                  child: Hero(
                                      child: Column(
                                        children: [
                                          Image.file(
                                            File(imageFileList![index].path),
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
                            flex: 4,
                            child: Image.file(
                              File(imageFileList![index].path),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                  maxHeight:
                                      MediaQuery.of(context).size.height * 0.09,
                                  maxWidth: 100),
                              child: Text(
                                '${File(imageFileList![index].path).toString().split('/').last}',
                                style: const TextStyle(fontSize: 8.0),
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
          );
        },
      ),
    );
  }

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
            padding: const EdgeInsets.symmetric(horizontal: 15.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _offsetPopup(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: TextFormField(
                    onTap: () {
                      isHiddenItem = true;
                    },
                    onChanged: (text) {
                      setState(() {
                        edittingAnswer.text;
                      });
                    },
                    controller: edittingAnswer,
                    maxLines: 3,
                    minLines: 1,
                    decoration: const InputDecoration(
                      hintText: 'Write a reply...',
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
                padding: const EdgeInsets.only(left: 15.0, bottom: 3.0),
                child: Text(
                  'Tệp đính kèm ${imageFileList!.length + _files.length}',
                ),
              ),
        _image.isEmpty
            ? Visibility(visible: visibility, child: SizedBox())
            : SizedBox(
                height: MediaQuery.of(context).size.height * 0.16,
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
            : Container(
                padding: EdgeInsets.only(left: 15.0),
                height: MediaQuery.of(context).size.height * 0.12,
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
              padding: EdgeInsets.only(right: 25.0),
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

  dropdownCallback(String? selectedValue) {
    setState(() {
      dropdownValue = selectedValue!.toString();
    });
  }

  _offsetPopup() => DropdownButtonHideUnderline(
        child: DropdownButton2(
          iconEnabledColor: Colors.blue,
          itemPadding: EdgeInsets.symmetric(horizontal: 10.0),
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
          //r  buttonWidth: MediaQuery.of(context).size.width * 0.3,
          itemHeight: 30,
        ),
      );

  _showBottomSheetChallenger() {
    return showModalBottomSheet(
        backgroundColor: Colors.grey[300],
        context: context,
        builder: (BuildContext context) {
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Expanded(
                  flex: 1,
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width - 80.0,
                    child: TextFormField(
                      decoration: InputDecoration(
                          hintText: 'Search by the employee in charge',
                          suffixIcon: const Icon(Icons.search),
                          border: InputBorder.none,
                          focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25.0)),
                          enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25.0))),
                    ),
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: ListView.builder(
                      itemCount: 14,
                      shrinkWrap: true,
                      itemBuilder: (context, index) => Card(
                            child: ListTile(
                                title: const Text('ABC'),
                                onTap: () {},
                                subtitle: const Text('DEF'),
                                leading: const Icon(Icons.heart_broken)),
                          )),
                ),
                Expanded(
                    flex: 1,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                            onPressed: () {}, child: const Text('Giải Quyết')),
                        TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text('Hủy Bỏ'))
                      ],
                    ))
              ],
            ),
          );
        });
  }
}
