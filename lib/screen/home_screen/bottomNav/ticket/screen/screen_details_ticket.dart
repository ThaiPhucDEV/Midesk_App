import 'dart:io';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:html_unescape/html_unescape.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:midesk/accessories/style/themes.dart' as Style;
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/bloc/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/bloc/tickets_bloc.dart/cubit/tickets_cubit.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/model/home/ticket/ticket2/ticket_model.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_comment.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_merge.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_priority.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_status_detail.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/parsetime.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as p;
import 'package:shimmer/shimmer.dart';
import '../item_ticket/item_imagemore.dart';
import 'screen_Webview.dart';
import 'screen_edit_ticket.dart';
import 'screen_macro.dart';
import 'screen_seemore.dart';

class DetailTicketScreen extends StatefulWidget {
  DetailTicketScreen({Key? key, this.indexx, required this.id})
      : super(key: key);

  int? indexx;
  String id;

  @override
  State<DetailTicketScreen> createState() => _DetailTicketScreenState();
}

class _DetailTicketScreenState extends State<DetailTicketScreen> {
  late TicketDetailCubit _cubit;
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
  // var datas = Ticket.fakeData;
  List<String> itemsRequester = [
    'Người yêu cầu',
  ];
  List<String> itemsName = [
    'Trương Thị Thu Thảo Thảo Thảo',
    'La Thanh Hải',
    'Nguyễn Thành Nam'
  ];
  String? selectedValue;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: BlocBuilder<TicketDetailCubit, TicketDetailState>(
          builder: (context, state) {
        //  final states = TicketDetailLoaded().ticket;
        if (state is TicketDetailLoadError) {
          return Center(child: Text(state.mess));
        }
        if (state is TicketDetailLoading) {
          return Scaffold(
              //   color: Colors.white,
              body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(
                  color: Colors.grey,
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    'Loading...',
                  ),
                )
              ],
            ),
          ));
        }
        if (state is TicketDetailLoaded) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: '69BC86'.ConvertHextoColor(),
              automaticallyImplyLeading: false,
              title: _buildAppbar(context, state.ticket),
            ),
            key: key,
            body: SafeArea(child: _buildBody(context)),
          );
        }
        return Text('error load detail ticket');
      }),
    );
  }

  ScrollController _controller = ScrollController();
  @override
  void initState() {
    super.initState();
    _cubit = context.read<TicketDetailCubit>();
    _cubit.fetchTicket(id: widget.id.toString());
    index = widget.indexx;
  }

  _buildAppbar(BuildContext context, Data states) {
    return Container(
      color: '#69BC86'.ConvertHextoColor(),
      height: MediaQuery.of(context).size.height * 0.07,
      child: Row(
        key: UniqueKey(),
        children: [
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.only(left: 10.0),
              alignment: Alignment.centerLeft,
              child: IconButton(
                icon: const Icon(
                  Icons.keyboard_backspace_rounded,
                ),
                onPressed: () {
                  Navigator.pop(context);
                },
                color: Colors.black,
              ),
            ),
          )
          // : Expanded(
          //     flex: 2,
          //     child: Container(
          //       padding: const EdgeInsets.only(left: 10.0),
          //       alignment: Alignment.centerLeft,
          //       child: IconButton(
          //         icon: const Icon(
          //           Icons.keyboard_backspace_rounded,
          //         ),
          //         onPressed: () {
          //           Navigator.pop(context);
          //         },
          //         color: Colors.black,
          //       ),
          //     ),
          //   ),
          ,
          Expanded(
            flex: 5,
            child: Center(
              child: Text(
                '#${states.id}',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    fontSize: textIdHeader),
              ),
            ),
          ),
          Expanded(
              child: Stack(
            children: [
              IconButton(
                icon: SvgPicture.asset(
                  'assets/icon/share-icon.svg',
                  color: Colors.black,
                  height: 15.0,
                  width: 15.0,
                ),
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
                            ? Text('1',
                                style: TextStyle(fontSize: textMiniSmall))
                            : Text('3',
                                style: TextStyle(fontSize: textMiniSmall)))),
              ),
            ],
          )),
          Expanded(flex: 1, child: _popupMenu(context, states)),
          Expanded(
            flex: 1,
            child: IconButton(
                alignment: Alignment.centerLeft,
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: SvgPicture.asset(
                  color: Colors.black,
                  'assets/icon/send_icon.svg',
                  height: 17.0,
                  width: 17.0,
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
                borderRadius: const BorderRadius.all(Radius.circular(15.0)),
                color: '#F4F4F4'.ConvertHextoColor(),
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

  _buildConTicket(String status, String id, String minutes, String title,
      String action, String nameAssignee, String color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Container(
        decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(10.0)),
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
                style: const TextStyle(),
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
                    style: const TextStyle(),
                    child: Text(action,
                        style: TextStyle(
                            color: ColorHex.subtitle.ConvertHextoColor())),
                  ),
                ),
                DefaultTextStyle(
                  style: const TextStyle(),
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
                                onTap: () {
                                  Navigator.pop(context);
                                },
                                child: Icon(
                                  Icons.keyboard_backspace_rounded,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text('Merge ticket #123',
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
                                margin: EdgeInsets.symmetric(vertical: 5.0),
                                decoration: BoxDecoration(
                                    border: Border.all(
                                        color: Colors.black, width: 1.0)),
                                child: DropdownButtonHideUnderline(
                                    child: DropdownButton2(
                                  hint: Padding(
                                    padding: EdgeInsets.only(left: 10.0),
                                    child: Text(
                                      'Người yêu cầu',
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
                                  buttonHeight: 25.0,
                                  itemHeight: 35.0,
                                )),
                              ),
                              Expanded(
                                child: Container(
                                  margin: EdgeInsets.only(
                                      bottom: 5.0, top: 5.0, left: 10.0),
                                  decoration: BoxDecoration(
                                      border: Border.all(
                                          color: Colors.black, width: 1.0)),
                                  child: DropdownButtonHideUnderline(
                                      child: DropdownButton2(
                                    hint: Container(
                                      width: MediaQuery.of(context).size.width *
                                          0.35,
                                      padding: EdgeInsets.only(left: 10.0),
                                      child: Text(
                                        'Nguyễn Thị Thu Thảo Thảo Thảo',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12.0,
                                          color: Theme.of(context).hintColor,
                                        ),
                                      ),
                                    ),
                                    items: itemsName
                                        .map(
                                            (itemm) => DropdownMenuItem<String>(
                                                  value: itemm,
                                                  child: Container(
                                                    width:
                                                        MediaQuery.of(context)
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
                                    buttonHeight: 25.0,
                                    itemHeight: 45.0,
                                  )),
                                ),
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
                              Checkbox(
                                side: BorderSide(color: Colors.grey),
                                checkColor: Colors.grey,
                                value: true,
                                activeColor: Colors.white,
                                onChanged: (_) {},
                              ),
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
                              Checkbox(
                                side: BorderSide(color: Colors.grey),
                                checkColor: Colors.grey,
                                value: false,
                                activeColor: Colors.white,
                                onChanged: (_) {},
                              ),
                              Text('Lấy tất cả sự kiện của phiếu',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                  )),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.37,
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            itemBuilder: (context, index) {
                              return ItemMerge();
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
        'Parent-child relationship ticket',
        style: TextStyle(
          color: Colors.black,
          decoration: TextDecoration.none,
          fontWeight: FontWeight.bold,
          fontSize: textLarge,
        ),
      ),
      Divider(
        color: Colors.black,
        thickness: 1.0,
      ),
      Padding(
        padding: EdgeInsets.only(bottom: 8.0, top: 5.0),
        child: index != null && index! % 3 == 0
            ? Text(
                'Parent ticket',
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

  _popupMenu(BuildContext context, Data states) {
    return PopupMenuButton<int>(
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 1,
          onTap: () {
            Future(
              () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => ScreenEditTicket(
                          ticket: states,
                        )),
              ),
            );
          },
          child: const Text(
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
          child: const Text(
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
        const PopupMenuItem(
          value: 2,
          child: Text(
            "Link",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
          ),
        ),
        if (widget.indexx != null && widget.indexx! % 3 != 0)
          PopupMenuItem(
            value: 2,
            child: Text(
              "Parent-child",
              style:
                  TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
            ),
          )
      ],
      icon: Icon(
        Icons.more_vert_rounded,
        color: Colors.black,
      ),
      offset: const Offset(40, 50.0),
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

  // Future getImageFromCamera(BuildContext context) async {
  //   try {
  //     final XFile? image =
  //         await ImagePicker().pickImage(source: ImageSource.camera);
  //     if (imageFileList != null) {
  //       imageFileList!.add(image!);
  //       setState(() {
  //         _image = imageFileList!;
  //       });
  //     }
  //   } on PlatformException catch (e) {
  //     print('object error');
  //   }
  // }

  formatTime(DateTime? time) {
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

  //var db = Ticket.fakeData[0];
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
    return RefreshIndicator(
      onRefresh: () async {
        BlocProvider.of<TicketDetailCubit>(context)
            .fetchTicket(id: widget.id.toString(), refresh: true);
      },
      child: BlocConsumer<TicketDetailCubit, TicketDetailState>(
          listener: (context, state) {
        // if (state is TicketDetailLoading) {
        //   ScaffoldMessenger.of(context)
        //       .showSnackBar(SnackBar(content: Text('abc')));
        // }
        // print(state.error);
      }, builder: (context, state) {
        //  final states = TicketDetailLoaded().ticket;
        if (state is TicketDetailLoadError) {
          return Center(child: Text(state.mess));
        }
        if (state is TicketDetailLoading) {
          return Center(
            child: CircularProgressIndicator(
              color: Colors.grey,
            ),
          );
        }
        if (state is TicketDetailLoaded) {
          return Column(
            children: [
              // _buildAppbar(context, state.ticket),
              _buildLine(),
              _buildContent(context, state.ticket),
              _buildBottom(context),
            ],
          );
        }
        return Text('error load detail ticket');
      }),
    );
  }

  _buildLine() {
    return Container(
        decoration: BoxDecoration(
      border: Border.all(color: const Color.fromARGB(255, 223, 223, 223)),
    ));
  }

  _buildContent(BuildContext context, Data states) {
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
                        '${states.title}',
                        style: TextStyle(
                            fontWeight: FontWeight.w500, fontSize: textLarge),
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
                                child: Text(
                                    '${states.requesterInfo?.fullname ?? 'Null Name'}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: '#69BC86'.ConvertHextoColor(),
                                      fontSize: textMedium,
                                    )),
                              ),
                              Text(formatTime(DateTime.now()),
                                  style: TextStyle(
                                    fontSize: textTime,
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
                                    child: Text(
                                      'Status',
                                      style: TextStyle(fontSize: textSmall),
                                    ),
                                    width: 60.0,
                                    padding: const EdgeInsets.only(bottom: 5.0),
                                  ),
                                  ItemStatusDetail(
                                      selectedRadioStatus:
                                          states.status.toString())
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
                                    child: Text(
                                      'Priority',
                                      style: TextStyle(fontSize: textSmall),
                                    ),
                                    width: 60.0,
                                    padding: const EdgeInsets.only(bottom: 5.0),
                                  ),
                                  //Text(states.priority.toString()),
                                  ItemPriority(
                                      selectedRadioPriority:
                                          states.priority?.toString() ?? "-"),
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
                                    child: Text(
                                      'Chanel',
                                      style: TextStyle(fontSize: textSmall),
                                    ),
                                    width: 60.0,
                                    padding: const EdgeInsets.only(bottom: 5.0),
                                  ),
                                  Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10.0, vertical: 3.0),
                                      color: '#03A9F4'.ConvertHextoColor(),
                                      child: Text(
                                        '${states.channel}',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontSize: textSmall),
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
                            Padding(
                                padding: EdgeInsets.only(bottom: 5.0),
                                child: Text(
                                  'Assignee',
                                  style: TextStyle(fontSize: textSmall),
                                )),
                            Text('${states.getTicketAssign?.fullname ?? '-'}',
                                style: TextStyle(
                                    color: Colors.grey, fontSize: textSmall))
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 20.0, top: 15.0),
                      child: TextButton(
                        child: Text(
                          'See more',
                          style: TextStyle(
                              color: Colors.blue, fontSize: textSeemore),
                        ),
                        onPressed: () {
                          Navigator.push(context,
                              MaterialPageRoute(builder: (context) {
                            return BlocProvider.value(
                                value: BlocProvider.of<TicketsCubit>(context),
                                child: SeemoreScreen(ticket: states));
                          }));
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
                padding: const EdgeInsets.only(
                    left: 22.0, right: 22.0, top: 22.0, bottom: 0.0),
                child: ItemComment(
                    states: states,
                    image: states.getTicketsDetail?.first.getTicketCreator !=
                            null
                        ? states.getTicketsDetail?.first.getTicketCreator?.path
                        : "",
                    name: states
                            .getTicketsDetail!.first.getTicketCreator?.fullname
                            .toString() ??
                        "Unknown",
                    title: states.getTicketsDetail?.first.content.toString()),
              ),
            ),
            states.getTicketsDetail!.length > 2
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
                              backgroundColor: '#D9D9D9'.ConvertHextoColor(),
                              child: Text(
                                '${states.getTicketsDetail!.length - 2}',
                                style: TextStyle(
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
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    return Container(
                      padding:
                          EdgeInsets.only(top: 10.0, left: 10.0, right: 10.0),
                      child: ItemComment(
                        states: states,
                        name: states.getTicketsDetail![index].getTicketCreator
                                ?.fullname
                                .toString() ??
                            "Unknown",
                        title:
                            states.getTicketsDetail![index].content.toString(),
                        image:
                            states.getTicketsDetail![index].getTicketCreator !=
                                    null
                                ? states.getTicketsDetail![index]
                                    .getTicketCreator?.path
                                    .toString()
                                : "",
                      ),
                    );
                  },
                  itemCount: states.getTicketsDetail!.length,
                ),
              ),
            ),
            Visibility(
              visible: !isVisible,
              child: Padding(
                padding: const EdgeInsets.only(
                    left: 22.0, right: 22.0, bottom: 10.0),
                child: states.getTicketsDetail!.length == 1
                    ? Container()
                    : ItemComment(
                        states: states,
                        image: states.getTicketsDetail?.last.getTicketCreator !=
                                null
                            ? states
                                .getTicketsDetail?.last.getTicketCreator?.path
                                .toString()
                            : "",
                        name: states.getTicketsDetail?.last.getTicketCreator
                                ?.fullname
                                .toString() ??
                            "Unknown",
                        title: states.getTicketsDetail?.last.content.toString(),
                      ),
              ),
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
                  child: Image.network(image),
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
                        child: Text(name.toString(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: '#69BC86'.ConvertHextoColor(),
                              fontSize: textMedium,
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
              // child: buildDetailHTML(context, title)),
              child: Builder(
                builder: (context) => HtmlWidget(onTapImage: (p0) {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => ImageMore(
                              src:
                                  'https://static.kinhtedothi.vn/w960/images/upload/2022/07/28/gia-tieu-hom-nay-28-7.jpg')));
                }, onTapUrl: (p0) {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => ScreenWebView(
                                url: p0,
                              )));
                  return true;
                }, title.toString() // factoryBuilder: () => MyWidgetFactory(),
                    ),
              ),
            )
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

  _buildBottom(BuildContext context) {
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
                    decoration: InputDecoration(
                      hintText: 'Write a reply...',
                      hintStyle: TextStyle(
                          fontSize: texthintSubject,
                          fontStyle: FontStyle.italic),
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
            ? Visibility(visible: visibility, child: const SizedBox())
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
                padding: const EdgeInsets.only(left: 15.0),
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
                          //  getImageFromCamera(context);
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

  dropdownCallback(String? selectedValue) {
    setState(() {
      dropdownValue = selectedValue!.toString();
    });
  }

  _offsetPopup() => DropdownButtonHideUnderline(
        child: DropdownButton2(
          iconEnabledColor: Colors.blue,
          itemPadding: const EdgeInsets.symmetric(horizontal: 10.0),
          hint: const Text(
            'Public Reply',
            style: TextStyle(
              fontSize: 12.0,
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
}
