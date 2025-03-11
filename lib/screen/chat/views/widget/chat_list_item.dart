import 'package:flutter/material.dart';
import 'package:midesk/model/chat/ChatMessage.dart';

class ChatListItem extends StatelessWidget {
  const ChatListItem({Key? key, required this.chats}) : super(key: key);

  final ChatMessage chats;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      child: ListTile(
        leading: Text('${chats.id}', style: textTheme.bodySmall),
        title: Text(chats.name),
        isThreeLine: true,
        subtitle:
            Text(chats.message, style: const TextStyle(color: Colors.white)),
        dense: true,
      ),
    );
  }
}
