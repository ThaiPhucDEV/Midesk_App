import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/theme/image.dart';
import '../../../constants.dart';
import '../../../model/chat/Chat.dart';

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
    final f = DateFormat('hh:mm a');
    return InkWell(
      onTap: press,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: kDefaultPadding, vertical: kDefaultPadding * 0.75),
        child: Row(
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
                  child: Container(
                      height: 18,
                      width: 18,
                      child: Container(
                          height: 15,
                          width: 15,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: _icons(chats.channel ?? ""))),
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
                  ],
                ),
              ),
            ),
            Opacity(
              opacity: 0.64,
              child: Text(f.format(DateTime.parse(chats.datecreate.toString()))),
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
      return const ImageIcon(
        AssetImage(iconZalo),
        color: Color.fromARGB(255, 56, 164, 252),
        size: 24,
      );
    } else if (channel == "instagram") {
      return Image.asset(iconInstagram);
    } else {
      return const ImageIcon(
        AssetImage(iconChat),
        color: Color.fromARGB(255, 4, 128, 8),
        size: 24,
      );
    }
  }
}
