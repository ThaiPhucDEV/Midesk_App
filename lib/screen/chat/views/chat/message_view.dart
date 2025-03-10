import 'dart:developer';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/screen/chat/views/widget/component/chatbubble.dart';
import 'package:midesk/screen/home_screen/export_home.dart';
import 'package:midesk/utils/accessories/style/HexColor.dart';
import 'package:midesk/bloc/contact_bloc/cubit/contact_cubit.dart';
import 'package:midesk/model/chat/MessageDetail.dart';
import 'package:midesk/screen/home_screen/bottomNav/customer/screen_profile.dart';
import 'package:midesk/screen/navigation/Argument/agrument.dart';
import 'package:midesk/utils/date_common.dart';
import 'package:midesk/utils/show_hide_info.dart';
import 'package:open_file_plus/open_file_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:zoom_widget/zoom_widget.dart';
import '../../../../bloc/sip/cubit.dart';
import '../../../../model/chat/ChatMessage.dart';
import '../../../../utils/components/snackCustom.dart';
import '../../../../utils/download_service.dart';
import '../../../home_screen/bottomNav/ticket/item_ticket/item_imagemore.dart';
import '../../../navigation/router.dart';

//ignore: must_be_immutable
class MessageView extends StatefulWidget {
  String idKey;
  String datetime;
  BaseMessenger chat;
  int id;
  int index;
  Function? onTap;
  Function? onHide;
  Function(bool)? onLike;
  Function? onDelete;
  Function? onMessage;

  MessageView(
      {Key? key,
      this.onTap,
      this.onHide,
      this.onDelete,
      this.onLike,
      this.onMessage,
      required this.index,
      required this.id,
      required this.chat,
      this.idKey = '',
      this.datetime = ''})
      : super(key: key);

  @override
  State<MessageView> createState() => _MessageViewState();
}

class _MessageViewState extends State<MessageView> {
  final f = DateFormat('hh:mm a');
  bool isPin = false;
  bool isHided = false;
  bool isLiked = false;

  bool checkTypeChat() {
    bool isTypeComment = widget.chat.type == 'comment';
    return isTypeComment;
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    isHided = widget.chat.isHidden == 1 ? true : false; //hide =1 / unhide =0
    isLiked = widget.chat.isLike == 1 ? true : false;
  }

