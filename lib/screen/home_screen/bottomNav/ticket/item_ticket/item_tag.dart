import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/main.dart';
import 'package:midesk/utils/accessories/style/HexColor.dart';
import 'package:midesk/utils/accessories/size/size.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';

import '../../../../../model/home/ticket/ticket/tags.dart';
import '../../../../../service/status_network/network_service.dart';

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

  Widget item({required String value, required String color, required BuildContext context}) {
    var cubitDetail = BlocProvider.of<TicketDetailCubit>(context);
    return InputChip(
      deleteIconColor: kWhiteColor,
      backgroundColor: color.HexToColor(),
      labelPadding: EdgeInsets.only(left: 4.0),
      onDeleted: isDeleted == 0
          ? () {
              if (MyApp.network == NetworkStatus.disconnect) {
                cubitDetail.updateStateTag();
              } else {
                if (checkPer == true) {
                  cubitDetail.deleteTagCubit(idTicket: state.ticket.id, idTag: idTag, tag: tagg);
                }
              }
              // .then((value) => contextt.read<TicketDetailCubit>().getTagsCubit());
            }
          : () {},
      label: Text(value, style: TextStyle(color: Colors.white, fontSize: textSmall)),
    );
  }
}
