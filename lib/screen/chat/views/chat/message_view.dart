import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:isar/isar.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/contact_bloc/cubit/contact_cubit.dart';
import 'package:midesk/model/chat/MessageDetail.dart';
import 'package:midesk/screen/home_screen/bottomNav/customer/screen_profile.dart';
import 'package:midesk/screen/navigation/Argument/agrument.dart';
import 'package:midesk/utils/date_common.dart';
import 'package:open_file_plus/open_file_plus.dart';
import 'package:path_provider/path_provider.dart';

import '../../../home_screen/bottomNav/ticket/item_ticket/item_imagemore.dart';
import '../../../navigation/router.dart';
import 'chat_page.dart';

List<String> idChat = [];
List<BaseMessenger> pinChats = [];

class MessageView extends StatefulWidget {
  String idKey;
  String datetime;
  BaseMessenger chat;
  int id;
  int index;
  Function? onTap;

  MessageView(
      {Key? key, this.onTap, required this.index, required this.id, required this.chat, this.idKey = '', this.datetime = ''})
      : super(key: key);

  @override
  State<MessageView> createState() => _MessageViewState();
}

class _MessageViewState extends State<MessageView> {
  final f = DateFormat('hh:mm a');

  bool isPin = false;

  @override
  Widget build(BuildContext context) {
    if (widget.chat.id == null) {
      return Center(
          child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Text(
          widget.chat.message,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ));
    }
    bool isSendByUser = _isSenderMe(widget.chat.reply);
    return GestureDetector(
        onLongPress: () {
          setState(() {
            isPin = !isPin;
            // ChatPageChild.pinnedMessageIndex = widget.index;
          });
          print('indexx ${widget.index}');
          // print("pagee ${ChatPageChild.pinnedMessageIndex}");
          //FocusScope.of(context).unfocus();

          // showDialog(
          //     context: context,
          //     builder: (context) {
          //       return Dialog(
          //           backgroundColor: chat.reply == 0 ? kWhiteColor : 'D5F1FF'.HexToColor(),
          //           shape: const RoundedRectangleBorder(
          //               borderRadius: BorderRadius.all(Radius.circular(20.0)), side: BorderSide(color: Colors.blue)),
          //           child: Padding(
          //               padding: const EdgeInsets.all(14.0),
          //               child: SingleChildScrollView(
          //                   child:
          //                       Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          //                 Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          //                   Text(chat.name, style: TextStyle(color: chat.reply == 0 ? Colors.red : Colors.blue)),
          //                   GestureDetector(
          //                       onTap: () => Navigator.pop(context), child: const Icon(Icons.close, color: Colors.red))
          //                 ]),
          //                 const SizedBox(height: 10.0),
          //                 chat.message.contains('<') ? HtmlWidget(chat.message) : SelectableText(chat.message),
          //                 const SizedBox(
          //                   height: 10,
          //                 ),
          //                 Text(DateCommon.convertTimeStampToDMHM(int.parse(chat.datecreate.toString())),
          //                     style: const TextStyle(fontSize: 10))
          //               ]))));
          //     });
        },
        child: (widget.chat.reply != 2)
            ? Column(children: [
                Align(
                    alignment: isSendByUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        child: Column(
                            crossAxisAlignment: isSendByUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 10),
                              (!isSendByUser)
                                  ? Row(
                                      children: [
                                        Row(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              // if (!isSendByUser)
                                              GestureDetector(
                                                  onTap: () {
                                                    ArgInforContact data = ArgInforContact(
                                                        id: widget.id, tContact: TypeContact.fromChat, idKey: widget.idKey);
                                                    Navigator.pushNamed(context, RoutePaths.screen_inforContact, arguments: data);
                                                  },
                                                  child: Container(
                                                      padding: const EdgeInsets.only(right: 8),
                                                      child: (widget.chat.avatar.isEmpty)
                                                          ? const SizedBox.square(
                                                              dimension: 30.0,
                                                              child: CircleAvatar(
                                                                  backgroundImage: AssetImage('assets/images/userunknow.png')))
                                                          : CircleAvatar(
                                                              radius: 14.0,
                                                              backgroundImage: CachedNetworkImageProvider(widget.chat.avatar)))),
                                              buildContentMessage(widget.chat, isSendByUser, widget.id, widget.datetime)
                                            ]),
                                        const SizedBox(width: 10.0),
                                        if (isPin)
                                          RotationTransition(
                                            turns: const AlwaysStoppedAnimation(45 / 360),
                                            child: InkResponse(
                                              radius: 18,
                                              onTap: () {
                                                showDialog(
                                                  context: context,
                                                  builder: (context) => Center(
                                                    child: CupertinoAlertDialog(
                                                      content: const Text(
                                                        'Bạn có muốn ghim tin này không',
                                                        style: TextStyle(fontSize: 16),
                                                      ),
                                                      actions: [
                                                        TextButton(
                                                            onPressed: () {
                                                              if (!idChat.contains(widget.chat.id.toString())) {
                                                                setState(() {
                                                                  isPin = !isPin;
                                                                  // ChatPageChild.pinnedMessageIndex = widget.index;
                                                                });
                                                                widget.onTap!();
                                                                idChat.add('${widget.chat.id}');

                                                                print('list idCHat $idChat');
                                                              } else {
                                                                setState(() {
                                                                  isPin = !isPin;
                                                                  // ChatPageChild.pinnedMessageIndex = widget.index;
                                                                });
                                                              }
                                                              Navigator.of(context).pop();
                                                            },
                                                            child: const Text("OK")),
                                                        TextButton(
                                                            onPressed: () {
                                                              Navigator.of(context).pop();
                                                            },
                                                            child: const Text("Cancel")),
                                                      ],
                                                    ),
                                                  ),
                                                );
                                              },
                                              child: const Icon(
                                                FontAwesomeIcons.thumbtack,
                                                color: Colors.redAccent,
                                                size: 18.0,
                                              ),
                                            ),
                                          )
                                      ],
                                    )
                                  : Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                                      if (isPin)
                                        RotationTransition(
                                          turns: const AlwaysStoppedAnimation(45 / 360),
                                          child: InkResponse(
                                            radius: 18,
                                            onTap: () {
                                              showDialog(
                                                context: context,
                                                builder: (context) => Center(
                                                  child: CupertinoAlertDialog(
                                                    content: const Text(
                                                      'Bạn có muốn ghim tin này không',
                                                      style: TextStyle(fontSize: 16),
                                                    ),
                                                    actions: [
                                                      TextButton(
                                                          onPressed: () {
                                                            if (!idChat.contains(widget.chat.id.toString())) {
                                                              setState(() {
                                                                isPin = !isPin;
                                                                // ChatPageChild.pinnedMessageIndex = widget.index;
                                                              });
                                                              widget.onTap!();
                                                              idChat.add('${widget.chat.id}');

                                                              print('list idCHat $idChat');
                                                            } else {
                                                              setState(() {
                                                                isPin = !isPin;
                                                                // ChatPageChild.pinnedMessageIndex = widget.index;
                                                              });
                                                            }
                                                            Navigator.of(context).pop();
                                                          },
                                                          child: const Text("OK")),
                                                      TextButton(
                                                          onPressed: () {
                                                            Navigator.of(context).pop();
                                                          },
                                                          child: const Text("Cancel")),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            },
                                            child: const Icon(
                                              FontAwesomeIcons.thumbtack,
                                              color: Colors.redAccent,
                                              size: 18.0,
                                            ),
                                          ),
                                        ),
                                      const SizedBox(width: 10.0),
                                      buildContentMessage(widget.chat, isSendByUser, widget.id, widget.datetime),
                                    ]),
                              const SizedBox(height: 4.0)
                            ])))
              ])
            : Container(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                alignment: Alignment.center,
                child: HtmlWidget(widget.chat.message,
                    textStyle: const TextStyle(
                        fontSize: (10.0),
                        textBaseline: TextBaseline.ideographic,
                        fontStyle: FontStyle.italic,
                        color: Colors.grey))));
  }

  // ignore: unused_element
  bool _isSenderMe(int rep) {
    if (rep == 1) {
      return true;
    } else {
      return false;
    }
  }

  bool isImage({required String fileName}) {
    String ext = fileName.split('.').last;
    if (ext == 'jpg' || ext == 'png' || ext == 'jpeg') {
      return true;
    } else {
      return false;
    }
  }

  Widget buildContentMessage(BaseMessenger chatMessage, bool isSendByUser, int id, String datetime) {
    if (chatMessage.image.isNotEmpty && chatMessage.link == '' && chatMessage.image.first != '') {
      print("BUILD MESSAGE IMGGGG-----------------------------------------------------");
      return Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          for (var item in chatMessage.image)
            (isImage(fileName: item.split('/').last))
                ? ImageMessage(
                    image: item,
                    name: chatMessage.name,
                    sender: isSendByUser,
                  )
                : DocsMessage(
                    linkFile: item,
                    // fileName: "Tai-lieu-pm.file",
                    fileName: chatMessage.photo,
                    message: chatMessage,
                    isSender: _isSenderMe(chatMessage.reply),
                  )

          // fc.iconFile(item.split('.').last, item)
        ]),
        const SizedBox(height: 6.0),
        TextMessage(
            message: chatMessage,
            idKey: widget.idKey,
            datetime: datetime,
            id: id,
            isSender: isSendByUser,
            name: widget.chat.name,
            image: !true)
      ]);
    } else {
      print("BUILD MESSAGE TEXTT-----------------------------------------------------");
      return TextMessage(
          message: chatMessage, idKey: widget.idKey, datetime: datetime, id: id, isSender: isSendByUser, name: widget.chat.name);
    }
  }
}