  @override
  Widget build(BuildContext context) {
    bool isSendByUser = _isSenderMe(widget.chat.reply);
    return GestureDetector(
        onLongPress: () {
          setState(() {
            isPin = !isPin;
            // ChatPageChild.pinnedMessageIndex = widget.index;
          });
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
                        child: Column(crossAxisAlignment: isSendByUser ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
                          const SizedBox(height: 10),
                          (!isSendByUser) //  bool isSendByUser, String idKey, int id, String datetime, String name, int index, BaseMessenger chat
                              ? isCustomerSend(context, isSendByUser, widget.idKey, widget.id, widget.datetime, widget.index, widget.chat)
                              : isSendByMe(
                                  context,
                                  isSendByUser,
                                  widget.chat,
                                  widget.id,
                                  widget.datetime,
                                  widget.index,
                                ),
                          const SizedBox(height: 4.0)
                        ])))
              ])
            : Container(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                alignment: Alignment.center,
                child: Wrap(
                  children: [
                    HtmlWidget(widget.chat.message,
                        textStyle: const TextStyle(
                            fontSize: (10.0), textBaseline: TextBaseline.ideographic, fontStyle: FontStyle.italic, color: Colors.grey)),
                    if (kDebugMode) Text(widget.index.toString())
                  ],
                )));
  }

  isSendByMe(BuildContext context, bool isSendByUser, BaseMessenger chat, int id, String datetime, int index) {
    // return ChatBubble(
    //   chat: chat,
    //   id: id,
    //   onTap: widget.onTap,
    //   datetime: datetime,
    //   idKey: widget.idKey,
    //   index: index,
    //   isPin: isPin,
    //   onDelete: widget.onDelete,
    //   onLike: (p0) {
    //     widget.onLike!(p0);
    //     log('call back onlike $p0');
    //   },
    // );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (isPin)
            RotationTransition(
              turns: const AlwaysStoppedAnimation(45 / 360),
              child: InkResponse(
                radius: 18,
                onTap: () => handlePinMessage(context),
                child: const Icon(FontAwesomeIcons.thumbtack, color: Colors.redAccent, size: 18.0),
              ),
            ),
          const SizedBox(width: 10.0),
          buildContentMessageView(chat, isSendByUser, id, datetime, index),
        ]),
        if (checkTypeChat())
          Padding(
            padding: const EdgeInsets.only(left: 20, top: 6.0),
            child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              buildActionMess(
                  title: "Like",
                  icon: FontAwesomeIcons.thumbsUp,
                  onTap: () {
                    setState(() {
                      isLiked = !isLiked;
                      print('select isLiked $isLiked');
                    });
                    widget.onLike!(isLiked);
                  }),
              buildActionMess(title: "Hide", icon: FontAwesomeIcons.eyeSlash, onTap: () {}),
              buildActionMess(
                  title: "Delete",
                  icon: FontAwesomeIcons.trashCan,
                  onTap: () {
                    widget.onDelete!();
                  })
            ]),
          ),
        if (checkTypeChat()) const SizedBox(height: 18.0)
      ],
    );
  }

  void handlePinMessage(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Center(
        child: CupertinoAlertDialog(
          content: const Text('Bạn có muốn ghim tin này không', style: TextStyle(fontSize: 16)),
          actions: [
            TextButton(
                onPressed: () {
                  setState(() {
                    isPin = !isPin;
                    // ChatPageChild.pinnedMessageIndex = widget.index;
                  });
                  widget.onTap!();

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
  }

  // isCustomerSend(BuildContext context, bool isSendByUser, String idKey, int id, String datetime, int index, BaseMessenger chat) {
  //   return ChatBubbleCustomer(
  //     chat: chat,
  //     onDelete: widget.onDelete,
  //     datetime: datetime,
  //     onLike: (data) {
  //       widget.onLike!(data);
  //       print('data like cus $data');
  //     },
  //     isPin: isPin,
  //     index: index,
  //     idKey: idKey,
  //     id: id,
  //     onTap: widget.onTap,
  //     onHide: widget.onHide,
  //   );
  // }
  //
  Widget isCustomerSend(BuildContext context, bool isSendByUser, String idKey, int id, String datetime, int index, BaseMessenger chat) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        // if (!isSendByUser)
        GestureDetector(
            onTap: () {
              ArgInforContact data = ArgInforContact(id: widget.id, tContact: TypeContact.fromChat, idKey: widget.idKey);
              Navigator.pushNamed(context, RoutePaths.screen_inforContact, arguments: data);
            },
            child: Container(
                padding: const EdgeInsets.only(right: 8),
                child: (widget.chat.avatar.isEmpty || !widget.chat.avatar.contains('http'))
                    ? const SizedBox.square(dimension: 30.0, child: CircleAvatar(backgroundImage: AssetImage('assets/images/userunknow.png')))
                    : CircleAvatar(radius: 14.0, backgroundImage: CachedNetworkImageProvider(widget.chat.avatar)))),
        Stack(children: [
          buildContentMessageView(chat, isSendByUser, id, datetime, index, enablePadding: true),
          if (chat.image.length >= 2)
            Positioned(
                right: 0,
                top: 5.0,
                child: CircleAvatar(
                    maxRadius: 15.0,
                    backgroundColor: Colors.blue,
                    child: Text('+${chat.image.length - 1}', style: const TextStyle(color: kWhiteColor, fontSize: 12))))
        ]),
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
                                        setState(() {
                                          isPin = !isPin;
                                        });
                                        widget.onTap!();
                                        Navigator.of(context).pop();
                                      },
                                      child: const Text("OK")),
                                  TextButton(
                                      onPressed: () {
                                        Navigator.of(context).pop();
                                      },
                                      child: const Text("Cancel"))
                                ])));
                  },
                  child: const Icon(FontAwesomeIcons.thumbtack, color: Colors.redAccent, size: 18.0))),
      ]),
      const SizedBox(width: 10.0),
      if (checkTypeChat())
        Container(
            padding: const EdgeInsets.only(left: 20, top: 10.0, bottom: 10.0),
            child: Row(children: [
              buildActionMess(
                  title: "Like",
                  icon: FontAwesomeIcons.thumbsUp,
                  onTap: () {
                    setState(() {
                      isLiked = !isLiked;
                      print('select isLiked $isLiked');
                    });
                    widget.onLike!(isLiked);
                  }),
              buildActionMess(
                  title: "Hide",
                  icon: FontAwesomeIcons.eyeSlash,
                  onTap: () {
                    setState(() {
                      isHided = !isHided;
                      print('select isHide ${widget.chat}');
                      log('onHide');
                      widget.onHide;
                    });
                  }),
              buildActionMess(
                  title: "Message",
                  icon: FontAwesomeIcons.message,
                  onTap: () {
                    Navigator.pushNamed(context, RoutePaths.screen_chatDetail,
                        arguments: ArgChatDetail(
                            flag: 0,
                            newChats: [],
                            avatar: chat.avatar,
                            countNewChat: 0,
                            idChat: chat.id,
                            chats: ChatMessage(
                                name: chat.name,
                                channel: 'facebook',
                                id_page: chat.pageId,
                                groupid: 2,
                                //v3/chat/chatdetail-key/8655603491146884_101746899240033
                                id_key: "${chat.userId}_${chat.pageId}" //136806009101136_841892310715510
                                ),
                            idKey: widget.chat.idKey));
                  }),
              buildActionMess(
                  title: "Delete",
                  icon: FontAwesomeIcons.trashCan,
                  onTap: () {
                    widget.onDelete!();
                    log('deletee');
                  })
            ]))
    ]);
  }

  InkWell buildActionMess({String title = '', IconData? icon = Icons.add, double size = 12, Function? onTap}) {
    return InkWell(
        borderRadius: BorderRadius.circular(12),
        child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Icon(icon, size: size, color: Colors.black45),
              const SizedBox(width: 2),
              Text(isTitleHide(title), style: TextStyle(color: Colors.blue.shade500, fontSize: 12.0))
            ])),
        onTap: () => onTap!());
  }

  //setState Button facebook
  String isTitleHide(String title) {
    if (title == 'Hide') {
      return (!isHided) ? "Hide" : "Unhide";
    } else if (title == 'Like') {
      return (isLiked) ? "Unlike" : "Like";
    } else {
      return title;
    }
  }

  // ignore: unused_element
  bool _isSenderMe(int rep) => (rep == 1) ? true : false;

  // check is Image
  bool isImage({required String fileName}) {
    print('fileName isImage $fileName');
    String ext = fileName.split('.').last;
    if (fileName.contains('jpg') || fileName.contains('png') || fileName.contains('jpeg') || fileName.contains('token')) {
      return true;
    } else {
      return false;
    }
  }

  Widget buildContentMessageView(BaseMessenger baseMessenger, bool isSendByUser, int id, String datetime, int index, {bool enablePadding = false}) {
    if (baseMessenger.image.isNotEmpty && baseMessenger.link == '' && baseMessenger.image.first != '') {
      var size = SizeScreen.maxWidth;
      print("BUILD MESSAGE IMGGGG------------ ${baseMessenger.photo}");
      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
        Container(
          constraints: BoxConstraints(maxWidth: enablePadding ? size * 0.6 : 200.0, minWidth: 180),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Wrap(children: [
              for (var item in baseMessenger.image)
                if (!baseMessenger.image.toString().contains('null'))
                  (isImage(fileName: item.split('/').last) || item.contains("zalo-api.zadn.vn/api/emoticon"))
                      ? Padding(
                          padding: EdgeInsets.only(right: enablePadding ? 8.0 : 0),
                          child: ImageMessage(
                            image: item,
                            dateTime: datetime,
                            name: baseMessenger.name,
                            sender: isSendByUser,
                          ),
                        )
                      : DocsMessage(
                          linkFile: item,
                          // fileName: "Tai-lieu-pm.file",
                          fileName: baseMessenger.photo,
                          message: baseMessenger,
                          isSender: _isSenderMe(baseMessenger.reply),
                        )

              // fc.iconFile(item.split('.').last, item)
            ]),
          ),
        ),
        const SizedBox(height: 6.0),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextMessage(
                message: baseMessenger,
                idKey: widget.idKey,
                datetime: datetime,
                id: id,
                isSender: isSendByUser,
                name: widget.chat.name,
                image: !true),
            // if (kDebugMode) Text(widget.index.toString()),
          ],
        )
      ]);
    } else {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextMessage(message: baseMessenger, idKey: widget.idKey, datetime: datetime, id: id, isSender: isSendByUser, name: widget.chat.name),
          if (kDebugMode) Text(widget.index.toString())
        ],
      );
    }
  }
}

