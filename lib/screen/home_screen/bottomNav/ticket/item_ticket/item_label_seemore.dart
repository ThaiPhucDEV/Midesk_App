import 'package:flutter/material.dart';

import '../../../../../accessories/style/HexColor.dart';

class ItemLabelSeemore extends StatelessWidget {
  ItemLabelSeemore({super.key, required this.name});
  String name;
  @override
  Widget build(BuildContext context) {
    return InputChip(
      onDeleted: () {},
      // label: Text('${widget.ticket.getTicketLabel.name}'),
      label: Text(name),
      backgroundColor: kGreenActiveColor,
    );
  }
}
