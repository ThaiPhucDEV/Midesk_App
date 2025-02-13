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
import 'package:midesk/network/rest_api.dart';
import 'package:midesk/service/service_singleton.dart';
import 'package:midesk/utils/accessories/style/HexColor.dart';
import 'package:midesk/utils/download_service.dart';
import 'package:open_file_plus/open_file_plus.dart';
import 'package:path/path.dart' as p;

import '../../../../bloc/chat_bloc/page/chat_page_cubit.dart';
import '../../../../bloc/sip/cubit.dart';
import '../../../../lang/l10n/language_constant.dart';
import '../../../../model/chat/ChatMessage.dart';
import '../../../../model/chat/QuickChat.dart';
import '../../../../model/chat/TemplateMess.dart';
import '../../../../model/home/ticket/ticket/tags.dart';
import '../../../../utils/accessories/size/scale_size.dart';
import '../../../../utils/action/debounce.dart';
import '../../../../utils/components/snackCustom.dart';
import '../../../../utils/components/widgets/widget_emptydata.dart';
import '../../../../utils/funtion_common.dart';
import '../../../home_screen/bottomNav/ticket/item_ticket/item_imagemore.dart';

// ignore: must_be_immutable
class ChatTextInput extends StatefulWidget {
  ChatTextInput(
      {Key? key,
      required this.typeChat,
      required this.chats,
      required this.isBlockSendFB,
      this.quickChat,
      required this.onChatSubmitted,
      required this.idChat})
      : super(key: key);
  ChatMessage chats;
  QuickChat? quickChat;
  String typeChat;
  int idChat;
  bool isBlockSendFB;
  final Function(String value) onChatSubmitted;

  @override
  _InputMessage createState() => _InputMessage();
}

class _InputMessage extends State<ChatTextInput> {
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
  late ChatPageCubit cubit;
  var chatBackup = ChatMessage();
  final scrollController = ScrollController();
  Debouncer timer = Debouncer();
  @override
  void initState() {
    super.initState();
    cubit = BlocProvider.of<ChatPageCubit>(context);
    chatBackup = widget.chats;
    initTemp();
    focusNode.addListener(() {
      if (focusNode.hasFocus) {
        setState(() {
          showEmoji = false;
          _emojiIcon = const Icon(FontAwesomeIcons.smileWink,
              color: Colors.grey, size: 20);
        });
      }
    });
    controller.addListener(() {
      _scrollListener();
    });
  }

  void _scrollListener() {
    if (mounted) {
      if (controller.position.pixels == controller.position.maxScrollExtent) {
        int page = cubit.state.pageSampleMess + 1;
        cubit.getTemplateMessage(
            dataSearch: cubit.sampleMessSearch, page: page, loadMore: true);
        print('page loadmore sample message:: $page');
      }
    }
  }

