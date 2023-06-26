import 'dart:io';
import 'package:dio/dio.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/network/rest_api.dart';
import '../../../../bloc/chat_bloc/page/chat_page_cubit.dart';
import '../../../../libs/src_action_sheets/bottom_sheet_action.dart';
import '../../../../libs/src_action_sheets/bottom_sheet_alert.dart';
import 'package:flutter/cupertino.dart';
import '../../../../libs/src_action_sheets/cancel_action.dart';
import '../../../../model/chat/ChatMessage.dart';
import '../../../../model/chat/QuickChat.dart';
import '../../../../model/chat/Typing.dart';

import 'package:path/path.dart' as p;

// ignore: must_be_immutable
class ChatTextInput extends StatefulWidget {
  ChatTextInput(
      {Key? key,
      required this.chats,
      this.quickChat,
      required this.onChatSubmitted})
      : super(key: key);
  ChatMessage chats;
  QuickChat? quickChat;
  final Function(String? value) onChatSubmitted;
  @override
  _InputMessage createState() => _InputMessage();
}

class _InputMessage extends State<ChatTextInput> {
  static late List<XFile> _image = [];
  late final List<File> _files = [];
  final ImagePicker imagePicker = ImagePicker();
  var uri = '';
  bool showEmoji = false;
  TextEditingController textController = TextEditingController();
  FocusNode focusNode = FocusNode();
  Icon _emojiIcon = const Icon(
    // ignore: deprecated_member_use
    FontAwesomeIcons.smileWink,
    color: Colors.grey,
    size: 20,
  );
  var result;
  late ChatPageCubit cubit;
  final _status = [
    "New",
    "Open",
    "Pending",
    "Solved",
  ];
  final List<Color> _colorStatus = [
    kNewStatus,
    kOpenStatus,
    kPendingStatus,
    kSolvedStatus
  ];
  final _dbStatus = ValueNotifier<String>('');

  @override
  void initState() {
    super.initState();
    focusNode.addListener(
      () {
        if (focusNode.hasFocus) {
          setState(() {
            showEmoji = false;
            _emojiIcon = const Icon(
              FontAwesomeIcons.smileWink,
              color: Colors.grey,
              size: 20,
            );
          });
        }
      },
    );
  }

  static Future<List<dynamic>> convertFile(List<XFile> xFile) async {
    var pathFile;
    List<String> data = [];
    xFile.forEach((element) {
      pathFile = element.path;
      data.add(pathFile);
    });
    var dataRes = fileUpload(data);
    return dataRes;
  }

  static Future<List<dynamic>> fileUpload(List<String> filepath) async {
    List uploadList = [];
    var formData = FormData();
    for (var file in filepath) {
      formData.files.addAll([
        MapEntry("file[]", await MultipartFile.fromFile(file)),
      ]);
    }
    final res = await DioHttpProvider()
        .dioPostRequestUploadServer('upload', body: formData);
    print('==**** OBJECT **** ==');
    print(res['data']);
    return res['data'] ?? [];
  }