class ImageMessage extends StatelessWidget {
  const ImageMessage({Key? key, required this.image, required this.dateTime, required this.name, required this.sender}) : super(key: key);

  final String dateTime;
  final String image;
  final String name;
  final bool sender;

  @override
  Widget build(BuildContext context) {
    // var size = MediaQuery.of(context).size;
    String uriImage = '';
    // var parseImageToUri = '';
    // var parseString;
    // // var day = DateCommon.convertTimeStampToDay(message.datecreate);
    // // var month = DateCommon.convertTimeStampToMonth(message.datecreate);
    // // var year = DateCommon.convertTimeStampToYears(message.datecreate);
    // if (image is FacebookMessenger) {
    //   // var m = image as FacebookMessenger;
    //   // parseString = m.linkImages; //linkimages
    // } else {
    //   // parseString = "";
    // }
    // if (parseString == null || parseString.isEmpty || parseString == "") {
    //   // uriImage = image;
    // } else {
    //   // String? convertString = parseString.substring(1, parseString.length - 1);
    //   // String result = convertString!.replaceAll("\"", "");
    //   // uriImage = image;
    //   // uriImage = '$uri_server_image${message.groupid}/$year/$month/$day/$result';
    // }
    log('image infor ${image} name $name');
    return Hero(
      tag: image,
      child: NetworkImageHandlerViewer(
        imageURL: image,
        name: name,
        dateTime: dateTime,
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
    var size = MediaQuery.of(context).size;
    return Center(
      child: Container(
        padding: message?.message != '' ? const EdgeInsets.all(10) : const EdgeInsets.all(0),
        constraints: BoxConstraints(
          maxWidth: size.width * 0.5,
          minWidth: size.width * 0.01,
        ),
        decoration: BoxDecoration(
            border: Border.all(color: !isSender ? Colors.grey.withOpacity(0.5) : Colors.grey.withOpacity(0.5), width: 0.3),
            borderRadius: isSender
                ? const BorderRadius.only(topLeft: Radius.circular(12.0), topRight: Radius.circular(15.0), bottomLeft: Radius.circular(12.0))
                : const BorderRadius.only(topRight: Radius.circular(12.0), topLeft: Radius.circular(15.0), bottomRight: Radius.circular(12.0)),
            color: isSender ? kThemeApp.withOpacity(0.25) : Colors.white.withOpacity(0.7)),
        child: _buildContentTextMessage(message, isSender, name, context, id, datetime),
      ),
    );
  }

  Widget _buildContentTextMessage(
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
                : null,
            child: Text((name), style: TextStyle(fontSize: 13.0, fontWeight: FontWeight.w400, color: sender ? Colors.green : Colors.red[400]))),
        const SizedBox(height: 5.0),
        if (image)
          Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
            for (var item in content.image) ImageMessage(image: item, name: name, sender: sender, dateTime: datetime),
            const SizedBox(height: 10)
          ]),
        message!.message.isEmpty ? const Text('Sorry, invalid data') : SelectableText(ShowHideInfo.maskPhoneAndEmail(content.message)),
        const SizedBox(height: 8.0),
        Text(DateCommon.convertTimeStampToDMHM(int.parse(datetime)), style: const TextStyle(fontSize: 8, color: Colors.grey))
      ]);
    }
  }
}

