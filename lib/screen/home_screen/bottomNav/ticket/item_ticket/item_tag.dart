import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/utils/app_string.dart';

import '../../../../../action/actionDialogAssignee.dart';
import '../../../../../action/actionStatus.dart';
import 'package:flutter/scheduler.dart';

class ItemTag extends StatelessWidget {
  ItemTag(
      {Key? key,
      required this.itemtag,
      required this.index,
      required this.id,
      required this.checkPer,
      required this.isDeleted,
      required this.state})
      : super(key: key);
  String itemtag;
  String id;
  bool checkPer;
  int index;
  int isDeleted;
  TicketDetailState state;
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      if (itemtag == [] || itemtag == null || itemtag == "") ...[
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
          child: Text(
            '-',
            style: TextStyle(color: Colors.black),
          ),
        )
      ] else if (itemtag == AppString.textMidesk) ...[
        item(value: AppString.textMidesk, color: kMideskTag, context: context)
      ] else if (itemtag == AppString.textMiCXM) ...[
        item(value: AppString.textMiCXM, color: kMiCXMTag, context: context)
      ] else if (itemtag == AppString.textMiPCX) ...[
        item(value: AppString.textMiPCX, color: kMiPBXTag, context: context)
      ] else if (itemtag == AppString.textMisscall) ...[
        item(
            value: AppString.textMisscall,
            color: kMisscallTag,
            context: context)
      ] else ...[
        item(value: itemtag, color: Colors.blue, context: context)
      ]
    ]);
  }

  Widget item(
      {required String value,
      required Color color,
      required BuildContext context}) {
    return InputChip(
      deleteIconColor: kWhiteColor,
      backgroundColor: color,
      labelPadding: EdgeInsets.zero,
      onDeleted: isDeleted == 0
          ? () {
              if (checkPer == true) {
                BlocProvider.of<TicketDetailCubit>(context)
                    .deleteTagCubit(idTicket: state.ticket.id, idTag: index)
                    .then((value) =>
                        context.read<TicketDetailCubit>().fetchTicket(id: id))
                    .then((value) =>
                        context.read<TicketDetailCubit>().getTagsCubit());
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
