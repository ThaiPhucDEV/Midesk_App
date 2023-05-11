import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/utils/app_string.dart';

import '../../../../../action/actionDialogAssignee.dart';
import '../../../../../action/actionStatus.dart';
import 'package:flutter/scheduler.dart';

import '../../../../../model/home/ticket/ticket/ticket_model.dart';

class ItemTag extends StatelessWidget {
  ItemTag(
      {Key? key,
      required this.itemtag,
      required this.idTag,
      required this.id,
      required this.tagg,
      required this.checkPer,
      required this.isDeleted,
      required this.state})
      : super(key: key);
  String itemtag;
  String id;
  bool checkPer;
  int idTag;
  int isDeleted;
  Tags tagg;
  TicketDetailState state;
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      if (tagg == [] || tagg == null || itemtag == "") ...[
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
          child: Text(
            '-',
            style: TextStyle(color: Colors.black),
          ),
        )
      ] else ...[
        item(value: tagg.name, color: tagg.color, context: context)
      ]
    ]);
  }

  Widget item(
      {required String value,
      required String color,
      required BuildContext context}) {
    var cubitt = BlocProvider.of<TicketDetailCubit>(context);
    return InputChip(
      deleteIconColor: kWhiteColor,
      backgroundColor: color.HextoColor(),
      labelPadding: EdgeInsets.zero,
      onDeleted: isDeleted == 0
          ? () {
              if (checkPer == true) {
                cubitt.deleteTagCubit(
                    idTicket: state.ticket.id, idTag: idTag, tag: tagg);
              }
              // .then((value) => contextt.read<TicketDetailCubit>().getTagsCubit());
            }
          : () => null,
      label: Text(
        value.toString(),
        style: TextStyle(color: Colors.white, fontSize: textSmall),
      ),
    );
  }
}
