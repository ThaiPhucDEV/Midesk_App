import 'package:flutter/material.dart';

import '../../../../../model/home/ticket/ticket/item_event.dart';

class ElementEvent extends StatelessWidget {
  const ElementEvent({super.key, required this.item, required this.onDelete, required this.onUpdate});

  final EventTicket item;
  final Function onUpdate;
  final Function onDelete;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(width: 0.2)),
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.all(12.0),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.calendar_month, color: Colors.black, size: 18),
                const SizedBox(width: 8),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [Text(item.eventTitle, style: TextStyle(fontWeight: FontWeight.w600))]),
                  Row(children: [
                    const Icon(color: Colors.black, Icons.timer_outlined, size: 16),
                    Text(item.createdAt, style: TextStyle(color: Colors.redAccent)),
                    Text("\t(40s)")
                  ]),
                  const Row(children: [
                    Text("Thời điểm: ", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
                    Text("323 An dương ")
                  ]),
                  Row(children: [
                    Text("Ghi chú: ", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
                    Text(item.note)
                  ])
                ])
              ])),
        ),
        SizedBox.square(
          dimension: 30,
          child: InkResponse(
            radius: 18,
            onTap: () {
              onUpdate();
            },
            child: const Icon(Icons.edit, color: Colors.red),
          ),
        ),
        const SizedBox(width: 4),
        SizedBox.square(
          dimension: 30,
          child: InkResponse(
            radius: 18,
            onTap: () => onDelete(),
            child: const Icon(Icons.highlight_remove_sharp, color: Colors.red),
          ),
        )
      ],
    );
  }
}
