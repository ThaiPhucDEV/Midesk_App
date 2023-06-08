import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/screen/chat/views/chat/close_chat/widget/item_body.dart';

import '../../../../../utils/app_string.dart';

class ScreenCloseChat extends StatelessWidget {
  const ScreenCloseChat({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Close Chat'),
        centerTitle: true,
        elevation: 0,
        actions: <Widget>[
          GestureDetector(
            onTap: () {
              //dosomething
            },
            child: ButtonBar(
              children: [Text('Create')],
            ),
          )
        ],
        backgroundColor: kThemeApp,
      ),
      body: Padding(
          child: BodyCloseChat(),
          padding: EdgeInsets.symmetric(vertical: 10.0, horizontal: 10.0)),
    );
  }
}