class ImageMessage extends StatelessWidget {
  const ImageMessage({Key? key, required this.image, required this.name, required this.sender}) : super(key: key);

  final String image;
  final String name;
  final bool sender;

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;
    String uriImage = '';
    var parseImageToUri = '';
    var parseString;
    // var day = DateCommon.convertTimeStampToDay(message.datecreate);
    // var month = DateCommon.convertTimeStampToMonth(message.datecreate);
    // var year = DateCommon.convertTimeStampToYears(message.datecreate);
    if (image is FacebookMessenger) {
      var m = image as FacebookMessenger;
      // parseString = m.linkImages; //linkimages
    } else {
      parseString = "";
    }

    if (parseString == null || parseString.isEmpty || parseString == "") {
      uriImage = image;
    } else {
      String? convertString = parseString.substring(1, parseString.length - 1);
      String result = convertString!.replaceAll("\"", "");
      uriImage = image;
      // uriImage = '$uri_server_image${message.groupid}/$year/$month/$day/$result';
    }

    return Hero(
      tag: uriImage,
      child: NetworkImageHandlerViewer(
        imageURL: uriImage,
        name: name,
        sender: sender,
      ),
    );
  }
}

class TextMessage extends StatelessWidget {
  String idKey;
  int id;
  final BaseMessenger? message;
  final bool image;
  final bool isSender;
  final String name;
  String datetime;