class DocsMessage extends StatefulWidget {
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
  State<DocsMessage> createState() => _DocsMessageState();
}

class _DocsMessageState extends State<DocsMessage> {
  @override
  Widget build(BuildContext context) {
    log('docmess ${widget.message}');
    String ext = widget.fileName.split('.').last;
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
        assetString = 'assets/icon/ppt.svg';
        break;
      case 'xlsx':
      case 'xls':
        assetString = 'assets/icon/excel.svg';
        break;
      default:
        assetString = 'assets/icon/emptyData.svg';
        break;
    }
    print('assetString $ext');
    Size size = MediaQuery.of(context).size;
    return Container(
        padding: const EdgeInsets.all(10),
        constraints: BoxConstraints(maxWidth: size.width * 0.5, minWidth: size.width * 0.01),
        decoration: BoxDecoration(
            border: Border.all(color: !widget.isSender ? Colors.grey.withOpacity(0.5) : Colors.grey.withOpacity(0.5), width: 0.3),
            borderRadius: widget.isSender
                ? const BorderRadius.only(topLeft: Radius.circular(12.0), topRight: Radius.circular(15.0), bottomLeft: Radius.circular(12.0))
                : const BorderRadius.only(topRight: Radius.circular(12.0), topLeft: Radius.circular(15.0), bottomRight: Radius.circular(12.0)),
            color: widget.isSender ? kThemeApp.withOpacity(0.25) : Colors.white.withOpacity(0.7)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          GestureDetector(
            onTap: widget.isSender == false
                ? () {
                    ArgInforContact data = ArgInforContact(id: widget.message.id, tContact: TypeContact.fromChat, idKey: widget.message.idKey);
                    Navigator.pushNamed(context, RoutePaths.screen_inforContact, arguments: data);
                  }
                : () {},
            child: Text(
              widget.message.name,
              style: TextStyle(fontSize: 11.0, fontWeight: FontWeight.w400, color: widget.isSender ? kBlueColor : Colors.red[400]),
            ),
          ),
          const SizedBox(height: 5.0),
          InkWell(
              onTap: () async {
                SipCubit.instance.isOpenInFile = true;
                // await openFile(context, name: fileName, url: linkFile, fileName: fileName);
                final file = await DownLoadService.downloadFile(widget.linkFile, widget.fileName);

                if (file == null) {
                  if (mounted) {
                    MySnackBar.showSnackBar(context, title: translation(context).notifyCanOpenFile, color: kredAccent);
                  }
                } else {
                  OpenFile.open(file.path);
                }
              },
              child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                SvgPicture.asset(
                  assetString,
                  width: 30,
                  height: 30,
                  color: assetString.contains('emptyData') ? Colors.grey : null,
                ),
                const SizedBox(width: 8.0),
                Expanded(child: Text(widget.fileName))
              ])),
          const SizedBox(height: 8.0),
          Text(DateCommon.convertTimeStampToDMHM(widget.message.datecreate), style: const TextStyle(fontSize: 10)),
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
    bool existsFile = File(file.path).existsSync();
    try {
      if (!existsFile) {
        final response = await Dio()
            .get(url, options: Options(responseType: ResponseType.bytes, followRedirects: false, receiveTimeout: const Duration(milliseconds: 0)));
        final raf = file.openSync(mode: FileMode.write);
        raf.writeFromSync(response.data);
        await raf.close();
      }
      print('existsFile $existsFile');
      return file;
    } catch (e) {
      return null;
    }
  }
}

