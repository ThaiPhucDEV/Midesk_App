import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:intl/intl.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/model/chat/MessageDetail.dart';
import 'package:midesk/utils/date_common.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:html/dom.dart' as dom;

class MessageView extends StatelessWidget {
  final BaseMessenger chat;

  MessageView({
    Key? key,
    required this.chat,
  }) : super(key: key);
  final f = DateFormat('hh:mm a');

  @override
  Widget build(BuildContext context) {
    if (chat.id == null) {
      return Center(
          child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Text(
          chat.message,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ));
    }
    PreferenceUtils.init();
    bool isSendByUser = _isSenderMe(chat.reply);

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Padding(
        padding: const EdgeInsets.only(top: kDefaultPadding),
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 15.0),
            child: Text(
              DateCommon.dateTime(chat.datecreate).toString(),
              style: const TextStyle(fontSize: 10),
            ),
          ),
          Align(
            alignment:
                isSendByUser ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              margin: const EdgeInsets.fromLTRB(8, 4, 8, 0),
              child: Column(
                crossAxisAlignment: isSendByUser
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  //===========================================================
                  Text(
                    (chat.name ?? ''),
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!isSendByUser)
                        Container(
                          padding: const EdgeInsets.only(right: 8),
                          child: const CircleAvatar(
                            radius: 20,
                            backgroundImage:
                                AssetImage("assets/images/userunknow.png"),
                          ),
                        ),
                      buildContentMessage(chat, isSendByUser),
                    ],
                  ),
                  const SizedBox(height: 4),
                ],
              ),
            ),
          ),
        ]),
      ),
    );
  }

  // ignore: unused_element
  bool _isSenderMe(int rep) {
    if (rep == 1) {
      return true;
    } else {
      return false;
    }
    // ignore: dead_code
    return false;
  }

  buildContentMessage(BaseMessenger chatMessage, bool isSendByUser) {
    if (chatMessage.item == "image") {
      return ImageMessage(message: chatMessage);
    } else {
      return TextMessage(message: chatMessage, isSender: isSendByUser);
    }
  }
}

class ImageMessage extends StatelessWidget {
  const ImageMessage({Key? key, required this.message}) : super(key: key);

  final BaseMessenger message;
  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;
    String? uriImage;
    var parseImageToUri = '';
    var parseString;
    var day = DateCommon.convertTimeStampToDay(message.datecreate);
    var month = DateCommon.convertTimeStampToMonth(message.datecreate);
    var year = DateCommon.convertTimeStampToYears(message.datecreate);
    if (message is FacebookMessenger) {
      var m = message as FacebookMessenger;
      parseString = m.linkImages; //linkimages
    } else {
      parseString = "";
    }

    if (parseString == null || parseString.isEmpty || parseString == "") {
      uriImage = "https://demofree.sirv.com/nope-not-here.jpg";
    } else {
      String? convertString = parseString.substring(1, parseString.length - 1);
      String result = convertString!.replaceAll("\"", "");
      uriImage =
          '$uri_server_image${message.groupid}/$year/$month/$day/$result';
    }

    return NetworkImageHandlerViewer(imageURL: uriImage);
  }
}

class TextMessage extends StatelessWidget {
  const TextMessage({Key? key, this.message, required this.isSender})
      : super(key: key);

  final BaseMessenger? message;
  final bool isSender;
  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;
    return Container(
      padding: const EdgeInsets.all(10),
      constraints: BoxConstraints(
        maxWidth: size.width * 0.5,
        minWidth: size.width * 0.01,
      ),
      decoration: BoxDecoration(
          borderRadius: isSender
              ? const BorderRadius.only(
                  topLeft: Radius.circular(12.0),
                  topRight: Radius.circular(20.0),
                  bottomLeft: Radius.circular(12.0))
              : const BorderRadius.only(
                  topRight: Radius.circular(12.0),
                  topLeft: Radius.circular(20.0),
                  bottomRight: Radius.circular(12.0)),
          color: isSender
              ? Colors.blue
              : const Color.fromARGB(255, 222, 222, 222)),
      child: message!.message.isEmpty
          ? (Text(
              "Unknown",
              style: TextStyle(color: isSender ? Colors.white : Colors.black),
            ))
          : _buildContentMessage(message!.message, isSender),
    );
  }

  _buildContentMessage(String? content, bool sender) {
    if (content!.startsWith('<b>')) {
      return Html(
        data: content,
      );
    } else {
      return Text(
        content,
        style: TextStyle(color: sender ? Colors.white : Colors.black),
        softWrap: true,
      );
    }
  }
}

// ignore: must_be_immutable
class NetworkImageHandlerViewer extends StatefulWidget {
  final String imageURL;
  bool errorFoundInImageLoad = false;
  NetworkImageHandlerViewer({Key? key, required this.imageURL})
      : super(key: key);

  @override
  _NetworkImageHandlerViewerState createState() =>
      _NetworkImageHandlerViewerState();
}

class _NetworkImageHandlerViewerState extends State<NetworkImageHandlerViewer> {
  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(4.0),
          constraints: BoxConstraints(
            maxWidth: size.width * 0.5,
            minWidth: size.width * 0.01,
          ),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
          child: (widget.errorFoundInImageLoad)
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Unable To Fetch Image",
                    ),
                    IconButton(
                      iconSize: 40,
                      onPressed: () {
                        setState(() {
                          if (mounted) {
                            print("reloading image again");
                            setState(() {
                              widget.errorFoundInImageLoad = false;
                            });
                          }
                        });
                      },
                      icon: const Icon(Icons.refresh),
                    ),
                    const Text(
                      "Tap Refresh Icon To Reload!!!",
                    ),
                  ],
                )
              : Image.network(
                  widget.imageURL,
                  fit: BoxFit.fill,
                  loadingBuilder: (context, child, loadingProgress) =>
                      (loadingProgress == null)
                          ? child
                          : const Center(
                              child: CircularProgressIndicator(),
                            ),
                  errorBuilder: (context, error, stackTrace) {
                    Future.delayed(
                      const Duration(milliseconds: 0),
                      () {
                        if (mounted) {
                          setState(() {
                            widget.errorFoundInImageLoad = true;
                          });
                        }
                      },
                    );
                    return const Text('Your error widget...');
                  },
                ),
        ),
        const SizedBox(height: 25),
      ],
    );
  }
}