  TextMessage(
      {Key? key,
      this.message,
      this.idKey = '',
      required this.isSender,
      required this.datetime,
      required this.id,
      this.image = false,
      required this.name})
      : super(key: key);
  @override
  Widget build(BuildContext context) {
    late ContactsCubit cubit;
    var size = MediaQuery.of(context).size;
    return Container(
      padding: message?.message != '' ? const EdgeInsets.all(10) : const EdgeInsets.all(0),
      constraints: BoxConstraints(
        maxWidth: size.width * 0.5,
        minWidth: size.width * 0.01,
      ),
      decoration: BoxDecoration(
          border: Border.all(color: !isSender ? Colors.grey.withOpacity(0.5) : Colors.grey.withOpacity(0.5), width: 0.3),
          borderRadius: isSender
              ? const BorderRadius.only(
                  topLeft: Radius.circular(12.0), topRight: Radius.circular(15.0), bottomLeft: Radius.circular(12.0))
              : const BorderRadius.only(
                  topRight: Radius.circular(12.0), topLeft: Radius.circular(15.0), bottomRight: Radius.circular(12.0)),
          color: isSender ? kThemeApp.withOpacity(0.25) : Colors.white.withOpacity(0.7)),
      child: _buildContentMessage(message, isSender, name, context, id, datetime),
    );
  }

