import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:midesk/accessories/style/themes.dart' as Style;
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_pdf.dart';
import 'dart:io';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen_seemore.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';

class NewTicketScreen extends StatefulWidget {
  const NewTicketScreen({Key? key}) : super(key: key);

  @override
  State<NewTicketScreen> createState() => _NewTicketScreenState();
}

class _NewTicketScreenState extends State<NewTicketScreen> {
  TextEditingController textPro = TextEditingController();
  Object? selectedRadioStatus;
  Object? selectedRadioPriority;
  List<XFile>? _image;
  List<File>? _files;
  final ImagePicker imagePicker = ImagePicker();
  List<XFile>? imageFileList = [];
  // ImageProvider? provider;

  getImageFromGallery(BuildContext context) async {
    final List<XFile>? selectedImages = await imagePicker.pickMultiImage();
    if (selectedImages!.isNotEmpty) {
      imageFileList!.addAll(selectedImages);
    }
    print("Image List Length:" + imageFileList!.length.toString());
    setState(() {
      _image = imageFileList;
    });
  }

  getFile(BuildContext context) async {
    // FilePickerResult? result =
    //     await FilePicker.platform.pickFiles(allowMultiple: true);

    // if (result != null) {
    //   _files = result.paths.map((path) => File(path!)).toList();
    // } else {
    //   return;
    // }

    FilePickerResult? rs =
        await FilePicker.platform.pickFiles(allowMultiple: true);
    if (rs != null) {
      _files = rs.paths.map((path) => File(path!)).cast<File>().toList();
      //_files!.addAll(rs);
      print('length file ++++++++++${_files!.length}');
      // getFile(context);
      setState(() {
        _files;
      });
    } else {
      return;
    }
  }

  removeImages(BuildContext context, int index) async {
    if (_image!.isNotEmpty) {
      _image!.removeAt(index);
      setState(() {
        _image;
      });
    }
  }

  removeFile(BuildContext context, int index) async {
    if (_files!.isNotEmpty) {
      _files!.removeAt(index);
      setState(() {
        _files;
      });
    }
  }

  openFile(File file) {
    OpenFile.open(file.path);
  }

  //Future getImageFromGallery2(BuildContext context) async {
  // try {
  //     final image = await ImagePicker().pickImage(source: ImageSource.gallery);
  //     if (image == null) {
  //       return;
  //     } else {
  //       final imageTemporary = XFile(image.path);
  //       setState(() {});
  //     }
  //   } on PlatformException catch (e) {
  //     print('object error');
  //   }
  // }

