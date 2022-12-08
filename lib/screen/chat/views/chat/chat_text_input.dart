import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'package:image_picker/image_picker.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/action/actionStatus.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/model/chat/SendMenuItem.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:midesk/respository/chat_respository.dart';
import 'package:midesk/service/socket/socket_service.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../../../../libs/src_action_sheets/bottom_sheet_action.dart';
import '../../../../libs/src_action_sheets/bottom_sheet_alert.dart';
import 'package:flutter/cupertino.dart';
import '../../../../libs/src_action_sheets/cancel_action.dart';
import '../../../../model/chat/ChatMessage.dart';
import 'package:http_parser/http_parser.dart';
import '../../../../model/chat/QuickChat.dart';

// ignore: must_be_immutable
class ChatTextInput extends StatefulWidget {
  ChatTextInput({Key? key, required this.chats, this.quickChat})
      : super(key: key);
  ChatMessage chats;
  QuickChat? quickChat;

  @override
  _InputMessage createState() => _InputMessage();
}

class _InputMessage extends State<ChatTextInput> {
  static late io.Socket _socket;
  static late List<XFile> _image = [];
  late final List<File> _files = [];
  List<XFile>? imageFileList = [];
  final ImagePicker imagePicker = ImagePicker();
  var uri = '';
  bool showEmoji = false;
  var textController = TextEditingController();
  FocusNode focusNode = FocusNode();

  Icon _emojiIcon = const Icon(
    // ignore: deprecated_member_use
    FontAwesomeIcons.smileWink,
    color: Colors.grey,
    size: 20,
  );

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

  final _dbStatus = ValueNotifier<String>('');