  _buildContentMessage(
    BaseMessenger? content,
    bool sender,
    String name,
    BuildContext context,
    int id,
    String datetime,
  ) {
    if (content!.message.contains('<')) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: sender == false
                ? () {
                    ArgInforContact data = ArgInforContact(id: id, tContact: TypeContact.fromChat, idKey: idKey);
                    Navigator.pushNamed(context, RoutePaths.screen_inforContact, arguments: data);
                  }
                : () {},
            child: Text(
              (name),
              style: TextStyle(fontSize: 11.0, fontWeight: FontWeight.w400, color: sender ? kBlueColor : Colors.red[400]),
            ),
          ),
          const SizedBox(
            height: 5.0,
          ),
          message!.message.isEmpty || message!.message == '' ? const Text('Sorry, invalid data') : HtmlWidget(content.message),
          const SizedBox(height: 8.0),
          Text(DateCommon.convertTimeStampToDMHM(int.parse(datetime)), style: const TextStyle(fontSize: 10))
        ],
      );
    } else if (message!.message == '') {
      return const SizedBox();
    } else {
      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        GestureDetector(
            onTap: sender == false
                ? () {
                    ArgInforContact data = ArgInforContact(id: id, tContact: TypeContact.fromChat, idKey: idKey);
                    Navigator.pushNamed(context, RoutePaths.screen_inforContact, arguments: data);
                  }
                : () {},
            child: Text((name),
                style: TextStyle(fontSize: 13.0, fontWeight: FontWeight.w400, color: sender ? Colors.green : Colors.red[400]))),
        const SizedBox(height: 5.0),
        if (image)
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var item in content.image) ImageMessage(image: item, name: name, sender: sender),
              const SizedBox(height: 10)
            ],
          ),
        message!.message.isEmpty ? const Text('Sorry, invalid data') : SelectableText(content.message),
        const SizedBox(height: 8.0),
        Text(DateCommon.convertTimeStampToDMHM(int.parse(datetime)), style: const TextStyle(fontSize: 8, color: Colors.grey))
      ]);
    }
  }
}

// ignore: must_be_immutable
class NetworkImageHandlerViewer extends StatefulWidget {
  final String imageURL;
  final String name;
  final bool sender;
  bool errorFoundInImageLoad = false;

  NetworkImageHandlerViewer({
    Key? key,
    required this.imageURL,
    required this.name,
    required this.sender,
  }) : super(key: key);

  @override
  _NetworkImageHandlerViewerState createState() => _NetworkImageHandlerViewerState();
}

class DocsMessage extends StatelessWidget {
  const DocsMessage({
    super.key,
    required this.message,
    required this.isSender,
    this.linkFile = '',
    required this.fileName,
  });

  final bool isSender;
  final String fileName;
  final String linkFile;
  final BaseMessenger message;

