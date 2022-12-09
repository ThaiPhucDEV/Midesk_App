import 'package:flutter/material.dart';
import 'package:midesk/bloc/ticket_detail/ticket_detail_cubit.dart';

import '../accessories/style/HexColor.dart';

class ActionStatusChange extends StatefulWidget {
  ActionStatusChange({super.key, required this.state});
  String state;
  @override
  State<ActionStatusChange> createState() => _ActionStatusChangeState();
}

class _ActionStatusChangeState extends State<ActionStatusChange> {
  @override
  Widget build(BuildContext context) {
    final status = [
      "New",
      "Open",
      "Pending",
      "Solved",
    ];

    List<Color> color = [
      kNewStatus,
      kOpenStatus,
      kPendingStatus,
      kSolvedStatus
    ];
    var size = MediaQuery.of(context).size;
    return SizedBox(
      height: size.height * 0.25,
      child: ListView.builder(
          padding: EdgeInsets.zero,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () {
                // ScaffoldMessenger.of(context).showSnackBar(
                //     SnackBar(content: Text(status[index].toString()F)));
                widget.state = status[index].toString();
                Navigator.pop(context);
              },
              child: Container(
                  color: Colors.white,
                  margin: const EdgeInsets.symmetric(
                      horizontal: 20.0, vertical: 5.0),
                  padding: const EdgeInsets.all(10.0),
                  child: Row(
                    children: [
                      Text(status[index].toString()),
                      Container(
                        color: color[index],
                        height: 20.0,
                        width: 20.0,
                      )
                    ],
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  )),
            );
          },
          itemCount: status.length,
          shrinkWrap: true),
    );
  }
}
