import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/service/socket/socket_service.dart';
import 'package:midesk/model/chat/Message.dart';
import 'package:midesk/util/preference_utils.dart';
import 'dart:convert';
import 'package:dio/dio.dart';

class MessageView extends StatelessWidget {
  final Message chat;
  MessageView({Key? key, required this.chat}) : super(key: key);
  final f = DateFormat('hh:mm a');

  @override
  Widget build(BuildContext context) {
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
    return Padding(
      padding: const EdgeInsets.only(top: kDefaultPadding),
      child: Align(
        alignment: isSendByUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.fromLTRB(8, 4, 8, 0),
          child: Column(
            crossAxisAlignment: isSendByUser
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              Text(
                (chat.name ?? ''),
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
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
                        backgroundImage: AssetImage("assets/images/user_2.png"),
                      ),
                    ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    constraints: BoxConstraints(
                      maxWidth: size.width * 0.5,
                      minWidth: size.width * 0.01,
                    ),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: isSendByUser
                            ? Colors.blue
                            : const Color.fromARGB(255, 228, 228, 228)),
                    child: Text(
                      chat.message ?? 'none',
                      style: const TextStyle(color: Colors.black),
                      softWrap: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              // Text(
              //   f.format(DateTime.parse(chat.datecreate.toString())),
              //   style: const TextStyle(fontSize: 10),
              // )
            ],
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
}