// ignore: must_be_immutable
class NetworkImageHandlerViewer extends StatefulWidget {
  final String imageURL;
  final String dateTime;
  final String name;
  final bool sender;
  bool errorFoundInImageLoad = false;

  NetworkImageHandlerViewer({
    Key? key,
    required this.imageURL,
    required this.name,
    required this.dateTime,
    required this.sender,
  }) : super(key: key);

  @override
  _NetworkImageHandlerViewerState createState() => _NetworkImageHandlerViewerState();
}

class _NetworkImageHandlerViewerState extends State<NetworkImageHandlerViewer> {
  bool canOpenImage = true;

  bool isImage({required String fileName}) {
    // String ext = fileName.split('.').last;
    if (fileName.contains('token')) {
      return true;
    } else {
      return false;
    }
  }

  late bool isPicture;
  bool isEmojiZalo() => widget.imageURL.contains('zalo-api.zadn.vn/api/emoticon');
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    isPicture = isImage(fileName: widget.imageURL) ? true : false;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: canOpenImage
            ? () async {
                File fileName = File('');
                if (!isPicture) {
                  fileName = await DownLoadService.downloadFile(widget.imageURL, widget.imageURL.split('/').last);
                  print('haha2 ${fileName.lastModifiedSync()}');
                }
                if (mounted) {
                  Navigator.push(context, CupertinoPageRoute(
                    builder: (context) {
                      return ImageMore(
                        src: !isPicture ? fileName.path : widget.imageURL,
                        name: !isPicture ? fileName.path.split('/').last : widget.imageURL,
                        tag: widget.imageURL,
                        offline: isPicture ? false : true,
                      );
                    },
                  ));
                }
              }
            : null,
        child: Column(
          crossAxisAlignment: widget.sender ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            // Padding(
            //     padding: const EdgeInsets.only(bottom: 5.0, right: 5.0),
            //     child: Text((widget.name), style: TextStyle(fontSize: 13.0, fontWeight: FontWeight.w400, color: widget.sender ? Colors.green : Colors.red[400]))),
            Container(
              height: isEmojiZalo() ? 140.0 : 250.0,
              width: isEmojiZalo() ? 140.0 : 180.0,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
              decoration:
                  BoxDecoration(borderRadius: BorderRadius.circular(18), color: isEmojiZalo() ? Colors.transparent : kThemeApp.withOpacity(0.2)),
              child: Column(
                children: [
                  Row(children: [
                    Expanded(
                        child: Text(widget.name,
                            maxLines: 1,
                            style: TextStyle(fontSize: 13.0, fontWeight: FontWeight.w400, color: widget.sender ? Colors.green : Colors.red[400])))
                  ]),
                  const SizedBox(height: 4),
                  Expanded(
                    child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: SizedBox(
                            child: Image.network(
                          widget.imageURL,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return const Center(
                              child: CupertinoActivityIndicator(
                                  // value: loadingProgress.expectedTotalBytes != null
                                  //     ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                  //     : null,
                                  ),
                            );
                          },
                          fit: BoxFit.cover,
                          cacheHeight: 800,
                          cacheWidth: 700,
                        )
                            // child: CachedNetworkImage(
                            //     errorWidget: (context, url, error) {
                            //       canOpenImage = false;
                            //       log('image error ${widget.imageURL}');
                            //       return Center(
                            //           child: Column(mainAxisSize: MainAxisSize.min, children: [
                            //         Text(translation(context).errorImage, textAlign: TextAlign.center),
                            //         Image.asset('assets/images/emptydata.png', width: 50, height: 50)
                            //       ]));
                            //     },
                            //     placeholder: (context, url) => const CupertinoActivityIndicator(),
                            //     imageUrl: widget.imageURL,
                            //     fit: BoxFit.cover
                            )),
                  ),
                  const SizedBox(height: 4.0),
                  Row(
                    children: [
                      Text(DateCommon.convertTimeStampToDMHM(int.parse(widget.dateTime)), style: const TextStyle(fontSize: 8, color: Colors.grey)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ));
  }
}
