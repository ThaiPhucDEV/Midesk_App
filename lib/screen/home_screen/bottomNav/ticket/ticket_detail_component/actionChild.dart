import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/components/snackCustom.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/libs/widgets/widget_emptydata.dart';
import 'package:midesk/model/home/contacts/contact.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';

import '../../../../../utils/accessories/size/size.dart';
import '../../../../../utils/accessories/style/HexColor.dart';
import '../../../../../bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import '../../../../../utils/app_string.dart';
import '../../../../navigation/Argument/agrument.dart';
import '../../../../navigation/router.dart';
import '../screen/screen_newTicket.dart';

class ActionChild {
  buildActionCon(BuildContext context) {
    return Center(child: BlocBuilder<TicketDetailCubit, TicketDetailState>(builder: (context, state) {
      return Container(
          decoration: const BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(15.0)), color: kWhiteColor),
          width: MediaQuery.of(context).size.width - 40,
          height: MediaQuery.of(context).size.height * 0.63,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Padding(
                padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 0),
                child: DefaultTextStyle(
                    style: const TextStyle(),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      _buildItemParentChild(context, state),
                    ]))),
            Expanded(
                child: Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: ClipRRect(
                        borderRadius: const BorderRadius.all(Radius.circular(15.0)),
                        child: Material(
                            color: kWhiteColor,
                            child: (state.tickestParent.isNotEmpty)
                                ? ListView.builder(
                                    padding: EdgeInsets.zero,
                                    itemBuilder: (context, index) {
                                      var item = state.tickestParent[index];
                                      return ItemTicket(
                                          onTap: () {
                                            Navigator.pushNamed(context, RoutePaths.screen_ticketDetail,
                                                arguments: ArgDetailTicket(index: index, id: item.id, isDeleted: item.isDeleted));
                                          },
                                          indexx: 1,
                                          ticket: item.title,
                                          contentSystem: item.getTicketsComment.contentSystem,
                                          channel: item.channel,
                                          status: item.status,
                                          fullnameContact: item.requesterInfo.fullname,
                                          type: item.type,
                                          priority: item.priority,
                                          isDeleted: item.isDeleted,
                                          title: item.title,
                                          id: item.id,
                                          types: item.types,
                                          stringCategory: item.stringCategory,
                                          hasView: true,
                                          fullnameAssign: item.getTicketsAssign.fullname,
                                          ticketId: item.ticketId.replaceAll('#', ''),
                                          content: item.getTicketsComment.content,
                                          datecreate: item.datecreate);
                                    },
                                    itemCount: state.tickestParent.length,
                                    shrinkWrap: true)
                                : EmptyData()))))
          ]));
    }));
  }

  _buildItemParentChild(BuildContext context, TicketDetailState state) {
    return Center(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(translation(context).parentChildRelatitionShip,
          style: TextStyle(color: Colors.black, decoration: TextDecoration.none, fontWeight: FontWeight.bold, fontSize: textLarge)),
      const Divider(color: Colors.black, thickness: 1.0),
      if (!state.ticket.isChild)
        Padding(
            padding: const EdgeInsets.only(bottom: 8.0, top: 5.0),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('', style: TextStyle(color: Colors.black, fontSize: textMedium, fontWeight: FontWeight.w500, decoration: TextDecoration.none)),
              Card(
                  color: kBlueColor.withOpacity(0.6),
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: InkWell(
                        onTap: (isCheckStatus(state, 'Solved') || isCheckStatus(state, 'Closed'))
                            ? () => [
                                  Navigator.pop(context),
                                  MySnackBar.showSnackBar(context,
                                      title: translation(context).alertChangeStatusChild(state.originalTicket.ticketId), color: kredAccent)
                                ]
                            : () {
                                var requesterObj = state.ticket.requesterInfo;
                                bool openScreen = requesterObj.phone.isNotEmpty || requesterObj.email.isNotEmpty;

                                var convertObj = ArgNewTicket().convertToContact(
                                  requesterObj.fullname,
                                  state.ticket.requester,
                                  requesterObj.phone,
                                  state.ticket.id,
                                  requesterObj.email,
                                );
                                if (openScreen) {
                                  ArgNewTicket data = ArgNewTicket(newScreen: NewScreen.parentChild, newContact: convertObj);
                                  Navigator.pushNamed<String>(context, RoutePaths.screen_createTicket, arguments: data).whenComplete(() {
                                    // Navigator.pop(context);
                                    BlocProvider.of<TicketDetailCubit>(context).fetchParentChild(state.ticket.id);
                                    BlocProvider.of<TicketDetailCubit>(context).fetchTicket(id: "${state.ticket.id}");
                                  });
                                } else {
                                  Navigator.pop(context);
                                  MySnackBar.showSnackBar(context, title: translation(context).alertRequesterNoEmailPhone, color: kredAccent);
                                }
                              },
                        child: Row(children: [
                          const Icon(Icons.add, color: kWhiteColor, size: 18.0),
                          Text(translation(context).createChildTickets,
                              style: const TextStyle(color: kWhiteColor, fontSize: 13.0, fontWeight: FontWeight.w600))
                        ])),
                  ))
            ])),
      Text(
        !state.ticket.isChild ? "${translation(context).childTickets}:" : "${translation(context).parentTickets}:",
        style: const TextStyle(color: Colors.black, fontSize: 13.0, fontWeight: FontWeight.w500, decoration: TextDecoration.none),
      ),
      const SizedBox(height: 8.0)
    ]));
  }

  bool isCheckStatus(TicketDetailState state, String status) => state.originalTicket.status == status;

  _buildConTicket(String status, String id, String minutes, String title, String action, String nameAssignee, Color color) {
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 5.0),
        child: Container(
            decoration: const BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(10.0)), color: kE7E7E7),
            child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Container(
                      // width: MediaQuery.of(context).size.width * 0.135,
                      color: color,
                      width: 60,
                      child: Center(child: Text(status, style: TextStyle(color: Colors.white, fontSize: textMiniSmall))),
                      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
                    ),
                    Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: DefaultTextStyle(
                            style: const TextStyle(), child: Text(id, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)))),
                    Padding(
                        padding: const EdgeInsets.only(left: 12.0),
                        child: DefaultTextStyle(
                            style: const TextStyle(),
                            child: Text(minutes, style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 12.0, color: kAppBar))))
                  ]),
                  Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10.0),
                      child: DefaultTextStyle(
                          style: const TextStyle(),
                          child: Text(title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.w500, color: k009C50)))),
                  Row(children: [
                    Padding(
                        padding: const EdgeInsets.only(right: 10.0),
                        child: DefaultTextStyle(style: const TextStyle(), child: Text(action, style: const TextStyle(color: kAppBar)))),
                    DefaultTextStyle(
                        style: const TextStyle(), child: Text(nameAssignee, style: const TextStyle(fontWeight: FontWeight.w500, color: k242424)))
                  ])
                ]))));
  }
}
