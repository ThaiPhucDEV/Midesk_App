import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/screen/chat/views/chat/close_chat/widget/item_body.dart';

import '../../../../../bloc/close_chat/close_chat_cubit.dart';

class ScreenCloseChat extends StatefulWidget {
  const ScreenCloseChat({super.key});

  @override
  State<ScreenCloseChat> createState() => _ScreenCloseChatState();
}

class _ScreenCloseChatState extends State<ScreenCloseChat> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text('Close Chat'),
          centerTitle: true,
          elevation: 0,
          actions: <Widget>[
            GestureDetector(
              onTap: () {
                //dosomething
              },
              child: ButtonBar(
                children: [
                  InkResponse(
                    child: const Text('Create'),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) {
                          return CupertinoAlertDialog(
                            title: const Text("Create Ticket"),
                            content: const Text(
                                "Do you want close chat and create ticket?"),
                            actions: [
                              TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                  child: const Text('OK')),
                              TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                  child: const Text('CANCEL'))
                            ],
                          );
                        },
                      );
                    },
                  )
                ],
              ),
            )
          ],
          backgroundColor: kThemeApp,
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 10.0),
          child: BlocBuilder<CloseChatCubit, CloseChatState>(
            builder: (context, state) {
              if (state.stateStatus == StatusClose.success) {
                return BodyCloseChat();
              }
              return BodyCloseChat();
            },
          ),
        ));
  }
}
