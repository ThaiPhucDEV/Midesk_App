import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'package:image_picker/image_picker.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/model/chat/SendMenuItem.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:midesk/service/socket/socket_service.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../../../../model/chat/ChatMessage.dart';
import 'package:http_parser/http_parser.dart';

// ignore: must_be_immutable
class ChatTextInput extends StatefulWidget {
  ChatTextInput({Key? key, required this.chats}) : super(key: key);
  ChatMessage chats;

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

  @override
  void initState() {
    super.initState();
    connectAndListen(widget.chats);
    focusNode.unfocus();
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

    var params = {
      'channel': 'facebook',
      'group_id': chats.groupid,
      'message': '$message',
      'page_id': chats.id_page,
      'link_images': [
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
    //     //'link_images': image,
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

  List<SendMenuItems> menuItems = [
    SendMenuItems(
        text: "Photos & Videos",
        icons: Icons.image,
        color: Colors.amber,
        value: 0),
    SendMenuItems(
        text: "Recording",
        icons: Icons.keyboard_voice,
        color: Colors.blue,
        value: 1),
    SendMenuItems(
        text: "Fast Reply",
        icons: Icons.music_note,
        color: Colors.orange,
        value: 2),
  ];

  @override
  Widget build(BuildContext context) {
    sendMessage() {
      var message = textController.text;
      if (message.isEmpty) return;
      sendMessages(message, widget.chats);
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
                                              '${File(imageFileList![index].path).toString().split('/').last}',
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
                    autofocus: true,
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

  void showModal() {
    showModalBottomSheet(
        context: this.context,
        builder: (context) {
          return Container(
            height: MediaQuery.of(context).size.height / 2,
            color: const Color(0xff737373),
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                    topRight: Radius.circular(20),
                    topLeft: Radius.circular(20)),
              ),
              child: Column(
                children: <Widget>[
                  const SizedBox(
                    height: 16,
                  ),
                  Center(
                    child: Container(
                      height: 4,
                      width: 50,
                      color: Colors.grey.shade200,
                    ),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  ListView.builder(
                    itemCount: menuItems.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemBuilder: (context, index) {
                      return Container(
                        padding: const EdgeInsets.only(top: 10, bottom: 10),
                        child: ListTile(
                          leading: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(30),
                                color: menuItems[index].color?.shade50,
                              ),
                              height: 50,
                              width: 50,
                              child: IconButton(
                                icon: Icon(
                                  menuItems[index].icons,
                                  size: 20,
                                  color: menuItems[index].color?.shade400,
                                ),
                                onPressed: () {
                                  onTabMenu(menuItems[index].value, context);
                                },
                              )),
                          title: Text(menuItems[index].text!),
                        ),
                      );
                    },
                  )
                ],
              ),
            ),
          );
        });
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
