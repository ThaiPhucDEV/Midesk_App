import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/service/socket/socket_service.dart';
import 'package:midesk/model/chat/Message.dart';
import 'package:midesk/util/date_untils.dart';
import 'package:midesk/util/preference_utils.dart';
import 'dart:convert';
import 'package:dio/dio.dart';

class MessageView extends StatelessWidget {
  final Message chat;
  MessageView({Key? key, required this.chat}) : super(key: key);
  final f = DateFormat('hh:mm a');

  @override
  Widget build(BuildContext context) {
    print(chat);
    if (chat.id == null) {
      return Center(
          child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Text(
          chat.message ?? '',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ));
    }
    PreferenceUtils.init();
    Map<String, dynamic>? userMap =
        jsonDecode(PreferenceUtils.getString("profile")!);
    var user = User.fromJson(userMap!);
    int? agent_id = user.data_user?.agent_id!;
    var size = MediaQuery.of(context).size;
    // ignore: unrelated_type_equality_checks
    bool isSendByUser = _isSenderMe(chat.reply!);

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Padding(
        padding: const EdgeInsets.only(top: kDefaultPadding),
        child: Align(
          alignment:
              isSendByUser ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.fromLTRB(8, 4, 8, 0),
            child: Column(
              crossAxisAlignment: isSendByUser
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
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
                      const Padding(
                        padding: EdgeInsets.only(right: 8),
                        child: CircleAvatar(
                          radius: 20,
                          backgroundImage:
                              AssetImage("assets/images/user_2.png"),
                        ),
                      ),
                    buildContentMessage(chat, isSendByUser),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  DateUntils.readTimestamp(chat.datecreate!),
                  style: const TextStyle(fontSize: 10),
                )
              ],
            ),
          ),
        ),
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

  buildContentMessage(Message chatMessage, bool isSendByUser) {
    if (chatMessage.item == "image") {
      return ImageMessage(message: chatMessage);
    } else {
      return TextMessage(message: chatMessage, isSender: isSendByUser);
    }
  }
}

class ImageMessage extends StatelessWidget {
  const ImageMessage({Key? key, required this.message}) : super(key: key);

  final Message message;
  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;

    // var parseImageToUri = '';
    // var day = DateUntils.convertTimeStampToDay(message.datecreate!);
    // var month = DateUntils.convertTimeStampToMonth(message.datecreate!);
    // var year = DateUntils.convertTimeStampToYears(message.datecreate!);
    // String? parseString = message.url!;
    // String? converToString = parseString.substring(1, parseString.length - 1);
    // String? convertString = converToString.substring(1, parseString.length - 1);
    // var uriImage = uri_server_image +
    //     message.groupid!.toString() +
    //     '/' +
    //     year +
    //     '/' +
    //     month +
    //     '/' +
    //     day +
    //     '/' +
    //     convertString;
    // print(
    //     "\n\n============================= URL ===========================================\n\n");
    // print(uriImage);
    return Container(
      padding: const EdgeInsets.all(10),
      constraints: BoxConstraints(
        maxWidth: size.width * 0.5,
        minWidth: size.width * 0.01,
      ),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
      child: Image.network(
        'https://upload.wikimedia.org/wikipedia/vi/3/3f/Batman_V_Superman_Dawn_Of_Justice.jpg',
        fit: BoxFit.fill,
      ),
    );
  }
}

class TextMessage extends StatelessWidget {
  const TextMessage({Key? key, this.message, required this.isSender})
      : super(key: key);

  final Message? message;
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
          borderRadius: BorderRadius.circular(12),
          color: isSender
              ? Colors.blue
              : const Color.fromARGB(255, 192, 192, 192)),
      child: Text(
        message?.message ?? 'none',
        style: const TextStyle(color: Colors.white),
        softWrap: true,
      ),
    );
  }
}