  @override
  Widget build(BuildContext context) {
    String ext = fileName.split('.').last;
    late String assetString;
    switch (ext) {
      case 'pdf':
        assetString = 'assets/icon/pdf-icon.svg';
        break;
      case 'doc':
      case 'docx':
        assetString = 'assets/icon/docx-icon.svg';
        break;
      case 'ppt':
      case 'pptx':
        assetString = 'assets/icon/excel.svg';
        break;
      case 'xlsx':
      case 'xls':
        assetString = 'assets/icon/excel.svg';
        break;
      default:
        assetString = 'assets/icon/attach_default.svg';
        break;
    }
    Size size = MediaQuery.of(context).size;
    return Container(
        padding: const EdgeInsets.all(10),
        constraints: BoxConstraints(maxWidth: size.width * 0.5, minWidth: size.width * 0.01),
        decoration: BoxDecoration(
            border: Border.all(color: !isSender ? Colors.grey.withOpacity(0.5) : Colors.grey.withOpacity(0.5), width: 0.3),
            borderRadius: isSender
                ? const BorderRadius.only(
                    topLeft: Radius.circular(12.0), topRight: Radius.circular(15.0), bottomLeft: Radius.circular(12.0))
                : const BorderRadius.only(
                    topRight: Radius.circular(12.0), topLeft: Radius.circular(15.0), bottomRight: Radius.circular(12.0)),
            color: isSender ? kThemeApp.withOpacity(0.25) : Colors.white.withOpacity(0.7)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          GestureDetector(
            onTap: isSender == false
                ? () {
                    ArgInforContact data = ArgInforContact(id: message.id, tContact: TypeContact.fromChat, idKey: message.idKey);
                    Navigator.pushNamed(context, RoutePaths.screen_inforContact, arguments: data);
                  }
                : () {},
            child: Text(
              message.name,
              style: TextStyle(fontSize: 11.0, fontWeight: FontWeight.w400, color: isSender ? kBlueColor : Colors.red[400]),
            ),
          ),
          const SizedBox(height: 5.0),
          InkWell(
              onTap: () async {
                await openFile(context, name: fileName, url: linkFile, fileName: fileName);
              },
              child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                SvgPicture.asset(assetString, width: 30, height: 30),
                const SizedBox(width: 8.0),
                Expanded(child: Text(fileName))
              ])),
          const SizedBox(height: 8.0),
          Text(DateCommon.convertTimeStampToDMHM(message.datecreate), style: const TextStyle(fontSize: 10)),
        ]));
  }

  Future openFile(BuildContext context, {required String name, required String url, String? fileName}) async {
    if (name.contains('png') || name.contains('jpg') || name.contains('jpeg')) {
      Navigator.push(context, MaterialPageRoute(builder: (context) => ImageMore(src: url)));
    } else {
      final file = await downloadFile(url, fileName!);
      if (file == null) return;
      print('Path:${file.path}');
      OpenFile.open(file.path);
    }
  }

  Future<File?> downloadFile(String url, String name) async {
    final appStorage = await getApplicationDocumentsDirectory();
    final file = File('${appStorage.path}/$name');
    try {
      final response = await Dio().get(url,
          options:
              Options(responseType: ResponseType.bytes, followRedirects: false, receiveTimeout: const Duration(milliseconds: 0)));
      final raf = file.openSync(mode: FileMode.write);
      raf.writeFromSync(response.data);
      await raf.close();
      return file;
    } catch (e) {
      return null;
    }
  }
}

class _NetworkImageHandlerViewerState extends State<NetworkImageHandlerViewer> {
  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;

    return GestureDetector(
        onTap: () {
          Navigator.push(context, CupertinoPageRoute(
            builder: (context) {
              return ImageMore(
                src: widget.imageURL,
                name: widget.imageURL.split('/').last,
              );
            },
          ));
        },
        child: Column(
          crossAxisAlignment: widget.sender ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 5.0, right: 5.0),
              child: Text((widget.name),
                  style: TextStyle(
                      fontSize: 13.0, fontWeight: FontWeight.w400, color: widget.sender ? Colors.green : Colors.red[400])),
            ),
            ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                    height: 200.0,
                    width: 100.0,
                    child: CachedNetworkImage(
                      errorWidget: (context, url, error) {
                        return const Text("Error image");
                      },
                      placeholder: (context, url) => Container(),
                      imageUrl: widget.imageURL,
                      fit: BoxFit.cover,
                    ))),
          ],
        ));
  }
}
