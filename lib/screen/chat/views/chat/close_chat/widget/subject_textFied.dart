import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';

class DialogSubject extends StatelessWidget {
  const DialogSubject({super.key});

  @override
  Widget build(BuildContext context) {
    TextEditingController controller = TextEditingController(
        text:
            "in Flutter env. not (Flutter Web env.) it only works with dart:io websocket, not with dart:html websocket or Ajax (XHR), so in this case you have to add setTransports(['websocket']) when creates the socket instance.");
    return SizedBox(
      width: 400,
      height: 200,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 12.0),
              child: Text('Nhập tiêu đề'),
            ),
            TextFormField(
              controller: controller,
              maxLines: 3,
            ),
            ButtonBar(
              children: [
                ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text('OK')),
                ElevatedButton(onPressed: () {}, child: Text('CANCEL'))
              ],
            )
          ],
        ),
      ),
    );
  }
}
