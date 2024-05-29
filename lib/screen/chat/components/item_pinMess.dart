import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import '../../../model/chat/MessageDetail.dart';
import '../../../utils/accessories/style/HexColor.dart';
import '../../../utils/date_common.dart';

class ItemPinMessage extends StatelessWidget {
  ItemPinMessage({super.key, required this.idMess, required this.onTap, required this.data});
  String idMess;
  BaseMessenger data;
  Function onTap;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: kThemeApp.withOpacity(0.25)),
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text((data.name), style: TextStyle(fontSize: 13.0, fontWeight: FontWeight.w400, color: Colors.red[400])),
                      const SizedBox(height: 5.0),
                      HtmlWidget(data.message),
                      const SizedBox(height: 8.0),
                      Text(DateCommon.convertTimeStampToDMHM(1716532639), style: const TextStyle(fontSize: 8, color: Colors.grey))
                    ]),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
              height: 40,
              width: 20,
              child: InkResponse(
                  radius: 20,
                  child: const Icon(Icons.highlight_remove_sharp, color: Colors.red, size: 22.0),
                  onTap: () {
                    onTap();
                    Navigator.pop(context);
                  }))
        ],
      ),
    );
  }
}
