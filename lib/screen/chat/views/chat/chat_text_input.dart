import 'package:flutter/material.dart';
import 'package:midesk/service/socket/socket_service.dart';

import '../../../../model/chat/ChatMessage.dart';

class ChatTextInput extends StatelessWidget {
  ChatTextInput({Key? key, required this.chats}) : super(key: key);
  ChatMessage chats;
  @override
  Widget build(BuildContext context) {
    var textController = TextEditingController();
    var focusCode = FocusNode();

    sendMessage() {
      var message = textController.text;
      if (message.isEmpty) return;
      SocketService.sendMessage(message, chats);
      textController.text = '';
      focusCode.requestFocus();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      height: 70,
      color: Colors.white,
      child: Row(
        children: <Widget>[
          IconButton(
            icon: const Icon(Icons.photo),
            iconSize: 25,
            color: Theme.of(context).primaryColor,
            onPressed: () {},
          ),
          Expanded(
            child: TextField(
              decoration: const InputDecoration.collapsed(
                hintText: 'Send a message..',
              ),
              focusNode: focusCode,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.send,
              autofocus: true,
              controller: textController,
              onSubmitted: (s) => sendMessage(),
              textCapitalization: TextCapitalization.sentences,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send),
            iconSize: 25,
            color: Theme.of(context).primaryColor,
            onPressed: () {
              sendMessage();
            },
          ),
        ],
      ),
    );
  }
}
