import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:intl/intl.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/contact_bloc/cubit/contact_cubit.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/main.dart';
import 'package:midesk/model/chat/MessageDetail.dart';
import 'package:midesk/screen/home_screen/bottomNav/customer/screen_profile.dart';
import 'package:midesk/screen/navigation/Argument/agrument.dart';
import 'package:midesk/utils/date_common.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:html/dom.dart' as dom;

import '../../../navigation/router.dart';

class MessageView extends StatelessWidget {
  String idKey;
  String datetime;
  BaseMessenger chat;
  int id;
  MessageView(
      {Key? key,
      required this.id,
      required this.chat,
      this.idKey = '',
      this.datetime = ''})
      : super(key: key);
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
    bool isSendByUser = _isSenderMe(chat.reply);

    return GestureDetector(
        onLongPress: () {
          //FocusScope.of(context).unfocus();

          showDialog(
              context: context,
              builder: (context) {
                return Dialog(
                    backgroundColor:
                        chat.reply == 0 ? kWhiteColor : 'D5F1FF'.HexToColor(),
                    shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(20.0)),
                        side: BorderSide(color: Colors.blue)),
                    child: Padding(
                        padding: const EdgeInsets.all(14.0),
                        child: SingleChildScrollView(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                              Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(chat.name,
                                        style: TextStyle(
                                            color: chat.reply == 0
                                                ? Colors.red
                                                : Colors.blue)),
                                    GestureDetector(
                                        onTap: () => Navigator.pop(context),
                                        child: const Icon(Icons.close,
                                            color: Colors.red))
                                  ]),
                              const SizedBox(height: 10.0),
                              chat.message.contains('<')
                                  ? HtmlWidget(chat.message)
                                  : SelectableText(chat.message),
                              const SizedBox(
                                height: 10,
                              ),
                              Text(
                                  DateCommon.convertTimeStampToDMHM(
                                      int.parse(chat.datecreate.toString())),
                                  style: const TextStyle(fontSize: 10))
                            ]))));
              });
        },
        child: (chat.reply != 2)
            ? Column(children: [
                Align(
                    alignment: isSendByUser
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        child: Column(
                            crossAxisAlignment: isSendByUser
                                ? CrossAxisAlignment.end
                                : CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 10),
                              (!isSendByUser)
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                          // if (!isSendByUser)
                                          GestureDetector(
                                              onTap: () {
                                                ArgInforContact data =
                                                    ArgInforContact(
                                                        id: id,
                                                        tContact: typeContact
                                                            .fromChat,
                                                        idKey: idKey);
                                                Navigator.pushNamed(
                                                    context,
                                                    RoutePaths
                                                        .screen_inforContact,
                                                    arguments: data);
                                              },
                                              child: Container(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          right: 8),
                                                  child: CircleAvatar(
                                                      radius: 14.0,
                                                      backgroundImage:
                                                          CachedNetworkImageProvider(
                                                              chat.avatar)))),
                                          buildContentMessage(
                                              chat, isSendByUser, id, datetime)
                                        ])
                                  : Row(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                          buildContentMessage(
                                              chat, isSendByUser, id, datetime),
                                          // if (!isSendByUser)
                                          // Container(
                                          //   padding: const EdgeInsets.only(left: 8),
                                          //   child: const CircleAvatar(
                                          //     radius: 14.0,
                                          //     backgroundImage: AssetImage(
                                          //         "assets/images/userunknow.png"),
                                          //   ),
                                          // ),
                                        ]),
                              const SizedBox(height: 4.0)
                            ])))
              ])
            : Container(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                alignment: Alignment.center,
                child: HtmlWidget(chat.message,
                    textStyle: const TextStyle(
                        fontSize: (12.0),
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

  buildContentMessage(
      BaseMessenger chatMessage, bool isSendByUser, int id, String datetime) {
    if (chatMessage.item == "image") {
      return ImageMessage(message: chatMessage);
    } else {
      return TextMessage(
        message: chatMessage,
        idKey: idKey,
        datetime: datetime,
        id: id,
        isSender: isSendByUser,
        name: chat.name,
      );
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
      // parseString = m.linkImages; //linkimages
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
  String idKey;
  int id;
  TextMessage(
      {Key? key,
      this.message,
      this.idKey = '',
      required this.isSender,
      required this.datetime,
      required this.id,
      required this.name})
      : super(key: key);

  final BaseMessenger? message;
  final bool isSender;
  final String name;
  String datetime;
  @override
  Widget build(BuildContext context) {
    late ContactsCubit cubit;
    var size = MediaQuery.of(context).size;
    return Container(
      padding: const EdgeInsets.all(10),
      constraints: BoxConstraints(
        maxWidth: size.width * 0.5,
        minWidth: size.width * 0.01,
      ),
      decoration: BoxDecoration(
          border: Border.all(
              color: isSender ? Colors.grey : Colors.blue, width: 0.5),
          borderRadius: isSender
              ? const BorderRadius.only(
                  topLeft: Radius.circular(12.0),
                  topRight: Radius.circular(15.0),
                  bottomLeft: Radius.circular(12.0))
              : const BorderRadius.only(
                  topRight: Radius.circular(12.0),
                  topLeft: Radius.circular(15.0),
                  bottomRight: Radius.circular(12.0)),
          color: isSender ? 'D5F1FF'.HexToColor() : Colors.white),
      child: _buildContentMessage(
          message!.message, isSender, name, context, id, datetime),
    );
  }

  _buildContentMessage(
    String? content,
    bool sender,
    String name,
    BuildContext context,
    int id,
    String datetime,
  ) {
    if (content!.contains('<')) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: sender == false
                ? () {
                    ArgInforContact data = ArgInforContact(
                        id: id, tContact: typeContact.fromChat, idKey: idKey);
                    Navigator.pushNamed(context, RoutePaths.screen_inforContact,
                        arguments: data);
                  }
                : () {},
            child: Text(
              (name),
              style: TextStyle(
                  fontSize: 11.0,
                  fontWeight: FontWeight.w400,
                  color: sender ? k03A9F4 : Colors.red[400]),
            ),
          ),
          const SizedBox(
            height: 5.0,
          ),
          message!.message.isEmpty
              ? const Text('Sorry, invalid data')
              : HtmlWidget(content ?? 'Invalid data'),
          const SizedBox(height: 8.0),
          Text(DateCommon.convertTimeStampToDMHM(int.parse(datetime)),
              style: const TextStyle(fontSize: 10))
        ],
      );
    } else {
      return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
                onTap: sender == false
                    ? () {
                        ArgInforContact data = ArgInforContact(
                            id: id,
                            tContact: typeContact.fromChat,
                            idKey: idKey);
                        Navigator.pushNamed(
                            context, RoutePaths.screen_inforContact,
                            arguments: data);
                      }
                    : () {},
                child: Text((name),
                    style: TextStyle(
                        fontSize: 11.0,
                        fontWeight: FontWeight.w400,
                        color: sender ? k03A9F4 : Colors.red[400]))),
            const SizedBox(height: 5.0),
            message!.message.isEmpty
                ? const Text('Sorry, invalid data')
                : SelectableText(content ?? 'Invalid data'),
            const SizedBox(height: 8.0),
            Text(DateCommon.convertTimeStampToDMHM(int.parse(datetime)),
                style: const TextStyle(fontSize: 8, color: Colors.grey))
          ]);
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