  @override
  void initState() {
    super.initState();
    connectAndListen(widget.chats);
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

  void connectAndListen(ChatMessage chats) {
    Map<String, dynamic>? userMap =
        jsonDecode(PreferenceUtils.getString("profile")!);
    var user = User.fromJson(userMap!);
    String? fullname = user.data_user.fullname;
    _socket = io.io(serverUrl, <String, dynamic>{
      "transports": ['websocket']
    });
    _socket.connect();

    _socket.on(
        'connect',
        (data) => {
              _socket.emit('room', {
                'room': "room" + '_' + chats.groupid.toString(),
                'fullname': fullname,
                'level': "amin",
                'accountid': 1999,
                'array_agent': "",
                'array_team': "",
                'exten': 888888
              }),
              print('connected')
            });

    _socket.on('disconnect', (data) => {print('disconnected')});
  }

  static void sendMessages(String message, ChatMessage chats) async {
    Map<String, dynamic>? userMap =
        jsonDecode(PreferenceUtils.getString("profile")!);
    var user = User.fromJson(userMap!);
    var _files;
    String? fullname = user.data_user.fullname;
    // _files = convertFile(_image);
    // print('==================================================');
    // print(_files);
    var params = {
      'channel': 'facebook',
      'group_id': chats.groupid,
      'message': '$message',
      'page_id': chats.id_page,
      'link_images': [
        {
          "urlImage":
              "https://api-dev2021.midesk.vn/storage/I6qwB24dtxgp8pDY5CyjiBC6UzHafO7svO0FTSyB.jpg"
        },
        {
          "urlImage":
              "https://api-dev2021.midesk.vn/storage/I6qwB24dtxgp8pDY5CyjiBC6UzHafO7svO0FTSyB.jpg"
        }
      ],
      'key_id': chats.id_key,
      'user_id': user.data_user.agent_id,
      'created_by': fullname
    };
    print("=============== sendMessage ===================");
    print(params);
    try {
      _socket.emit('SEND_MESSAGE_SOCIAL', params);
    } catch (e) {
      print("========================== ERROR =============================");
      print(e);
    }

    // _files = convertFile(_image);
    // print('===================================       ====================       ===============================');
    // print(_files);

    // Future.delayed(const Duration(milliseconds: 1000), () {
    //   var params = {
    //     'channel': 'facebook',
    //     'group_id': chats.groupid,
    //     'message': '$message',
    //     'page_id': chats.id_page,
    //     //'link_images': [{"url": 'url img'}]image,
    //     'key_id': chats.id_key,
    //     'user_id': user.data_user?.agent_id,
    //     'created_by': fullname
    //   };
    //   print("=============== sendMessage ===================");
    //   print(params);
    //   try {
    //     _socket.emit('SEND_MESSAGE_SOCIAL', params);
    //   } catch (e) {
    //     print("========================== ERROR =============================");
    //     print(e);
    //   }
    // });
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
    print(
        '===================================== **** OBJECT **** =====================================');
    print(res['data']);
    return res['data'] ?? [];
  }

  // =? list dynamic, list
  // => string [{url: "\imfasdf"}]

  @override
  Widget build(BuildContext context) {
    sendMessage() async {
      var message = textController.text;
      if (message.isEmpty) return;
      var _files;
      _files = await convertFile(_image);
      print('============================================================');
      print(_files.runtimeType);
      //sendMessages(message, widget.chats);
      textController.text = '';
      focusNode.requestFocus();
    }

    return WillPopScope(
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
                      itemCount: imageFileList!.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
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
                                                          File(imageFileList![
                                                                  index]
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
                                            constraints: const BoxConstraints(
                                                maxWidth: 100),
                                            child: Text(
                                              File(imageFileList![index].path)
                                                  .toString()
                                                  .split('/')
                                                  .last,
                                              style: const TextStyle(
                                                  fontSize: 9.0),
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
            height: 70,
            color: Colors.white,
            child: Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Send a message..',
                      border: InputBorder.none,
                      prefixIcon: IconButton(
                        icon: const Icon(Icons.add_circle),
                        iconSize: 25,
                        color: Theme.of(context).primaryColor,
                        onPressed: () {
                          showModal();
                        },
                      ),

                      // ignore: prefer_const_constructors
                      suffixIcon: IconButton(
                        icon: _emojiIcon,
                        onPressed: () {
                          FocusScope.of(context).unfocus();
                          focusNode.canRequestFocus = false;
                          setState(() {
                            showEmoji = !showEmoji;
                            _emojiIcon = const Icon(FontAwesomeIcons.keyboard);
                          });
                        },
                      ),
                    ),
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.send,
                    autofocus: false,
                    controller: textController,
                    onSubmitted: (s) => sendMessage(),
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  iconSize: 25,
                  color: Theme.of(context).primaryColor,
                  onPressed: () {
                    sendMessage();
                  },
                ),
              ],
            ),
          ),
          showEmoji ? showEmojiPicker() : Container(),
        ],
      ),
    );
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
    showAdaptiveActionSheet(
      context: this.context,
      bottomSheetColor: Colors.white,
      title: const Text(
        'Select options',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 16.0, color: Colors.black),
      ),
      androidBorderRadius: 30,
      actions: <BottomSheetAction>[
        BottomSheetAction(
            title: const Center(
                child: Text(
              'Select image from gallery',
              style: TextStyle(color: Colors.black),
            )),
            onPressed: (context) {
              getImagePicker(context);
            }),
        BottomSheetAction(
            title: const Center(
              child: Text('Recording', style: TextStyle(color: Colors.black)),
            ),
            onPressed: (context) {}),
        BottomSheetAction(
            title: const Center(
              child: Text(
                'Instant Messages',
                style: TextStyle(color: Colors.black),
              ),
            ),
            onPressed: (context) {
              showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: const Text('Country List'),
                      content: setupAlertDialoadContainer(),
                    );
                  });
            }),
      ],
      cancelAction: CancelAction(
          title: const Text(
              'Cancel')), // onPressed parameter is optional by default will dismiss the ActionSheet
    );
  }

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

  void onTabMenu(int? value, BuildContext context) {
    switch (value) {
      case 0:
        getImagePicker(context);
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

  void getImagePicker(BuildContext context) async {
    final List<XFile>? selectedImages = await imagePicker.pickMultiImage();
    if (selectedImages!.isEmpty) {
      setState(() {
        _image = [];
      });
    } else {
      imageFileList!.addAll(selectedImages);
    }

    setState(() {
      _image = imageFileList!;
    });
    Navigator.pop(context);
  }

  removeImages(BuildContext context, int index) async {
    if (_image.isNotEmpty) {
      _image.removeAt(index);
      setState(() {
        _image;
      });
    }
  }
}