  //
  // List<TemplateChat> temps = [];
  // List<TemplateChat> searchTemps = [];
  initTemp() {
    // temps = (jsonTem['data'] as List).map((e) => TemplateChat.fromJson(e)).toList();
    // print('temps $temps');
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
    final res = await locator<DioHttpProvider>()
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
      // if (state.status == Status.success) {
      return Container(
        color: kF4F4F4,
        child: Column(children: [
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
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 1,
                          ),
                          itemBuilder: (BuildContext contexts, int index) {
                            //OpenFile.open("/sdcard/example.txt");
                            var item = state.imageList[index].path;
                            return Hero(
                                tag: item,
                                child: InkWell(
                                    onTap: () {
                                      if (item
                                              .split('/')
                                              .last
                                              .contains('png') ||
                                          item
                                              .split('/')
                                              .last
                                              .contains('jpg')) {
                                        Navigator.push(context,
                                            CupertinoPageRoute(
                                          builder: (context) {
                                            return ImageMore(
                                              src: item,
                                              offline: true,
                                              name: item.split('/').last,
                                            );
                                          },
                                        ));
                                        // Navigator.push(context, MaterialPageRoute(builder: (context) {
                                        //   // return Scaffold(
                                        //   //     backgroundColor: Colors.black,
                                        //   //     appBar: AppBar(
                                        //   //       title: Text(item.split('/').last),
                                        //   //     ),
                                        //   //     body: SafeArea(
                                        //   //         child: SingleChildScrollView(
                                        //   //             child: HeroMode(
                                        //   //                 enabled: false,
                                        //   //                 child: Hero(
                                        //   //                     flightShuttleBuilder: (flightContext, animation, direction,
                                        //   //                         fromContext, toContext) {
                                        //   //                       if (direction == HeroFlightDirection.push) {
                                        //   //                         return const Icon(FontAwesomeIcons.fileImage,
                                        //   //                             color: Colors.lightBlueAccent, size: 100.0);
                                        //   //                       } else if (direction == HeroFlightDirection.pop) {
                                        //   //                         return const Icon(FontAwesomeIcons.fileImage,
                                        //   //                             color: Colors.lightBlueAccent, size: 50.0);
                                        //   //                       }
                                        //   //                       return const Icon(FontAwesomeIcons.fileImage, size: 100.0);
                                        //   //                     },
                                        //   //                     tag: item,
                                        //   //                     child: Column(children: [
                                        //   //                       Image.file(File(item), fit: BoxFit.contain)
                                        //   //                     ]))))));
                                        // }));
                                      } else {
                                        OpenFile.open(item);
                                      }
                                    },
                                    child: Stack(children: [
                                      Container(
                                          margin: const EdgeInsets.only(
                                              top: 10.0, right: 4.0),
                                          decoration: item
                                                      .split('/')
                                                      .last
                                                      .contains('png') ||
                                                  item
                                                      .split('/')
                                                      .last
                                                      .contains('jpg')
                                              ? null
                                              : BoxDecoration(
                                                  border: Border.all(
                                                      color: kBlackColor
                                                          .withOpacity(0.3)),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          12.0)),
                                          alignment: Alignment.center,
                                          padding:
                                              const EdgeInsets.only(right: 5.0),
                                          child: Column(children: [
                                            Expanded(
                                              flex: 4,
                                              child:
                                                  item.split('/').last.contains(
                                                              'png') ||
                                                          item
                                                              .split('/')
                                                              .last
                                                              .contains('jpg')
                                                      ? Container(
                                                          decoration:
                                                              BoxDecoration(
                                                                  borderRadius:
                                                                      const BorderRadius
                                                                          .all(
                                                                          Radius.circular(
                                                                              15.0)),
                                                                  image: DecorationImage(
                                                                      fit: BoxFit.cover,
                                                                      image: FileImage(
                                                                        File(state
                                                                            .imageList[index]
                                                                            .path),
                                                                      ))),
                                                        )
                                                      : FunctionCommon()
                                                          .iconFile(
                                                              item
                                                                  .split('/')
                                                                  .last
                                                                  .split('.')
                                                                  .last,
                                                              ""),
                                            ),
                                            Expanded(
                                                flex: 1,
                                                child: ConstrainedBox(
                                                    constraints:
                                                        const BoxConstraints(
                                                            maxWidth: 100),
                                                    child: Text(
                                                      File(state
                                                              .imageList[index]
                                                              .path)
                                                          .toString()
                                                          .split('/')
                                                          .last,
                                                      style: const TextStyle(
                                                          fontSize: 9.0),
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
                                    ])));
                          }))),

          Container(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              color: Colors.white,
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    // const SizedBox(width: 15.0),
                    Flexible(
                        child: TextField(
                            onTap: () => cubit.changeStateNewMess(false),
                            maxLines: 6,
                            minLines: 1,
                            decoration: InputDecoration(
                              hintText: translation(context).sendAMessage,
                              border: InputBorder.none,
                              prefixIcon: InkWell(
                                  child: Image.asset(
                                      'assets/images/attachment_4.png',
                                      width: 25.0,
                                      height: 25.0,
                                      color: kGreyTextColor),
                                  onTap: () => showModal()),
                            ),
                            keyboardType: TextInputType.text,
                            textInputAction: TextInputAction.send,
                            autofocus: false,
                            controller: textController,
                            onSubmitted: (value) {
                              if (textController.text.isNotEmpty ||
                                  state.imageList.isNotEmpty) {
                                if (state.isSended!) return;
                                widget.onChatSubmitted(textController.text);
                              }
                            },
                            onChanged: (text) async {
                              timer.run(() async {
                                if (text.startsWith('/') && text.isNotEmpty) {
                                  var data = await cubit.getTemplateMessage(
                                      enableShortcut: true,
                                      dataSearch: text.replaceAll('/', ''));
                                  if (data.isNotEmpty) {
                                    showModalShortCut(data);
                                  } else {
                                    if (context.mounted) {
                                      MySnackBar.showSnackBar(context,
                                          title: translation(context)
                                              .textSearchFailNameContact,
                                          color: kredAccent);
                                    }
                                  }
                                }
                              }, milisecon: 2000);
                              if (state.isSended!) return;
                              cubit.changeContent(text);
                            },
                            textCapitalization: TextCapitalization.sentences)),
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 20.0),
                        child: Material(
                          child: InkResponse(
                              child: Icon(FontAwesomeIcons.rectangleList,
                                  color: Colors.grey[400], size: 20.0),
                              onTap: () {
                                FocusScope.of(context).unfocus();
                                showDialog(
                                    context: context,
                                    builder: (context) {
                                      return BlocProvider.value(
                                        value: cubit,
                                        child: buildChatTemplate(context),
                                      );
                                    }).whenComplete(() {
                                  setState(() {
                                    // searchTemps = [];
                                  });
                                });
                              }),
                        ),
                      ),
                      Material(
                        child: InkResponse(
                            // padding: EdgeInsets.zero,
                            child: Icon(FontAwesomeIcons.tags,
                                color: Colors.grey[400], size: 20.0),
                            onTap: () {
                              FocusScope.of(context).unfocus();
                              showDialog(
                                  context: context,
                                  builder: (context) {
                                    return buildDialogTag(context, state);
                                  });
                            }),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 20.0),
                        child: Material(
                          child: InkResponse(
                              child: _emojiIcon,
                              onTap: () {
                                FocusScope.of(context).unfocus();
                                focusNode.canRequestFocus = false;
                                setState(() {
                                  showEmoji = !showEmoji;
                                  _emojiIcon = Icon((!showEmoji)
                                      ? FontAwesomeIcons.faceSmileWink
                                      : FontAwesomeIcons.keyboard);
                                });
                              }),
                        ),
                      ),
                      IconButton(
                          icon: const Icon(Icons.send),
                          iconSize: 25,
                          color: Theme.of(context).primaryColor,
                          onPressed: (!widget.isBlockSendFB)
                              ? () {
                                  if (textController.text.isNotEmpty ||
                                      state.imageList.isNotEmpty) {
                                    if (state.isSended!) return;
                                    widget.onChatSubmitted(textController.text);
                                    textController.text = '';
                                  }
                                  focusNode.requestFocus();
                                }
                              : null)
                    ])
                  ])),
          showEmoji ? showEmojiPicker() : const SizedBox()
        ]),
      );
    }
        // return const CircularProgressIndicator();
        // },
        );
  }

  buildDialogTag(BuildContext context, ChatsPageState state) {
    return Center(
      child: SizedBox(
          height: 350,
          width: SizeScreen.maxWidth * 0.9,
          child: Material(
              color: kF4F4F4,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.0)),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Padding(
                    padding: const EdgeInsets.only(top: 20.0, bottom: 15.0),
                    child: Text('${translation(context).add}\tTag',
                        style: const TextStyle(
                            fontSize: 16.0, fontWeight: FontWeight.bold))),
                Expanded(
                    child: ListView(
                        children: state.tags
                            .map((item) => InkWell(
                                onTap: () {
                                  //add tag
                                  print(item.name);
                                  var data = chatBackup.tags.toList();
                                  if (!data.any(
                                      (element) => element.name == item.name)) {
                                    data.insert(
                                        0, Tags().convertTagsChatToTag(item));
                                    setState(() {
                                      chatBackup.tags = data;
                                    });
                                    cubit.addRemoveTagToChat(
                                        idTag: item.idTag,
                                        idChat: widget.idChat);
                                    Navigator.of(context).pop();
                                  } else {
                                    Navigator.of(context).pop();
                                    //   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                                    //       content: Text('Cant load file ,because file more than 1MB')));
                                    cubit.eventAddTagFail();
                                  }
                                },
                                child: Container(
                                    color: Colors.white,
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 20.0, vertical: 5.0),
                                    padding: const EdgeInsets.all(10.0),
                                    child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(item.name.toString()),
                                          Container(
                                              color: item.color.HexToColor(),
                                              height: 20.0,
                                              width: 20.0)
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
  }

  @override
  void dispose() {
    // TODO: implement dispose
    timer.dispose();
    super.dispose();
  }

  final ButtonStyle raisedButtonStyle = ElevatedButton.styleFrom(
    foregroundColor: Colors.black87,
    backgroundColor: const Color.fromARGB(255, 11, 147, 115),
    minimumSize: const Size(88, 36),
    padding: const EdgeInsets.symmetric(horizontal: 16),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(2)),
    ),
  );
  void showModalShortCut(List<Template> listTemplate) {
    showModalBottomSheet(
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24), topRight: Radius.circular(24))),
        context: context,
        builder: (context) {
          return BlocProvider.value(
              value: cubit,
              child: BlocBuilder<ChatPageCubit, ChatsPageState>(
                  builder: (context, state) {
                return FractionallySizedBox(
                    heightFactor: 0.7,
                    child: Column(children: [
                      Padding(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Text(translation(context).shortcut,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                Text(translation(context).category,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold))
                              ])),
                      const Divider(height: 0.1),
                      Expanded(
                          child: ListView(
                              controller: controller,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              children: [
                            for (var i in listTemplate)
                              InkWell(
                                  onTap: () async {
                                    cubit.loadingFileSuccess();
                                    File image2 = File('');
                                    List<File> ab = [];
                                    Navigator.of(context).pop();
                                    for (var item in i.images) {
                                      if (item.isNotEmpty) {
                                        String name =
                                            splitPathFile(item.split('/').last);
                                        image2 =
                                            await DownLoadService.downloadFile(
                                                item, name);
                                        ab.add(image2);
                                      }
                                    }
                                    textController.text = i.content;
                                    cubit.loadingFile(ab, isClear: true);
                                  },
                                  child: Tooltip(
                                      waitDuration: const Duration(seconds: 1),
                                      showDuration: const Duration(seconds: 2),
                                      margin: const EdgeInsets.all(12),
                                      message: i.content,
                                      child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 5.0),
                                          child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Expanded(
                                                    child: Text("/${i.keyWord}",
                                                        style: const TextStyle(
                                                            fontSize: 12))),
                                                (i.images.isNotEmpty)
                                                    ? Expanded(
                                                        child: Stack(
                                                            alignment: Alignment
                                                                .center,
                                                            children: [
                                                            Positioned(
                                                                child: ClipOval(
                                                                    child: Image.network(
                                                                        height:
                                                                            40,
                                                                        width:
                                                                            40,
                                                                        i.images
                                                                            .first,
                                                                        fit: BoxFit
                                                                            .cover))),
                                                            if (i.images
                                                                    .length >
                                                                1)
                                                              Positioned(
                                                                  child: ClipOval(
                                                                      child: Container(
                                                                          color: Colors.grey.withOpacity(
                                                                              0.7),
                                                                          height:
                                                                              40,
                                                                          width:
                                                                              40))),
                                                            if (i.images
                                                                    .length >
                                                                1)
                                                              Text(
                                                                  "${i.images.length - 1}+",
                                                                  style: const TextStyle(
                                                                      color: Colors
                                                                          .white,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold))
                                                          ]))
                                                    : const Expanded(
                                                        child: SizedBox(
                                                            height: 40,
                                                            width: 40)),
                                                const SizedBox(width: 10),
                                                Container(
                                                    constraints: BoxConstraints(
                                                        maxHeight: 40,
                                                        maxWidth:
                                                            MediaQuery.of(
                                                                        context)
                                                                    .size
                                                                    .width *
                                                                0.3),
                                                    child: Align(
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        child: Text(i.title,
                                                            style:
                                                                const TextStyle(
                                                                    fontSize:
                                                                        12))))
                                              ]))))
                          ]))
                    ]));
              }));
        });
  }

  void showModal() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return BlocProvider.value(
          value: cubit,
          // create: (context) => SubjectBloc(),
          child: BlocBuilder<ChatPageCubit, ChatsPageState>(
            builder: (context, state) {
              return Container(
                padding: const EdgeInsets.all(12.0),
                height: 250,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Select option',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(
                        height: 10.0,
                      ),
                      itemBottomSheet(
                          onData: () {
                            getImagePicker().then((data) {
                              if (!data) {
                                Navigator.pop(context);
                              } else {
                                Navigator.pop(context);
                                if (widget.typeChat == 'comment') {
                                  cubit.handleReplyComment(content: '');
                                  cubit.state.imageList.clear();
                                } else if (widget.chats.typeChat ==
                                    'liveChat') {
                                  cubit.handleSendFileLiveChat();
                                  cubit.state.imageList.clear();
                                } else {
                                  //send file in zalo_fb
                                  cubit.sendMessage(
                                      widget.chats, '', widget.typeChat);
                                }
                              }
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
                      itemBottomSheet(
                          onData: () {
                            if (isTypeFB()) {
                              MySnackBar.showSnackBar(context,
                                  title:
                                      translation(context).alertNoSupportFileFB,
                                  color: kredAccent);
                              Navigator.of(context).pop();
                              return;
                            }
                            SipCubit.instance.isOpenInFile = true;
                            getFile().then((data) {
                              if (!data) {
                                Navigator.pop(context);
                              } else {
                                if (widget.chats.typeChat == 'liveChat') {
                                  cubit.handleSendFileLiveChat();
                                  cubit.state.imageList.clear();
                                } else {
                                  //send file in zalo_fb
                                  cubit.sendMessage(
                                      widget.chats, '', widget.typeChat);
                                }
                                Navigator.pop(context);
                              }
                            });
                          },
                          title: 'Select File',
                          url: 'assets/images/attachment_4.png'),
                    ]),
              );
            },
          ),
        );
      },
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(14.0), topRight: Radius.circular(14.0)),
      ),
      backgroundColor: Colors.white,
    );
  }

  // check type if type is fb -> block send file
  bool isTypeFB() =>
      widget.chats.channel == 'facebook' && widget.chats.type == 'inbox' ||
      widget.chats.channel == 'facebook' && widget.chats.type == 'comment';
  // check type if type is fb -> block send file
  bool isTypeLiveChat() =>
      widget.chats.channel == 'facebook' && widget.chats.type == 'inbox' ||
      widget.chats.channel == 'facebook' && widget.chats.type == 'comment';

  Future<bool> getFile() async {
    FilePickerResult? rs = await FilePicker.platform.pickFiles(
        // allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: [
          'docx',
          'doc',
          'pdf',
          'xlsx',
          'xls',
          'pptx',
          'ppt'
        ]);

    var path = rs.toString();
    final extension = p.extension(path);
    print('extension $extension');
    if (rs != null) {
      //gioi han 5mb
      const int maxFileSize = 5 * 1024 * 1024;
      List<File> files = rs.paths.map((path) => File(path!)).toList();
      if (files.first.lengthSync() < maxFileSize) {
        cubit.loadingFile(files);
        return true;
      } else {
        if (mounted) {
          MySnackBar.showSnackBar(context,
              title: translation(context).alertsmallthanfile,
              color: kredAccent);
        }
      }
    }
    return false;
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

  Widget itemBottomSheet(
      {required Function onData, required String title, required String url}) {
    return Container(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
        child: GestureDetector(
            onTap: () => onData(),
            child: Row(mainAxisAlignment: MainAxisAlignment.start, children: [
              Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                      color: kThemeApp.withOpacity(0.7),
                      borderRadius:
                          const BorderRadius.all(Radius.circular(24.0))),
                  child: Image.asset(url, height: 30.0, width: 30.0)),
              const SizedBox(width: 12.0),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold))
            ])));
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

  Widget showEmojiPicker() {
    return SizedBox(
      height: 250,
      child: EmojiPicker(
        onEmojiSelected: (category, emoji) {
          textController.text = textController.text + emoji.emoji;
          cubit.changeContent(textController.text);
        },
        onBackspacePressed: () {},
        config: Config(
          height: 256,
          checkPlatformCompatibility: true,
          skinToneConfig: const SkinToneConfig(),
          emojiViewConfig: EmojiViewConfig(
            emojiSizeMax: 28 * 1.20,
          ),
          categoryViewConfig: const CategoryViewConfig(),
          bottomActionBarConfig: const BottomActionBarConfig(),
          searchViewConfig: const SearchViewConfig(),
        ),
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

  Future<bool> getImagePicker() async {
    List<File> dataImage1 = [];
    var images = await ImagePicker.platform.getImage(
      source: ImageSource.gallery,
      maxHeight: 800,
      maxWidth: 800,
      imageQuality: 100,
      // source: ImageSource.gallery
    );
    if (images != null) {
      final bytes = (await images.readAsBytes()).lengthInBytes;
      final kb = bytes / 1024;
      final mb = kb / 1024;
      if (mb > 1) {
        print('cant send , $mb >1.0MB');
        cubit.loadingFileFail();
      } else {
        dataImage1.add(File(images.path));
        print('MB => $mb can send ');
      }
      // dataImage1.add(File(images.path));
      cubit.loadingFile(dataImage1);
      return true;
    }
    return false;

    // ignore: use_build_context_synchronously
  }

  Future openFile(BuildContext context,
      {required String name,
      required String fileOriginal,
      required String url,
      String? fileName}) async {
    final file = await DownLoadService.downloadFile(url, fileName!);
    print('data file $file');
    if (file == null) return;
    print('Path:${file.path}');
  }

  String splitPathFile(String url) {
    int? mainIndex;
    int indexJpg = url.indexOf('.jpg');
    int indexPng = url.indexOf('.png');
    int indexJpe = url.indexOf('.jpe');
    print('index Path $indexJpg $indexPng $indexJpe');
    // Kiểm tra nếu tìm thấy '.jpg'
    if (indexJpg != -1 || indexPng != -1 || indexJpe != -1) {
      if (indexJpg != -1) {
        mainIndex = indexJpg;
      } else if (indexPng != -1) {
        mainIndex = indexPng;
      } else if (indexJpe != -1) {
        mainIndex = indexJpe;
      }
      return url.substring(0, mainIndex! + 4);
    } else {
      print("Không tìm thấy '.jpg' trong chuỗi");
      return '';
    }
  }

  ScrollController controller = ScrollController();
  TextEditingController searchTemplateController = TextEditingController();
  Widget buildChatTemplate(BuildContext context) {
    return BlocBuilder<ChatPageCubit, ChatsPageState>(
      builder: (context, state) {
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(translation(context).sampleMess),
                const SizedBox(height: 10.0),
                TextFormField(
                  controller: searchTemplateController,
                  expands: false,
                  onFieldSubmitted: (value) => (),
                  onChanged: (value) {
                    timer.run(() {
                      cubit.getTemplateMessage(dataSearch: value);
                    }, milisecon: 2000);
                  },
                  decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.only(left: 10),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        // width: 0.0 produces a thin "hairline" border
                        borderSide:
                            const BorderSide(color: Colors.grey, width: 0.0),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        // width: 0.0 produces a thin "hairline" border
                        borderSide:
                            const BorderSide(color: Colors.grey, width: 0.0),
                      ),
                      hintText: translation(context).search,
                      hintStyle: const TextStyle(color: kCFCFCF),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.highlight_remove),
                        onPressed: () {
                          searchTemplateController.clear();
                          cubit.getTemplateMessage();
                        },
                      )),
                ),
              ],
            ),
            content: SizedBox(
              height: 300,
              width: 300,
              child: (state.templates.isEmpty)
                  ? EmptyData()
                  : Column(
                      children: [
                        Row(children: [
                          Expanded(
                              child: Text(translation(context).shortcut,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold))),
                          Expanded(
                              child: Text(translation(context).category,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold))),
                        ]),
                        Expanded(
                          child: ListView(
                            controller: controller,
                            padding: const EdgeInsets.only(top: 8.0),
                            children: [
                              for (var i in state.templates)
                                InkWell(
                                  onTap: () async {
                                    cubit.loadingFileSuccess();
                                    File image2 = File('');
                                    List<File> ab = [];
                                    Navigator.of(context).pop();
                                    for (var item in i.images) {
                                      if (item.isNotEmpty) {
                                        String name =
                                            splitPathFile(item.split('/').last);
                                        print('item name img==>  $name  ');
                                        image2 =
                                            await DownLoadService.downloadFile(
                                                item, name);
                                        ab.add(image2);
                                      }
                                    }
                                    textController.text = i.content;
                                    cubit.loadingFile(ab, isClear: true);
                                  },
                                  child: Tooltip(
                                    waitDuration: const Duration(seconds: 1),
                                    showDuration: const Duration(seconds: 2),
                                    margin: const EdgeInsets.all(12),
                                    message: i.content,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 5.0),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Expanded(
                                              child: Text("/${i.keyWord}",
                                                  style: const TextStyle(
                                                      fontSize: 12))),
                                          (i.images.isNotEmpty)
                                              ? Expanded(
                                                  child: Stack(
                                                    alignment: Alignment.center,
                                                    children: [
                                                      Positioned(
                                                        child: ClipOval(
                                                          child: Image.network(
                                                            height: 40,
                                                            width: 40,
                                                            i.images.first,
                                                            fit: BoxFit.cover,
                                                          ),
                                                        ),
                                                      ),
                                                      if (i.images.length > 1)
                                                        Positioned(
                                                          child: ClipOval(
                                                            child: Container(
                                                              color: Colors.grey
                                                                  .withOpacity(
                                                                      0.7),
                                                              height: 40,
                                                              width: 40,
                                                            ),
                                                          ),
                                                        ),
                                                      if (i.images.length > 1)
                                                        Text(
                                                          "${i.images.length - 1}+",
                                                          style: const TextStyle(
                                                              color:
                                                                  Colors.white,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
                                                        )
                                                    ],
                                                  ),
                                                )
                                              : const Expanded(
                                                  child: SizedBox(
                                                      height: 40, width: 40)),
                                          const SizedBox(width: 10),
                                          Container(
                                              constraints: BoxConstraints(
                                                maxHeight: 40,
                                                maxWidth: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.3,
                                              ),
                                              child: Align(
                                                  alignment:
                                                      Alignment.centerLeft,
                                                  child: Text(
                                                    i.title,
                                                    style: const TextStyle(
                                                        fontSize: 12),
                                                  ))),
                                        ],
                                      ),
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
    );
  }
}
//
// class TemplateChat {
//   final String title;
//   final String content;
//   final List<String> img;
//   TemplateChat({this.content = '', this.title = '', this.img = const []});
//   const TemplateChat.empty({this.content = '', this.title = '', this.img = const []});
//   TemplateChat copyWith({
//     String? title,
//     String? content,
//     List<String>? img,
//   }) {
//     return TemplateChat(
//       title: title ?? this.title,
//       content: content ?? this.title,
//       img: img ?? this.img,
//     );
//   }
//
//   factory TemplateChat.fromJson(Map<String, dynamic> json) {
//     return TemplateChat(content: json['content'] ?? "", title: json['title'] ?? "", img: json['img'] ?? []);
//   }
//
//   @override
//   String toString() {
//     return 'TemplateChat{shortcut: $title, topic: $img}';
//   }
// }
//
// class Topic {
//   final String content;
//   final List<String> img;
//   Topic({required this.content, required this.img});
//   const Topic.empty({this.content = '', this.img = const []});
//   Topic copyWith({
//     String? content,
//     List<String>? img,
//   }) {
//     return Topic(
//       content: content ?? this.content,
//       img: img ?? this.img,
//     );
//   }
//
//   factory Topic.fromJson(Map<String, dynamic> json) {
//     return Topic(content: json['content'] ?? "", img: json['img'] ?? []);
//   }
//
//   @override
//   String toString() {
//     return 'Topic{content: $content, img: $img}';
//   }
// }

var jsonTem = {
  "data": [
    {
      "shortcut": "/3",
      "topic": {
        "content": " UI software development Flutter is an open-source",
        "img": null
      }
    },
    {
      "shortcut": "/2",
      "topic": {
        "content": "software development kit created by Google",
        "img": [
          "https://image.lag.vn/upload/news/23/10/05/anime-doraemon-the-movie-2024-1_TMNU.jpg",
          "https://uat2022.midesk.vn/upload/social/2/1656474397_z35282757982807f3d852b1e8153d634b8db7d462d0353jpg.jpg",
          "https://uat2022.midesk.vn/upload/social/2/1652840723_2816961065235587294078893608758551302175973njpg.jpg"
        ]
      }
    },
    {
      "shortcut": "/1",
      "topic": {
        "content": "Flutter is an open-source Google",
        "img": [
          "https://uat2022.midesk.vn/upload/social/2/1652841217_2813486713270108895325173762110228801804548njpg.jpg",
          "https://img.freepik.com/premium-vector/happy-cute-little-kid-boy-wearing-police-uniform_97632-4429.jpg?w=740",
          "https://image.lag.vn/upload/news/23/10/05/anime-doraemon-the-movie-2024-1_TMNU.jpg",
          "https://i0.wp.com/anitrendz.net/news/wp-content/uploads/2023/07/eigadoraemonnobitanochikyuusymphony_visual-1-e1688614616120.jpg?resize=696%2C391&ssl=1"
        ]
      }
    }
  ]
};