  Future getImageFromCamera(BuildContext context) async {
    try {
      final XFile? image =
          await ImagePicker().pickImage(source: ImageSource.camera);
      if (imageFileList != null) {
        imageFileList!.add(image!);
        setState(() {
          _image = imageFileList;
        });
      }
    } on PlatformException catch (e) {
      print('object error');
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    selectedRadioStatus = 0;
    selectedRadioPriority = 0;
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
  Widget build(BuildContext context) {
    return Scaffold(
        //_buildBottom(context),
        body: SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height,
        child: Column(children: [
          SizedBox(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height * 0.06,
            child: Expanded(
              flex: 1,
              child: Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: IconButton(
                      onPressed: () {
                        Navigator.maybePop(context);
                      },
                      icon: Icon(Icons.keyboard_backspace_rounded),
                    ),
                  ),
                  const Expanded(
                    flex: 5,
                    child: Align(
                      alignment: Alignment.center,
                      child: Text(
                        'Created',
                        style: TextStyle(
                            fontSize: 24.0, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: IconButton(
                        padding: const EdgeInsets.all(10.0),
                        alignment: Alignment.centerRight,
                        onPressed: () {},
                        icon: SvgPicture.asset(
                          'assets/icon/send_icon.svg',
                          height: 20.0,
                          width: 20.0,
                        )),
                  )
                ],
              ),
            ),
          ),
          const Divider(
            thickness: 1,
          ),
          Expanded(
            flex: 10,
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.only(left: 10.0, right: 10.0),
                child: Column(
                  children: [
                    Row(
                      children: const [
                        Padding(
                          padding: EdgeInsets.all(5.0),
                          child: Text(
                            'Title',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        )
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.all(5.0),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.amber,
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'Customer',
                                  style: TextStyle(fontSize: 15.0),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 2.0),
                                  child: Text(
                                    'create date',
                                    style: TextStyle(fontSize: 13.0),
                                  ),
                                )
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(5.0),
                          child: Text('Propertices',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        TextButton(
                          child: const Text(
                            'See more',
                            style: TextStyle(color: Colors.blue, fontSize: 13),
                          ),
                          onPressed: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SeemoreScreen(),
                                ));
                          },
                        )
                      ],
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: _showBottomSheetStatus,
                          child: Padding(
                            padding: const EdgeInsets.all(5.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('Status'),
                                _itemStatus(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(5.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GestureDetector(
                                  onTap: _showBottomSheetAssignee,
                                  child: Text('Assignee')),
                              Text('Name')
                            ],
                          ),
                        )
                      ],
                    ),
                    Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(5.0),
                          child: GestureDetector(
                            onTap: _showBottomSheetPriority,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [Text('Priority'), _itemPriority()],
                            ),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),
          SizedBox(
            // height: MediaQuery.of(context).size.height * 0.17,
            child: _buildBottom(context),
          )
        ]),
      ),
    ));
  }

  Widget _itemStatus() {
    return Column(children: [
      if (selectedRadioStatus == 0) ...[
        Container(
          padding: const EdgeInsets.all(3.0),
          child: Text('Mới'),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.cyan,
          ),
        )
      ] else if (selectedRadioStatus == 1) ...[
        Container(
          child: Text('Mới'),
          padding: const EdgeInsets.all(3.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.cyan,
          ),
        )
      ] else if (selectedRadioStatus == 2) ...[
        Container(
          child: Text('Mở'),
          padding: const EdgeInsets.all(3.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.greenAccent,
          ),
        )
      ] else if (selectedRadioStatus == 3) ...[
        Container(
          child: Text('Chờ'),
          padding: const EdgeInsets.all(3.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.blueAccent,
          ),
        )
      ] else if (selectedRadioStatus == 4) ...[
        Container(
          child: Text('Xong'),
          padding: const EdgeInsets.all(3.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.pinkAccent,
          ),
        )
      ]
    ]);
  }

  Widget _itemPriority() {
    return Column(children: [
      if (selectedRadioPriority == 0) ...[
        Container(
          padding: const EdgeInsets.all(3.0),
          child: Text('Low'),
        )
      ] else if (selectedRadioPriority == 1) ...[
        Text('Low')
      ] else if (selectedRadioPriority == 2) ...[
        Text('Normal')
      ] else if (selectedRadioPriority == 3) ...[
        Text('Hight')
      ] else if (selectedRadioPriority == 4) ...[
        Text('Urgent')
      ]
    ]);
  }

  _showBottomSheetStatus() {
    return showModalBottomSheet(
        context: context,
        builder: (BuildContext context) {
          return SizedBox(
            height: MediaQuery.of(context).size.height * 0.35,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    'Status',
                    style: TextStyle(fontSize: 22.0),
                  ),
                ),
                RadioListTile(
                  value: 1,
                  groupValue: selectedRadioStatus,
                  title: Text('Mới'),
                  onChanged: (vall) {
                    setSelectedRadioTitle(vall!);
                  },
                ),
                RadioListTile(
                  value: 2,
                  groupValue: selectedRadioStatus,
                  title: Text('Mở'),
                  onChanged: (vall) {
                    setSelectedRadioTitle(vall!);
                  },
                ),
                RadioListTile(
                  value: 3,
                  groupValue: selectedRadioStatus,
                  title: Text('Chờ'),
                  onChanged: (vall) {
                    setSelectedRadioTitle(vall!);
                  },
                ),
                RadioListTile(
                  value: 4,
                  groupValue: selectedRadioStatus,
                  title: Text('Xong'),
                  onChanged: (vall) {
                    setSelectedRadioTitle(vall!);
                  },
                ),
              ],
            ),
          );
        });
  }

  _showBottomSheetPriority() {
    return showModalBottomSheet(
        context: context,
        builder: (BuildContext context) {
          return SizedBox(
            height: MediaQuery.of(context).size.height * 0.4,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text('Priority', style: TextStyle(fontSize: 22.0)),
                ),
                Column(
                  children: [
                    RadioListTile(
                      value: 1,
                      groupValue: selectedRadioPriority,
                      title: Text('Low'),
                      onChanged: (vall) {
                        setSelectedRadioPriority(vall!);
                      },
                    ),
                    RadioListTile(
                      value: 2,
                      groupValue: selectedRadioPriority,
                      title: Text('Normal'),
                      onChanged: (vall) {
                        setSelectedRadioPriority(vall!);
                      },
                    ),
                    RadioListTile(
                      value: 3,
                      groupValue: selectedRadioPriority,
                      title: Text('High'),
                      onChanged: (vall) {
                        setSelectedRadioPriority(vall!);
                      },
                    ),
                    RadioListTile(
                      value: 4,
                      groupValue: selectedRadioPriority,
                      title: Text('Urgent'),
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

  Widget _buildBottom(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Style.Colors.textMain),
              ),
            ),
            padding: const EdgeInsets.only(left: 5.0, top: 3.0),
            child: TextFormField(
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Write the answer',
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            )),
        _image == null || _image!.length == 0 && _files!.length == 0
            ? Text('')
            : Padding(
                padding: const EdgeInsets.only(left: 5.0, bottom: 3.0),
                child: Text(
                  'Tệp đính kèm ${imageFileList!.length + _files!.length}',
                ),
              ),
        _image == null
            ? Container()
            : SizedBox(
                height: 80.0,
                child: GridView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: imageFileList!.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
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
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        IconButton(
                                            onPressed: () {
                                              Navigator.pop(context);
                                            },
                                            icon: Icon(
                                              Icons.keyboard_backspace_rounded,
                                              color: Colors.black,
                                            )),
                                        HeroMode(
                                          enabled: false,
                                          child: Hero(
                                              child: Image.file(
                                                File(
                                                    imageFileList![index].path),
                                                fit: BoxFit.cover,
                                              ),
                                              tag: 'photo'),
                                        ),
                                      ],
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
                                  child: Icon(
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
        _files == null
            ? Container()
            : SizedBox(
                height: 80.0,
                child: GridView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _files!.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 1,
                  ),
                  itemBuilder: (BuildContext contexts, int index) {
                    // provider = FileImage(
                    //   File(_files![index].path),
                    // );
                    return Stack(
                      children: [
                        Center(
                          child: Column(
                            children: [
                              Expanded(
                                  flex: 5,
                                  child: InkWell(
                                      onTap: () {
                                        openFile(_files![index]);
                                      },
                                      child: itemPDF(
                                        files: _files![index],
                                      )
                                      //  Container(
                                      //   child: Image(image: provider!),
                                      //   color: Colors.blueAccent,
                                      // )
                                      )
                                  // .(
                                  //   File(_files[index].path),
                                  //   height: 80.0,
                                  //   width: 80.0,
                                  // ),
                                  ),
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
                            child: Icon(
                              Icons.remove_circle,
                              color: Colors.red,
                            ),
                          ),
                        )
                      ],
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
                onPressed: () {},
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
                                title: Text('ABC'),
                                subtitle: Text('DEF'),
                                leading: Icon(Icons.heart_broken)),
                          )),
                ),
                Expanded(
                    flex: 1,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(onPressed: () {}, child: Text('Giải Quyết')),
                        TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: Text('Hủy Bỏ'))
                      ],
                    ))
              ],
            ),
          );
        });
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
