import 'dart:io';

import 'package:dio/dio.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:midesk/service/service_location.dart';
import 'package:open_file_plus/open_file_plus.dart';
import 'package:path/path.dart' as p;

import '../../../../accessories/size/scale_size.dart';
import '../../../../bloc/chat_bloc/page/chat_page_cubit.dart';
import '../../../../components/text_customize.dart';
import '../../../../model/chat/ChatMessage.dart';
import '../../../../model/chat/QuickChat.dart';
import '../../../../utils/funtion_common.dart';

// ignore: must_be_immutable
class ChatTextInput extends StatefulWidget {
  ChatTextInput({Key? key, required this.chats, this.quickChat, required this.onChatSubmitted, required this.idChat})
      : super(key: key);
  ChatMessage chats;
  QuickChat? quickChat;
  int idChat;
  final Function(String value) onChatSubmitted;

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
      size: 20);
  var result;
  late ChatPageCubit cubit;
  var chatBackup = ChatMessage();
  final scrollController = ScrollController();
  @override
  void initState() {
    super.initState();
    cubit = BlocProvider.of<ChatPageCubit>(context);
    chatBackup = widget.chats;
    focusNode.addListener(() {
      if (focusNode.hasFocus) {
        setState(() {
          showEmoji = false;
          _emojiIcon = const Icon(FontAwesomeIcons.smileWink, color: Colors.grey, size: 20);
        });
      }
    });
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
    final res = await locator<DioHttpProvider>().dioPostRequestUploadServer('upload', body: formData);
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
    return BlocBuilder<ChatPageCubit, ChatsPageState>(builder: (context, state) {
      // if (state.status == Status.success) {
      return Stack(children: [
        Column(children: [
          // state.imageList.isEmpty
          //     ? const Text('ss')
          //     : const Padding(padding: EdgeInsets.only(left: 5.0, bottom: 3.0), child: SizedBox()),
          state.imageList.isEmpty
              ? const SizedBox()
              : Container(
                  padding: const EdgeInsets.all(8.0),
                  color: Colors.white,
                  child: SizedBox(
                      height: 120.0,
                      child: GridView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: state.imageList.length,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 1,
                          ),
                          itemBuilder: (BuildContext contexts, int index) {
                            //OpenFile.open("/sdcard/example.txt");
                            var item = state.imageList[index].path;
                            return HeroMode(
                                enabled: false,
                                child: Hero(
                                    tag: 'photo',
                                    child: InkWell(
                                        onTap: () {
                                          if (item.split('/').last.contains('png') || item.split('/').last.contains('jpg')) {
                                            Navigator.push(context, CupertinoPageRoute(builder: (context) {
                                              return Scaffold(
                                                  backgroundColor: Colors.black,
                                                  appBar: AppBar(
                                                    title: Text(item.split('/').last),
                                                  ),
                                                  body: SafeArea(
                                                      child: SingleChildScrollView(
                                                          child: HeroMode(
                                                              enabled: false,
                                                              child: Hero(
                                                                  tag: 'photo',
                                                                  child: Column(children: [
                                                                    Image.file(File(item), fit: BoxFit.contain)
                                                                  ]))))));
                                            }));
                                          } else {
                                            OpenFile.open(item);
                                          }
                                        },
                                        child: Stack(children: [
                                          Container(
                                              decoration:
                                                  item.split('/').last.contains('png') || item.split('/').last.contains('jpg')
                                                      ? null
                                                      : BoxDecoration(
                                                          border: Border.all(color: kBlackColor.withOpacity(0.3)),
                                                          borderRadius: BorderRadius.circular(12.0)),
                                              alignment: Alignment.center,
                                              padding: const EdgeInsets.only(right: 5.0),
                                              child: Column(children: [
                                                Expanded(
                                                  flex: 4,
                                                  child:
                                                      item.split('/').last.contains('png') || item.split('/').last.contains('jpg')
                                                          ? Container(
                                                              decoration: BoxDecoration(
                                                                  borderRadius: const BorderRadius.all(Radius.circular(15.0)),
                                                                  image: DecorationImage(
                                                                      fit: BoxFit.cover,
                                                                      image: FileImage(
                                                                        File(state.imageList[index].path),
                                                                      ))),
                                                            )
                                                          : FunctionCommon().iconFile(item.split('/').last.split('.').last, ""),
                                                ),
                                                Expanded(
                                                    flex: 1,
                                                    child: ConstrainedBox(
                                                        constraints: const BoxConstraints(maxWidth: 100),
                                                        child: Text(
                                                          File(state.imageList[index].path).toString().split('/').last,
                                                          style: const TextStyle(fontSize: 9.0),
                                                        )))
                                              ])),
                                          Positioned(
                                              width: 20.0,
                                              right: 4.0,
                                              child: GestureDetector(
                                                  onTap: () {
                                                    cubit.removeImages(index);
                                                  },
                                                  child: const Icon(
                                                    Icons.remove_circle,
                                                    color: Colors.red,
                                                  )))
                                        ]))));
                          }))),
          if (chatBackup.tags.isNotEmpty)
            SizedBox(
              height: 40,
              width: SizeExtension.maxWidth * 0.9,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.zero,
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    // direction: Axis.horizontal,
                    children: chatBackup.tags.map((e) {
                      return Container(
                        padding: EdgeInsets.only(right: 5.0),
                        height: 25.0,
                        child: InputChip(
                          padding: EdgeInsets.only(bottom: 7.0),
                          onDeleted: () {
                            for (var item in state.tags) {
                              if (item.name.contains(e.name)) {
                                var data = chatBackup.tags.toList();
                                data.remove(e);
                                setState(() {
                                  chatBackup.tags = data;
                                });
                              }
                            }
                            cubit.addRemoveTagToChat(idTag: e.idTag, idChat: widget.idChat, remove: true);
                            // Navigator.of(context).pop();
                          },
                          deleteIconColor: kWhiteColor,
                          backgroundColor: e.color.HexToColor(),
                          label: Container(
                              alignment: Alignment.center,
                              child: Text(e.name, style: const TextStyle(fontSize: 12.0, color: Colors.white))),
                        ),
                      );
                    }).toList()),
              ),
            ),
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              color: Colors.white,
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: <Widget>[
                // const SizedBox(width: 15.0),
                Flexible(
                    child: TextField(
                        onTap: () {
                          cubit.changeStateNewMess(false);
                        },
                        maxLines: 6,
                        minLines: 1,
                        decoration: InputDecoration(
                          hintText: translation(context).sendAMessage,
                          border: InputBorder.none,
                          prefixIcon: InkWell(
                              child:
                                  Image.asset('assets/images/attachment_4.png', width: 25.0, height: 25.0, color: kGreyTextColor),
                              onTap: () {
                                showModal(state);
                              }),

                          // ignore: prefer_const_constructors
                          // suffixIcon: IconButton(
                          //   icon: _emojiIcon,
                          //   onPressed: () {
                          //     FocusScope.of(context).unfocus();
                          //     focusNode.canRequestFocus = false;
                          //     setState(() {
                          //       showEmoji = !showEmoji;
                          //       _emojiIcon = const Icon(
                          //           FontAwesomeIcons.keyboard);
                          //     });
                          //   },
                          // ),
                        ),
                        keyboardType: TextInputType.text,
                        textInputAction: TextInputAction.send,
                        autofocus: false,
                        controller: textController,
                        onSubmitted: (value) {
                          if (textController.text.isNotEmpty || state.imageList.isNotEmpty) {
                            widget.onChatSubmitted(textController.text);
                            textController.text = '';
                          }
                        },
                        onChanged: (text) {
                          cubit.changeContent(text);
                        },
                        textCapitalization: TextCapitalization.sentences)),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(
                      icon: Icon(FontAwesomeIcons.tags, color: Colors.grey[400], size: 20.0),
                      onPressed: () {
                        FocusScope.of(context).unfocus();
                        showDialog(
                            context: context,
                            builder: (context) {
                              return Center(
                                child: SizedBox(
                                    height: 350,
                                    width: SizeExtension.maxWidth * 0.9,
                                    child: Material(
                                        color: kF4F4F4,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
                                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                                          Padding(
                                              padding: const EdgeInsets.only(top: 20.0, bottom: 15.0),
                                              child: Text('${translation(context).add}\tTag',
                                                  style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold))),
                                          Expanded(
                                              child: ListView(
                                                  children: state.tags
                                                      .map((item) => InkWell(
                                                          onTap: () {
                                                            //add tag
                                                            print(item.name);
                                                            var data = chatBackup.tags.toList();
                                                            if (!data.any((element) => element.name == item.name)) {
                                                              data.insert(0, item);
                                                              setState(() {
                                                                chatBackup.tags = data;
                                                              });
                                                              cubit.addRemoveTagToChat(idTag: item.idTag, idChat: widget.idChat);
                                                              Navigator.of(context).pop();
                                                            } else {
                                                              Navigator.of(context).pop();
                                                              cubit.eventAddTagFail();
                                                            }
                                                          },
                                                          child: Container(
                                                              color: Colors.white,
                                                              margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
                                                              padding: const EdgeInsets.all(10.0),
                                                              child: Row(
                                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                  children: [
                                                                    Text(item.name.toString()),
                                                                    Container(
                                                                        color: item.color.HexToColor(), height: 20.0, width: 20.0)
                                                                  ]))))
                                                      .toList())),
                                          Align(
                                            alignment: Alignment.centerRight,
                                            child: Padding(
                                              padding: const EdgeInsets.only(right: 12.0),
                                              child: TextButton(
                                                child: Text(translation(context).cancel),
                                                onPressed: () {
                                                  Navigator.pop(context);
                                                },
                                              ),
                                            ),
                                          )
                                        ]))),
                              );
                            });
                      }),
                  IconButton(
                      icon: _emojiIcon,
                      onPressed: () {
                        FocusScope.of(context).unfocus();
                        focusNode.canRequestFocus = false;
                        setState(() {
                          showEmoji = !showEmoji;
                          _emojiIcon = Icon((!showEmoji) ? FontAwesomeIcons.smileWink : FontAwesomeIcons.keyboard);
                        });
                      }),
                  IconButton(
                      icon: const Icon(Icons.send),
                      iconSize: 25,
                      color: Theme.of(context).primaryColor,
                      onPressed: () {
                        // //socket?.sendMessage(widget.chats, textController.text);
                        // if (textController.text.isNotEmpty || state.imageList.isNotEmpty) {
                        //   widget.onChatSubmitted(textController.text);
                        // }

                        if (textController.text.isNotEmpty || state.imageList.isNotEmpty) {
                          widget.onChatSubmitted(textController.text);
                          textController.text = '';
                        }
                        focusNode.requestFocus();
                      })
                ])
              ])),
          showEmoji ? showEmojiPicker() : const SizedBox()
        ])
      ]);
    }
        // return const CircularProgressIndicator();
        // },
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

  void showModal(ChatsPageState state) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return BlocProvider.value(
          value: cubit,
          // create: (context) => SubjectBloc(),
          child: Container(
            padding: const EdgeInsets.all(12.0),
            height: 250,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text(
                'Select option',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(
                height: 10.0,
              ),
              itemBottomsheet(
                  onData: () {
                    getImagePicker(state).whenComplete(() {
                      Navigator.pop(context);
                    });
                  },
                  title: 'Select Image',
                  url: 'assets/images/gallery_4.png'),
              // itemBottomsheet(
              //     onData: () {
              //       Navigator.pop(context);
              //       return ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('comming soon')));
              //       // getImageFromCamera();
              //     },
              //     title: 'Take a photo',
              //     url: 'assets/images/camera_4.png'),
              itemBottomsheet(
                  onData: () {
                    getFile().whenComplete(() {
                      Navigator.pop(context);
                    });
                  },
                  title: 'Select File',
                  url: 'assets/images/attachment_4.png'),
            ]),
          ),
        );
      },
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(topLeft: Radius.circular(14.0), topRight: Radius.circular(14.0)),
      ),
      backgroundColor: Colors.white,
    );
  }

  Future getFile() async {
    FilePickerResult? rs = await FilePicker.platform
        .pickFiles(allowMultiple: true, type: FileType.custom, allowedExtensions: ['docx', 'pdf', 'xlsx', 'pptx', 'ppt']);

    var path = rs.toString();
    final extension = p.extension(path);
    print('extension $extension');
    if (rs != null) {
      List<File> files = rs.paths.map((path) => File(path!)).toList();
      cubit.loadingFile(files);
    }
  }

  Future getImageFromCamera() async {
    try {
      var image = await ImagePicker().pickImage(source: ImageSource.camera);
      List<File> data = [];
      data.add(File(image!.path));
      for (var filePath in data) {
        final bytes = (await filePath.readAsBytes()).lengthInBytes;
        final kb = bytes / 1024;
        final mb = kb / 1024;
        if (mb > 1) {
          print('dont send , $mb >1.0MB');
          cubit.loadingFileFail();
        } else {
          cubit.loadingFile(data);
        }
      }
    } on PlatformException catch (e) {
      print('object error');
    }
  }

  Widget itemBottomsheet({required Function onData, required String title, required String url}) {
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
              decoration: BoxDecoration(color: kThemeApp.withOpacity(0.7), borderRadius: BorderRadius.all(Radius.circular(24.0))),
              child: Image.asset(
                url,
                height: 30.0,
                width: 30.0,
              ),
            ),
            const SizedBox(width: 12.0),
            Text(
              title,
              style: TextStyle(fontWeight: FontWeight.bold),
            )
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
          cubit.changeContent(textController.text);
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
            //showRecentsTab: true,
            recentsLimit: 28,
            noRecents: Text("No Recents", style: TextStyle(fontSize: 20, color: Colors.black26)),
            tabIndicatorAnimDuration: kTabScrollDuration,
            categoryIcons: CategoryIcons(),
            buttonMode: ButtonMode.MATERIAL),
      ),
    );
  }

  void onTabMenu(int? value) {
    switch (value) {
      case 0:
        // getImagePicker(state);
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

  Future<void> getImagePicker(ChatsPageState state) async {
    List<File> dataImage1 = [];
    List<File> dataImage2 = [];
    final ImagePicker _picker = ImagePicker();
    List<XFile>? images = await ImagePicker.platform.getMultiImage(
      maxHeight: 800,
      maxWidth: 800,
      imageQuality: 90,
      // source: ImageSource.gallery
    );
    // List<XFile> images = await _picker.pickMultiImage();
    // List<File>? dataImage = await ImagePicker.platform.getMultiImage(
    //   maxHeight: 800,
    //   maxWidth: 800,
    //   imageQuality: 70,
    //   // source: ImageSource.gallery
    // );
    images?.forEach((image) {
      dataImage2?.add(File(image.path));
    });
    print('images11 $images');
    if (images!.isNotEmpty) {
      for (var filePath in images) {
        final bytes = (await filePath.readAsBytes()).lengthInBytes;
        final kb = bytes / 1024;
        final mb = kb / 1024;
        if (mb > 1) {
          print('dont send , $mb >1.0MB');
          cubit.loadingFileFail();
        } else {
          dataImage1.add(File(filePath.path));
          print('can send , $mb  ');
        }
      }
      cubit.loadingFile(dataImage1);
    }

    // ignore: use_build_context_synchronously
  }
}
