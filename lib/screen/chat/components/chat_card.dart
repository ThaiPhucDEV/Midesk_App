import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/theme/image.dart';
import 'package:midesk/utils/date_common.dart';
import '../../../constants.dart';

class ChatCard extends StatelessWidget {
  const ChatCard({
    Key? key,
    required this.chats,
    required this.press,
  }) : super(key: key);

  final ChatMessage chats;
  final VoidCallback press;
  @override
  Widget build(BuildContext context) {
    SizeExtension().init(context);
    final f = DateFormat('hh:mm a');
    List<String> countries = [
      "Brazil",
      "Nepal",
      "India",
      "China",
      "USA",
      "Canada"
    ];

    return InkWell(
      onTap: press,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: kDefaultPadding, vertical: kDefaultPadding * 0.75),
        child: Column(
          children: <Widget>[
            Row(
              children: [
                Stack(
                  children: [
                    const CircleAvatar(
                      radius: 24,
                      backgroundImage: AssetImage(avatarDefault),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: SizedBox(
                          height: 20,
                          width: 20,
                          child: Container(
                              height: 15,
                              width: 15,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Padding(
                                  padding: const EdgeInsets.all(2.0),
                                  child: _icons(chats.channel ?? "")))),
                    )
                  ],
                ),
                Expanded(
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: kDefaultPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          chats.name ?? "",
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 8),
                        Opacity(
                          opacity: 0.64,
                          child: Text(
                            chats.message ?? "",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(
                          height: 8,
                        ),
                        SizedBox(
                          height: SizeExtension.safeBlockVertical! * 3.5,
                          child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: countries.map((country) {
                                return Padding(
                                  padding: const EdgeInsets.all(5.0),
                                  child: Container(
                                      color: Colors.orangeAccent,
                                      height: SizeExtension.safeBlockVertical! *
                                          3.5,
                                      alignment: Alignment.center,
                                      child: Padding(
                                        padding: const EdgeInsets.all(5.0),
                                        child: Text(
                                          country,
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12),
                                        ),
                                      )),
                                );
                              }).toList()),
                        )
                      ],
                    ),
                  ),
                ),
                Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          color: Colors.red,
                          child: Opacity(
                            opacity: 0.64,
                            child: Text(
                                DateCommon.readTimestamp(chats.datecreate!)),
                          ),
                        ),
                      ),
                    ]),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              // ignore: avoid_unnecessary_containers
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 5.0),
                child: const Opacity(
                  opacity: 0.64,
                  child: Text("Chỉ định xử lý"),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _icons(String? channel) {
    if (channel == "facebook") {
      return const Icon(
        Icons.facebook,
        color: Color.fromARGB(255, 4, 73, 129),
        size: 18.0,
      );
    } else if (channel == "zalo") {
      return Image.asset(iconZalo);
    } else if (channel == "instagram") {
      return Image.asset(iconInstagram);
    } else {
      return const Icon(
        Icons.forum,
        color: Color.fromARGB(255, 9, 128, 39),
        size: 18.0,
      );
    }
  }
}
