import 'dart:math';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/appdata/HexColor.dart';
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/Ticket_screen.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_alert_dialog.dart';
import 'package:path/path.dart' as p;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:midesk/accessories/style/themes.dart' as Style;
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen_macro.dart';
import 'dart:io';
import 'package:open_file/open_file.dart';

import 'item_ticket/item_priority.dart';
import 'item_ticket/item_status_created.dart';
import 'screen_seemore.dart';

class NewTicketScreen extends StatefulWidget {
  const NewTicketScreen({Key? key}) : super(key: key);

  @override
  State<NewTicketScreen> createState() => _NewTicketScreenState();
}

class _NewTicketScreenState extends State<NewTicketScreen> {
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
  var result;
  final dataFake = Ticket.fakeData;
  var data = Ticket.fakeData;
  final List<String> items = [
    'Public Reply',
    'Internal Note',
  ];
  var req = 'Requester';
  String? selectedValue;
  var dataAssignee = Ticket.fakeDataAssignee;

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

  bool visibility = true;
  final _random = Random();
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    selectedRadioStatus = '-';
    visibility = true;
    //edittingName.text = 'Name';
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

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        //_buildBottom(context),
        body: SafeArea(
          child: Column(children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.07,
              child: Row(
                children: [
                  Container(
                      padding: EdgeInsets.only(left: 10.0),
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.all(5.0),
                        child: IconButton(
                          icon: Icon(Icons.keyboard_backspace_rounded),
                          onPressed: () {
                            Navigator.maybePop(context);
                          },
                        ),
                      )),
                  const Expanded(
                    child: Align(
                      //  alignment: Alignment.center,
                      child: Text(
                        'New Ticket',
                        style: TextStyle(
                            fontSize: 24.0, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  GestureDetector(
                    child: Container(
                      padding: const EdgeInsets.only(right: 10.0),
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
                                  status: selectedRadioStatus.toString(),
                                  category: 222,
                                  assign_agent: 123,
                                  assign_team: 321,
                                  requester: 11,
                                  groupid: 11,
                                  createby: hashCode.toString(),
                                  channel: selectedRadioPriority.toString(),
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
                        // ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        //     content: Text(
                        //         'Vui lòng kiểm tra lại trước khi tạo mới')));
                        return null;
                      }
                    },
                  )
                ],
              ),
            ),
            Container(
                decoration: BoxDecoration(
              border: Border.all(color: Color.fromARGB(255, 223, 223, 223)),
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
                        Padding(
                          padding: EdgeInsets.all(5.0),
                          child: TextFormField(
                              controller: edittingTitle,
                              validator: (value) {
                                if (value!.isEmpty) {
                                  return 'Please, enter title';
                                }
                                return null;
                              },
                              decoration: InputDecoration(
                                  hintText: 'Write a subject...',
                                  hintStyle: TextStyle(
                                    color:
                                        ColorHex.subtitle.ConvertHextoColor(),
                                  )),
                              style: TextStyle(
                                  color: Colors.black, fontSize: 15.0)),
                        ),
                        Padding(
                          padding: EdgeInsets.all(5.0),
                          child: InkWell(
                            onTap: () {
                              _buildActionRequest(
                                  context: context,
                                  data: dataFake,
                                  title: 'Requester',
                                  valuee: 'creatby');
                            },
                            child: Row(
                              children: [
                                CircleAvatar(
                                  minRadius: 03.0,
                                  backgroundColor: Colors.blue,
                                  child: Icon(
                                    Icons.add,
                                    color: Colors.white,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: req == 'Requester'
                                      ? Text('${req}',
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                              fontSize: 16.0,
                                              fontWeight: FontWeight.w500))
                                      : Text('${req}',
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                              color:
                                                  '#69BC86'.ConvertHextoColor(),
                                              fontSize: 16.0,
                                              fontWeight: FontWeight.w500)),
                                )
                              ],
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: _showBottomSheetStatus,
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(5.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.only(bottom: 8.0),
                                      child: Text('Status'),
                                    ),
                                    ItemStatusCreated(
                                        selectedRadioStatus:
                                            selectedRadioStatus),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: _showBottomSheetPriority,
                          child: Row(
                            children: [
                              Padding(
                                padding: EdgeInsets.all(5.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.only(bottom: 8.0),
                                      child: Text('Priority'),
                                    ),
                                    ItemPriority(
                                      selectedRadioPriority:
                                          selectedRadioPriority,
                                    )
                                  ],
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
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.only(bottom: 8.0),
                                      child: Text('Assignee'),
                                    ),
                                    Text('-')
                                  ],
                                ),
                              )
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: _showBottomSheetStatus,
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(5.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 8.0),
                                      child: Text('Category'),
                                    ),
                                    ItemStatusCreated(
                                        selectedRadioStatus:
                                            selectedRadioStatus),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: _showBottomSheetAssignee,
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(5.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.only(bottom: 8.0),
                                      child: Text('Tag'),
                                    ),
                                    Text('-')
                                  ],
                                ),
                              )
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: _showBottomSheetAssignee,
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(5.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.only(bottom: 8.0),
                                      child: Text('Lable'),
                                    ),
                                    Text('-')
                                  ],
                                ),
                              )
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: _showBottomSheetAssignee,
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(5.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: const [
                                    Padding(
                                      padding: EdgeInsets.only(bottom: 8.0),
                                      child: Text(
                                        '(Trường động)',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                    Text('-')
                                  ],
                                ),
                              )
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

  _buildActionRequest(
      {required BuildContext context,
      required String title,
      required List<Ticket> data,
      required String valuee}) {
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
              height: MediaQuery.of(context).size.height * 0.7,
              padding: EdgeInsets.all(20),
              child: DefaultTextStyle(
                  style: TextStyle(),
                  child: Column(
                    children: [
                      Center(
                        child: Text(
                          title.toString(),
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
                          padding: EdgeInsets.all(10.0),
                          child: TextFormField(
                            controller: edittingSearch,
                            decoration: InputDecoration(
                                hintText: 'Search',
                                suffixIcon: IconButton(
                                  icon: Icon(Icons.search),
                                  onPressed: () {},
                                )),
                          ),
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          itemBuilder: (context, index) => Card(
                            child: ListTile(
                              onTap: () {
                                // Navigator.popUntil(context,
                                //     ModalRoute.withName("/NewTicketScreen"));
                                Navigator.pop(context);
                                setState(() {
                                  req = data[index].values;
                                });
                              },
                              title: Text(
                                data[index].values.toString(),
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
                                'employee@mitek.com',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          itemCount: data.length,
                          shrinkWrap: true,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                              onPressed: () {},
                              child: Row(
                                children: [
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
                              child: Text(
                                'Take me',
                                style: TextStyle(color: Colors.blue),
                              ))
                        ],
                      )
                    ],
                  )),
            ),
          );
        });
  }

  // _buildActionRequest(
  //     {required BuildContext context,
  //     required String title,
  //     required List<Ticket> data,
  //     required String valuee}) {
  //   return showGeneralDialog(
  //       context: context,
  //       barrierDismissible: true,
  //       barrierLabel:
  //           MaterialLocalizations.of(context).modalBarrierDismissLabel,
  //       barrierColor: Colors.black45,
  //       transitionDuration: const Duration(milliseconds: 200),
  //       pageBuilder: (BuildContext buildContext, Animation animation,
  //           Animation secondaryAnimation) {
  //         return Center(
  //           child: Container(
  //             decoration: BoxDecoration(
  //               borderRadius: BorderRadius.all(Radius.circular(15.0)),
  //               color: '#F4F4F4'.ConvertHextoColor(),
  //             ),
  //             width: MediaQuery.of(context).size.width - 40,
  //             height: MediaQuery.of(context).size.height * 0.7,
  //             padding: EdgeInsets.all(20),
  //             child: DefaultTextStyle(
  //                 style: TextStyle(),
  //                 child: Column(
  //                   children: [
  //                     Center(
  //                       child: Text(
  //                         title.toString(),
  //                         style: TextStyle(
  //                             color: Colors.black,
  //                             fontSize: 18.0,
  //                             fontWeight: FontWeight.bold),
  //                       ),
  //                     ),
  //                     Card(
  //                       elevation: 0,
  //                       color: '#F4F4F4'.ConvertHextoColor(),
  //                       child: Container(
  //                         padding: EdgeInsets.all(10.0),
  //                         child: TextFormField(
  //                           controller: edittingSearch,
  //                           decoration: InputDecoration(
  //                               hintText: 'Search',
  //                               suffixIcon: IconButton(
  //                                 icon: Icon(Icons.search),
  //                                 onPressed: () {},
  //                               )),
  //                         ),
  //                       ),
  //                     ),
  //                     Expanded(
  //                       child: ListView.builder(
  //                         itemBuilder: (context, index) => Card(
  //                           child: ListTile(
  //                             onTap: () {
  //                               // Navigator.popUntil(context,
  //                               //     ModalRoute.withName("/NewTicketScreen"));
  //                               Navigator.pop(context);
  //                               setState(() {
  //                                 req = data[index].values;
  //                               });
  //                             },
  //                             title: Text(
  //                               data[index].values.toString(),
  //                               style: TextStyle(
  //                                 color: '#69BC86'.ConvertHextoColor(),
  //                                 fontSize: 16.0,
  //                               ),
  //                               maxLines: 2,
  //                               overflow: TextOverflow.ellipsis,
  //                             ),
  //                             leading: CircleAvatar(
  //                               backgroundColor: Colors.primaries[_random
  //                                       .nextInt(Colors.primaries.length)]
  //                                   [_random.nextInt(9) * 100],
  //                             ),
  //                             subtitle: Text(
  //                               'employee@mitek.com',
  //                               maxLines: 2,
  //                               overflow: TextOverflow.ellipsis,
  //                             ),
  //                           ),
  //                         ),
  //                         itemCount: data.length,
  //                         shrinkWrap: true,
  //                       ),
  //                     ),
  //                     Row(
  //                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                       children: [
  //                         TextButton(
  //                             onPressed: () {},
  //                             child: Row(
  //                               children: [
  //                                 CircleAvatar(
  //                                   backgroundColor: Colors.blue,
  //                                   radius: 10.0,
  //                                   child: Icon(Icons.add, size: 14.0),
  //                                 ),
  //                                 Padding(
  //                                   child: Text('Add new'),
  //                                   padding: EdgeInsets.only(left: 5.0),
  //                                 )
  //                               ],
  //                             )),
  //                         TextButton(
  //                             onPressed: () {},
  //                             child: Text(
  //                               'Take me',
  //                               style: TextStyle(color: Colors.blue),
  //                             ))
  //                       ],
  //                     )
  //                   ],
  //                 )),
  //           ),
  //         );
  //       });
  // }

  _buildActionAssignee(BuildContext context) {
    return showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Color.fromARGB(96, 255, 255, 255),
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
              height: MediaQuery.of(context).size.height * 0.7,
              padding: EdgeInsets.all(20),
              child: DefaultTextStyle(
                  style: TextStyle(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Center(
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
                          padding: EdgeInsets.all(10.0),
                          child: TextFormField(
                            controller: edittingSearch,
                            decoration: InputDecoration(
                                hintText: 'Search',
                                suffixIcon: IconButton(
                                  icon: Icon(Icons.search),
                                  onPressed: () {},
                                )),
                          ),
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          itemBuilder: (context, index) => Card(
                            child: ListTile(
                              onTap: () {
                                _buildActionRequest(
                                    context: context,
                                    data: dataFake,
                                    title: 'Assignee',
                                    valuee: 'createby');
                                // Future.delayed(Duration.zero, () {
                                //   Navigator.of(context).push(
                                //       MaterialPageRoute(builder: (context) {
                                //     return alert(context);
                                //   }));
                                // });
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
                              leading:
                                  CircleAvatar(backgroundColor: Colors.amber),
                              subtitle: Text(
                                dataAssignee[index].title.toString(),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          itemCount: dataAssignee.length,
                          shrinkWrap: true,
                        ),
                      ),
                      TextButton(
                          onPressed: () {},
                          child: Text(
                            'Take me',
                            style: TextStyle(color: Colors.blue),
                          ))
                    ],
                  )),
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

  buildIconSend() {
    if (edittingAnswer.text.isEmpty) {
      return true;
    }
    return false;
  }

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
                      value: 'Low',
                      groupValue: selectedRadioPriority,
                      title: const Text('Low'),
                      onChanged: (vall) {
                        setSelectedRadioPriority(vall!);
                      },
                    ),
                    RadioListTile(
                      value: 'Normal',
                      groupValue: selectedRadioPriority,
                      title: const Text('Normal'),
                      onChanged: (vall) {
                        setSelectedRadioPriority(vall!);
                      },
                    ),
                    RadioListTile(
                      value: 'High',
                      groupValue: selectedRadioPriority,
                      title: const Text('High'),
                      onChanged: (vall) {
                        setSelectedRadioPriority(vall!);
                      },
                    ),
                    RadioListTile(
                      value: 'Urgent',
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

  _offsetPopup() => DropdownButtonHideUnderline(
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
          buttonWidth: MediaQuery.of(context).size.width * 0.3,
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
                      hintText: 'Write the answer',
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
            ? SizedBox()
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
                                            BoxConstraints(maxWidth: 100),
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
                  child: buildListAssignee(context),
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

  Widget buildListAssignee(BuildContext context) {
    return ListView.builder(
        itemCount: 14,
        shrinkWrap: true,
        itemBuilder: (context, index) => Card(
              child: ListTile(
                  title: Text('Nguyễn Thanh Nhàn'),
                  onTap: () {},
                  subtitle: Text('1 thành viên'),
                  leading: Icon(Icons.people_alt_outlined)),
            ));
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
