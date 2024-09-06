import 'dart:developer';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../../../model/chat/ChatMessage.dart';
import '../../../../../model/chat/MessageDetail.dart';
import '../../../../home_screen/bottomNav/customer/screen_profile.dart';
import '../../../../navigation/Argument/agrument.dart';
import '../../../../navigation/router.dart';
import '../../chat/message_view.dart';

//ignore: must_be_immutable
class ChatBubble extends StatefulWidget {
  ChatBubble({
    super.key,
    required this.chat,
    this.idKey = '',
    this.id = 0,
    this.datetime = '',
    this.index = 0,
    this.isPin = false,
    this.onTap,
    this.onLike,
    this.onDelete,
  });
  bool isPin;
  Function? onTap;
  Function? onLike;
  Function? onDelete;
  String idKey;
  BaseMessenger chat;
  int id;
  String datetime;
  int index;

  @override
  State<ChatBubble> createState() => _ChatBubbleState();
}

class _ChatBubbleState extends State<ChatBubble> {
  bool isHided = false;
  bool isLiked = false;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    isHided = widget.chat.isHidden == 1 ? true : false; //hide =1 / unhide =0
    isLiked = widget.chat.isLike == 1 ? true : false;
  }

  bool _isSenderMe(int rep) => (rep == 1) ? true : false;
  @override
  Widget build(BuildContext context) {
    isHided = widget.chat.isHidden == 1 ? true : false; //hide =1 / unhide =0
    isLiked = widget.chat.isLike == 1 ? true : false;
    return StatefulBuilder(
      builder: (context, setState) => Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (widget.isPin)
              RotationTransition(
                turns: const AlwaysStoppedAnimation(45 / 360),
                child: InkResponse(
                  radius: 18,
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => Center(
                        child: CupertinoAlertDialog(
                          content: const Text('Bạn có muốn ghim tin này không', style: TextStyle(fontSize: 16)),
                          actions: [
                            TextButton(
                                onPressed: () {
                                  setState(() {
                                    widget.isPin = !widget.isPin;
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
                  },
                  child: const Icon(FontAwesomeIcons.thumbtack, color: Colors.redAccent, size: 18.0),
                ),
              ),
            const SizedBox(width: 10.0),
            buildContentMessage(widget.chat, widget.chat.reply == 1 ? true : false, widget.id, widget.datetime, widget.index),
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
      ),
    );
  }

  bool isImage({required String fileName}) {
    String ext = fileName.split('.').last;
    if (fileName.contains('token')) {
      return true;
    } else {
      return false;
    }
  }

  String isTitleHide(String title) {
    if (title == 'Hide') {
      return (isHided) ? "Unhide" : "Hide";
    } else if (title == 'Like') {
      return (isLiked) ? "Unlike" : "Like";
    } else {
      return title;
    }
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

  bool checkTypeChat() {
    bool isTypeComment = widget.chat.type == 'comment';
    return isTypeComment;
  }

  Widget buildContentMessage(BaseMessenger baseMessenger, bool isSendByUser, int id, String datetime, int index) {
    if (baseMessenger.image.isNotEmpty && baseMessenger.link == '' && baseMessenger.image.first != '') {
      print("BUILD MESSAGE IMGGGG------------");
      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
        Row(children: [
          for (var item in baseMessenger.image)
            if (!baseMessenger.image.toString().contains('null'))
              (isImage(fileName: item.split('/').last) || item.contains("zalo-api.zadn.vn/api/emoticon"))
                  ? ImageMessage(
                      image: item,
                      dateTime: datetime,
                      name: baseMessenger.name,
                      sender: isSendByUser,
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
            if (kDebugMode) Text(widget.index.toString()),
          ],
        )
      ]);
    } else {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextMessage(
              message: baseMessenger,
              idKey: widget.idKey,
              datetime: datetime,
              id: id,
              isSender: widget.chat.reply == 1 ? true : false,
              name: widget.chat.name),
          if (kDebugMode) Text(widget.index.toString())
        ],
      );
    }
  }
}
