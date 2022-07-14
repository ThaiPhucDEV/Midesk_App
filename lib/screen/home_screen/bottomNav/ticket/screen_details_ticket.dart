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
import 'package:open_file/open_file.dart';

import 'package:path/path.dart' as p;
import 'item_ticket/item_content_detai.dart';
import 'item_ticket/item_ticket.dart';
import 'screen_macro.dart';
import 'screen_seemore.dart';

class DetailTicketScreen extends StatefulWidget {
  DetailTicketScreen({Key? key, required this.itemTicket}) : super(key: key);

  Ticket itemTicket;
  @override
  State<DetailTicketScreen> createState() => _DetailTicketScreenState();
}

class _DetailTicketScreenState extends State<DetailTicketScreen> {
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

  bool isHiddenReply = false;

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

  buildAppbar(BuildContext contextt) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: GestureDetector(
            child: Container(
              padding: const EdgeInsets.only(left: 10.0),
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.all(5.0),
                child: Icon(
                  Icons.keyboard_backspace_rounded,
                  color: Colors.black,
                ),
              ),
            ),
            onTap: () {
              Navigator.pop(contextt);
            },
          ),
        ),
        Expanded(
          flex: 5,
          child: Text(
            '${widget.itemTicket.id}',
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: Colors.black),
          ),
        ),
        Expanded(
            flex: 1,
            child: IconButton(
                onPressed: () {},
                icon:
                    const Icon(Icons.more_vert_rounded, color: Colors.black))),
        Expanded(
          flex: 1,
          child: IconButton(
              alignment: Alignment.centerLeft,
              onPressed: () {
                Navigator.pop(context);
              },
              icon: SvgPicture.asset(
                'assets/icon/send_icon.svg',
                height: 20.0,
                width: 20.0,
              )),
        )
      ],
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

  @override
  void initState() {
    super.initState();
    _files = widget.itemTicket.files!;
    imageFileList = widget.itemTicket.list!;
    selectedRadioStatus = widget.itemTicket.status;
    selectedRadioPriority = widget.itemTicket.channel;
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
        buildAppbar(context),
        Expanded(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                Container(
                  color: '#F2F2F2'.ConvertHextoColor(),
                  child: Column(children: [
                    const Divider(
                      thickness: 1,
                    ),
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
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 5.0),
                                    child: Text('${widget.itemTicket.createby}',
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
                            onTap: _showBottomSheetStatus,
                            child: Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(15.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        child: const Text('Status'),
                                        width: 60.0,
                                        padding:
                                            const EdgeInsets.only(bottom: 5.0),
                                      ),
                                      ItemStatusDetail(
                                          selectedRadioStatus:
                                              selectedRadioStatus)
                                    ],
                                  ),
                                )
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: _showBottomSheetPriority,
                            child: Padding(
                              padding: const EdgeInsets.all(15.0),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        child: const Text('Priority'),
                                        width: 60.0,
                                        padding:
                                            const EdgeInsets.only(bottom: 5.0),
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
                            onTap: _showBottomSheetAssignee,
                            child: Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(15.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        child: const Text('Chanel'),
                                        width: 60.0,
                                        padding:
                                            const EdgeInsets.only(bottom: 5.0),
                                      ),
                                      Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 6.0, vertical: 3.0),
                                          color: '#03A9F4'.ConvertHextoColor(),
                                          child: const Text(
                                            'Zalo',
                                            style:
                                                TextStyle(color: Colors.white),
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
                          onTap: _showBottomSheetAssignee,
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                    padding: EdgeInsets.only(bottom: 5.0),
                                    child: Text('Assignee')),
                                const Text('Đinh Tiến Phong',
                                    style: TextStyle(color: Colors.grey))
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding:
                              const EdgeInsets.only(right: 25.0, top: 15.0),
                          child: TextButton(
                            child: const Text(
                              'See more',
                              style:
                                  TextStyle(color: Colors.blue, fontSize: 13),
                            ),
                            onPressed: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => SeemoreScreen(
                                        itemTicket: ItemTicket(
                                            ticket: widget.itemTicket)),
                                  ));
                            },
                          ),
                        )
                      ],
                    ),
                  ]),
                ),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: InkWell(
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
                          borderRadius:
                              const BorderRadius.all(Radius.circular(17.0))),
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundImage: AssetImage(
                                    '${widget.itemTicket.requester_type.toString()}'),
                                backgroundColor: Colors.amber,
                              ),
                              Container(
                                padding: const EdgeInsets.only(left: 8.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 5.0),
                                      child:
                                          Text('${widget.itemTicket.createby}',
                                              style: TextStyle(
                                                color: '#69BC86'
                                                    .ConvertHextoColor(),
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
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              '${widget.itemTicket.getTicketsDetail![0].content}',
                              style: TextStyle(
                                color:
                                    ColorHex.borderMessage.ConvertHextoColor(),
                                // overflow: TextOverflow.ellipsis
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Visibility(
                  visible: !isVisible,
                  child: Stack(children: [
                    Container(
                        height: 3.0,
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: const Color.fromARGB(255, 168, 168, 168)),
                        )),
                    Container(
                      padding: const EdgeInsets.only(left: 10.0),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            isVisible = !isVisible;
                          });
                        },
                        child: CircleAvatar(
                          radius: 16.0,
                          backgroundColor:
                              ColorHex.borderMessage.ConvertHextoColor(),
                          child: const Text(
                            '5',
                            style:
                                TextStyle(fontSize: 13.0, color: Colors.black),
                          ),
                        ),
                      ),
                    )
                  ], alignment: AlignmentDirectional.centerStart),
                ),
                Visibility(
                  visible: isVisible,
                  child: Container(
                    padding: const EdgeInsets.all(12.0),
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
                                  status: null,
                                  category: null,
                                  assign_agent: null,
                                  assign_team: null,
                                  requester: null,
                                  groupid: null,
                                  createby: widget.itemTicket.createby,
                                  channel:
                                      '<div>Cuộc gọi nhỡ từ <b>02877770888</b></div><div>Queue <b>Queues Test Fím 8 (20001)</b></div><div>Queue <b>Queues Test Fím 8 (20001)</b></div><div>Thời gian đợi: <b>00:00:01</b>',
                                  requester_type: null,
                                  datecreate: null,
                                  is_delete: null,
                                  is_delete_date: null,
                                  is_delete_creby: null,
                                  getTicketsDetail: null),
                            ),
                            thickness: 8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Container(
                    decoration: BoxDecoration(
                        border: Border.all(
                          width: 0.3,
                          color: ColorHex.borderMessage.ConvertHextoColor(),
                        ),
                        borderRadius:
                            const BorderRadius.all(Radius.circular(17.0))),
                    padding: const EdgeInsets.all(15.0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.only(left: 8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Đặng Văn Chất',
                                      style: TextStyle(
                                        color: '#69BC86'.ConvertHextoColor(),
                                        fontSize: 16.0,
                                      )),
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
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            'Dịch vụ tốt , có những chi tiết nhỏ ko đáng kể , chất lượng dịch vụ doanh nghiệp 5 sao',
                            style: TextStyle(
                              color: ColorHex.borderMessage.ConvertHextoColor(),
                              // overflow: TextOverflow.ellipsis
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        _buildBottom(context),
      ],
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
      children: [
        Container(
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Style.Colors.textMain),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(15.0, 15.0, 15.0, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _offsetPopup(),
                TextFormField(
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
                    border: InputBorder.none,
                  ),
                ),
              ],
            )),
        _image.isEmpty && _files.isEmpty
            ? const Text('')
            : Padding(
                padding: const EdgeInsets.only(left: 5.0, bottom: 3.0),
                child: Text(
                  'Tệp đính kèm ${imageFileList!.length + _files.length}',
                ),
              ),
        _image.isEmpty
            ? Visibility(visible: visibility, child: Container())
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
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            IconButton(
                onPressed: () {
                  getImageFromGallery(context);
                },
                icon: SvgPicture.asset(
                  'assets/icon/image-icon.svg',
                  width: 20.0,
                  height: 20.0,
                )),
            IconButton(
                onPressed: () {
                  getImageFromCamera(context);
                },
                icon: SvgPicture.asset(
                  'assets/icon/camera-icon.svg',
                  width: 20.0,
                  height: 20.0,
                )),
            IconButton(
                onPressed: () async {
                  getFile(context);
                },
                icon: SvgPicture.asset(
                  'assets/icon/file-icon.svg',
                  width: 20.0,
                  height: 20.0,
                )),
            IconButton(
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (BuildContext context) =>
                              const MacroScreen()));
                },
                icon: SvgPicture.asset(
                  'assets/icon/thunder-icon.svg',
                  width: 20.0,
                  height: 20.0,
                ))
          ],
        )
      ],
    );
  }

  dropdownCallback(String? selectedValue) {
    setState(() {
      dropdownValue = selectedValue!.toString();
    });
  }

  // _offsetPopup() => DropdownButton(
  //       items: items
  //           .map((e) => DropdownMenuItem(
  //                 child: Text(
  //                   e,
  //                   style: TextStyle(color: Colors.black),
  //                 ),
  //                 value: items,
  //               ))
  //           .toList(),
  //       onChanged: (_) {
  //         dropdownCallback;
  //       },
  //     );

  Widget _offsetPopup() => DropdownButtonHideUnderline(
        child: DropdownButton2(
          iconEnabledColor: Colors.blue,
          hint: const Text(
            'Public Reply',
            style: TextStyle(
              fontSize: 14,
              color: Colors.blue,
            ),
          ),
          items: items
              .map((item) => DropdownMenuItem<String>(
                    value: item,
                    child: Text(
                      item,
                      style: const TextStyle(
                        fontSize: 14,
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
          buttonWidth: 120,
          itemHeight: 30,
        ),
      );

  _showBottomSheetPriority() {
    return showModalBottomSheet(
        context: context,
        builder: (BuildContext context) {
          return SizedBox(
            height: MediaQuery.of(context).size.height * 0.4,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 8.0),
                  child: Text('Priority', style: TextStyle(fontSize: 22.0)),
                ),
                Column(
                  children: [
                    RadioListTile(
                      value: 1,
                      groupValue: selectedRadioPriority,
                      title: const Text('Low'),
                      onChanged: (vall) {
                        setSelectedRadioPriority(vall!);
                      },
                    ),
                    RadioListTile(
                      value: 2,
                      groupValue: selectedRadioPriority,
                      title: const Text('Normal'),
                      onChanged: (vall) {
                        setSelectedRadioPriority(vall!);
                      },
                    ),
                    RadioListTile(
                      value: 3,
                      groupValue: selectedRadioPriority,
                      title: const Text('High'),
                      onChanged: (vall) {
                        setSelectedRadioPriority(vall!);
                      },
                    ),
                    RadioListTile(
                      value: 4,
                      groupValue: selectedRadioPriority,
                      title: const Text('Urgent'),
                      onChanged: (vall) {
                        setSelectedRadioPriority(vall!);
                      },
                    ),
                  ],
                ),
              ],
            ),
          );
        });
  }

  _showBottomSheetAssignee() {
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

  _showBottomSheetStatus() {
    return showModalBottomSheet(
        context: context,
        builder: (BuildContext context) {
          return SizedBox(
            height: MediaQuery.of(context).size.height * 0.35,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 8.0),
                  child: Text(
                    'Status',
                    style: TextStyle(fontSize: 22.0),
                  ),
                ),
                RadioListTile(
                  value: 'New',
                  groupValue: selectedRadioStatus,
                  title: const Text('New'),
                  onChanged: (vall) {
                    setSelectedRadioTitle(vall!);
                  },
                ),
                RadioListTile(
                  value: 'Open',
                  groupValue: selectedRadioStatus,
                  title: const Text('Open'),
                  onChanged: (vall) {
                    setSelectedRadioTitle(vall!);
                  },
                ),
                RadioListTile(
                  value: 'Pending',
                  groupValue: selectedRadioStatus,
                  title: const Text('Pending'),
                  onChanged: (vall) {
                    setSelectedRadioTitle(vall!);
                  },
                ),
                RadioListTile(
                  value: 'Done',
                  groupValue: selectedRadioStatus,
                  title: const Text('Done'),
                  onChanged: (vall) {
                    setSelectedRadioTitle(vall!);
                  },
                ),
              ],
            ),
          );
        });
  }
}