  sendMessage() async {
    var message = textController.text;

    //if (message.isEmpty) return;
    textController.text = '';
    focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatPageCubit, ChatsPageState>(
      builder: (context, state) {
        if (state.status == Status.success) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.only(
                  left: 10.0,
                ),
                child: state.typing == false
                    ? null
                    : Stack(
                        children: [
                          const TypingIndicator(showIndicator: true),
                          Positioned(
                            top: 30.0,
                            left: 15.0,
                            child: Text(
                              '${state.fullname} is typing...',
                              style: const TextStyle(
                                  fontSize: 9.0,
                                  color: Colors.green,
                                  fontStyle: FontStyle.italic),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
                child: WillPopScope(
                  onWillPop: () {
                    if (showEmoji) {
                      setState(() {
                        showEmoji = false;
                      });
                    } else {
                      Navigator.pop(context);
                    }
                    return Future.value(false);
                  },
                  child: Column(
                    children: [
                      _image.isEmpty && _files.isEmpty
                          ? const SizedBox()
                          : const Padding(
                              padding: EdgeInsets.only(left: 5.0, bottom: 3.0),
                              child: SizedBox()),
                      _image.isEmpty
                          ? const SizedBox()
                          : Container(
                              padding: const EdgeInsets.all(8.0),
                              color: Colors.white,
                              child: SizedBox(
                                height: 120.0,
                                child: GridView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: state.imageList.length,
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 1,
                                  ),
                                  itemBuilder:
                                      (BuildContext contexts, int index) {
                                    return HeroMode(
                                      enabled: false,
                                      child: Hero(
                                        tag: 'photo',
                                        child: InkWell(
                                          onTap: () {
                                            Navigator.push(context,
                                                CupertinoPageRoute(
                                              builder: (context) {
                                                return Scaffold(
                                                  body: SafeArea(
                                                    child:
                                                        SingleChildScrollView(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          IconButton(
                                                              onPressed: () {
                                                                Navigator.pop(
                                                                    context);
                                                              },
                                                              icon: const Icon(
                                                                Icons
                                                                    .keyboard_backspace_rounded,
                                                                color: Colors
                                                                    .black,
                                                              )),
                                                          HeroMode(
                                                            enabled: false,
                                                            child: Hero(
                                                                tag: 'photo',
                                                                child: Column(
                                                                  children: [
                                                                    Image.file(
                                                                      File(state
                                                                          .imageList![
                                                                              index]
                                                                          .path),
                                                                      fit: BoxFit
                                                                          .contain,
                                                                    ),
                                                                  ],
                                                                )),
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
                                                        File(state
                                                            .imageList![index]
                                                            .path),
                                                        height: 80.0,
                                                        width: 80.0,
                                                      ),
                                                    ),
                                                    Expanded(
                                                      flex: 1,
                                                      child: ConstrainedBox(
                                                        constraints:
                                                            const BoxConstraints(
                                                                maxWidth: 100),
                                                        child: Text(
                                                          File(state
                                                                  .imageList![
                                                                      index]
                                                                  .path)
                                                              .toString()
                                                              .split('/')
                                                              .last,
                                                          style:
                                                              const TextStyle(
                                                                  fontSize:
                                                                      9.0),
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
                                                    removeImages(
                                                        contexts, index);
                                                  },
                                                  child: const Icon(
                                                    Icons.remove_circle,
                                                    color: Colors.red,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        height: 80,
                        color: Colors.white,
                        child: Row(
                          children: <Widget>[
                            SizedBox(
                              width: 15.0,
                            ),
                            Expanded(
                              child: TextField(
                                decoration: InputDecoration(
                                  hintText: 'Send a message..',
                                  border: InputBorder.none,
                                  // prefixIcon: InkWell(
                                  //   child: Image.asset(
                                  //     'assets/images/attachment_4.png',
                                  //     width: 25.0,
                                  //     height: 25.0,
                                  //     color: kGreyTextColor,
                                  //   ),
                                  //   onTap: () {
                                  //     showModal();
                                  //   },
                                  // ),

                                  // ignore: prefer_const_constructors
                                  suffixIcon: IconButton(
                                    icon: _emojiIcon,
                                    onPressed: () {
                                      FocusScope.of(context).unfocus();
                                      focusNode.canRequestFocus = false;
                                      setState(() {
                                        showEmoji = !showEmoji;
                                        _emojiIcon = const Icon(
                                            FontAwesomeIcons.keyboard);
                                      });
                                    },
                                  ),
                                ),
                                keyboardType: TextInputType.text,
                                textInputAction: TextInputAction.send,
                                autofocus: false,
                                controller: textController,
                                onSubmitted: (s) {
                                  // sendMessage();
                                },
                                onChanged: (text) {
                                  // cubit.onTextChanged(text);
                                },
                                textCapitalization:
                                    TextCapitalization.sentences,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.send),
                              iconSize: 25,
                              color: Theme.of(context).primaryColor,
                              onPressed: () {
                                // socket?.sendMessage(widget.chats, textController.text);
                                if (textController.text.isNotEmpty) {
                                  widget.onChatSubmitted(
                                      textController.text); //k gui dc
                                }
                                if (textController.text.isNotEmpty)
                                  widget.onChatSubmitted(textController.text);

                                textController.text = '';
                                focusNode.requestFocus();
                              },
                            ),
                          ],
                        ),
                      ),
                      showEmoji ? showEmojiPicker() : const SizedBox(),
                    ],
                  ),
                ),
              ),
            ],
          );
        }
        return const CircularProgressIndicator();
      },
    );
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  final ButtonStyle raisedButtonStyle = ElevatedButton.styleFrom(
    onPrimary: Colors.black87,
    primary: const Color.fromARGB(255, 11, 147, 115),
    minimumSize: const Size(88, 36),
    padding: const EdgeInsets.symmetric(horizontal: 16),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(2)),
    ),
  );
  void showModal() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(12.0),
          height: 250,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text(
              'Select option',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(
              height: 10.0,
            ),
            itemBottomsheet(
                onData: () {
                  getImagePicker();
                },
                title: 'Select Image',
                url: 'assets/images/gallery_4.png'),
            itemBottomsheet(
                onData: () {
                  getImageFromCamera();
                },
                title: 'Take a photo',
                url: 'assets/images/camera_4.png'),
            itemBottomsheet(
                onData: () {
                  getFile();
                },
                title: 'Select File',
                url: 'assets/images/attachment_4.png'),
          ]),
        );
      },
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(14.0), topRight: Radius.circular(14.0)),
      ),
      backgroundColor: Colors.white,
    );
  }

  Future getFile() async {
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

      // _cubit.loadingFile(files);
    }
  }

  Future getImageFromCamera() async {
    try {
      XFile? image = await ImagePicker().pickImage(source: ImageSource.camera);
      // _cubit.loadingImageCamera(imagePatch: image!);
    } on PlatformException catch (e) {
      print('object error');
    }
  }

  Widget itemBottomsheet(
      {required Function onData, required String title, required String url}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
      child: GestureDetector(
        onTap: () {
          onData();
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8.0),
              decoration: const BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.all(Radius.circular(24.0))),
              child: Image.asset(
                url,
                height: 30.0,
                width: 30.0,
              ),
            ),
            const SizedBox(
              width: 12.0,
            ),
            Text(title)
          ],
        ),
      ),
    );
  }

  // void showModal2() {
  //   showAdaptiveActionSheet(
  //     context: this.context,
  //     bottomSheetColor: Colors.white,
  //     title: const Text(
  //       'Select options',
  //       textAlign: TextAlign.center,
  //       style: TextStyle(fontSize: 16.0, color: Colors.black),
  //     ),
  //     androidBorderRadius: 30,
  //     actions: <BottomSheetAction>[
  //       BottomSheetAction(
  //           leading: const Icon(Icons.add),
  //           title: const Center(
  //             child: Text(
  //               'Select image from gallery',
  //               style: TextStyle(color: Colors.black),
  //             ),
  //           ),
  //           onPressed: (context) {
  //             getImagePicker();
  //           }),
  //       BottomSheetAction(
  //           title: const Center(
  //             child: Text('Recording', style: TextStyle(color: Colors.black)),
  //           ),
  //           onPressed: (context) {}),
  //       BottomSheetAction(
  //           title: const Center(
  //             child: Text(
  //               'Instant Messages',
  //               style: TextStyle(color: Colors.black),
  //             ),
  //           ),
  //           onPressed: (context) {
  //             showDialog(
  //                 context: context,
  //                 builder: (BuildContext context) {
  //                   return AlertDialog(
  //                     title: const Text('Country List'),
  //                     content: setupAlertDialoadContainer(),
  //                   );
  //                 });
  //           }),
  //     ],
  //     cancelAction: CancelAction(
  //         title: const Text(
  //             'Cancel')), // onPressed parameter is optional by default will dismiss the ActionSheet
  //   );
  // }

  Widget setupAlertDialoadContainer() {
    return SizedBox(
      height: 300.0, // Change as per your requirement
      width: 300.0, // Change as per your requirement
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: 5,
        itemBuilder: (BuildContext context, int index) {
          return const ListTile(
            title: Text('Gujarat, India'),
          );
        },
      ),
    );
  }

  Widget showEmojiPicker() {
    return SizedBox(
      height: 250,
      child: EmojiPicker(
        onEmojiSelected: (category, emoji) {
          textController.text = textController.text + emoji.emoji;
        },
        onBackspacePressed: () {},
        config: const Config(
            columns: 7,
            verticalSpacing: 0,
            horizontalSpacing: 0,
            initCategory: Category.SMILEYS,
            bgColor: Color(0xFFF2F2F2),
            indicatorColor: Colors.blue,
            iconColor: Colors.grey,
            iconColorSelected: Colors.blue,
            //progressIndicatorColor: Colors.blue,
            showRecentsTab: true,
            recentsLimit: 28,
            noRecents: Text("No Recents",
                style: TextStyle(fontSize: 20, color: Colors.black26)),
            tabIndicatorAnimDuration: kTabScrollDuration,
            categoryIcons: CategoryIcons(),
            buttonMode: ButtonMode.MATERIAL),
      ),
    );
  }

  void onTabMenu(int? value) {
    switch (value) {
      case 0:
        getImagePicker();
        break;
      case 1:
        print(value);
        break;
      case 2:
        print(value);
        break;
      case 3:
        print(value);
        break;
      case 4:
        print(value);
        break;
    }
  }

  void getImagePicker() async {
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
    cubit.loadingFile(dataImage);
    // ignore: use_build_context_synchronously
  }

  removeImages(BuildContext context, int index) async {
    if (_image.isNotEmpty) {
      _image.removeAt(index);
      setState(() {
        _image;
      });
    }
  }

  removeAllImages() async {
    if (_image.isNotEmpty) {
      _image.clear();
      setState(() {
        _image;
      });
    }
  }
}
