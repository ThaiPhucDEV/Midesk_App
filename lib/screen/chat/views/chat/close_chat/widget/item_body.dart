import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';
import 'package:midesk/screen/chat/views/chat/close_chat/widget/subject_textFied.dart';

import '../../../../../../accessories/style/HexColor.dart';
import '../../../../../../utils/app_string.dart';

class BodyCloseChat extends StatelessWidget {
  BodyCloseChat({super.key});
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('Phiếu #1234'),
        ItemColumn(context, title: "Subject", function: () {
          showDialog(
            context: context,
            builder: (context) {
              return Dialog(child: DialogSubject());
            },
          );
        }),
        ItemColumn(context, title: AppString.textRequester, function: () {}),
        ItemColumn(context, title: AppString.textAssign, function: () {}),
        ItemColumn(context, title: AppString.textPriority, function: () {}),
        ItemColumn(context, title: AppString.textCategory, function: () {}),
        ItemColumn(context, title: AppString.textStatus, function: () {}),
        ItemColumn(context, title: AppString.textTag, function: () {}),
      ],
    );
  }

  Widget ItemColumn(BuildContext context,
      {required String title,
      TextEditingController? controller,
      required VoidCallback function}) {
    return InkWell(
      onTap: function,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                  padding: const EdgeInsets.only(bottom: 8.0, top: 3.0),
                  child: Text(title)),
              IconPlus()
            ],
          ),
          Padding(
              padding: const EdgeInsets.symmetric(vertical: 10.0),
              child: _Line(context))
        ],
      ),
    );
  }

  _Line(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.91,
      decoration: BoxDecoration(
          border: Border.all(width: 0.5, color: Colors.grey[350]!)),
    );
  }

  Icon IconPlus() {
    return const Icon(
      Icons.add,
      size: 15,
      color: k9E9E9E,
    );
  }
}
