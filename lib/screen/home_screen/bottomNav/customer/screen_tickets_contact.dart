import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/components/text_customize.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/component/shimmer.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';

import '../../../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import '../../../../model/home/contacts/contact.dart';

class ScreenTicketsContact extends StatefulWidget {
  ScreenTicketsContact({
    required this.contact,
    required this.filterTimeTicketContact,
    Key? key,
    required this.filterTicketStatus,
  }) : super(key: key);
  final FilterTimeTicketContact filterTimeTicketContact;
  final FilterTicketStatus filterTicketStatus;
  final Contact contact;
  @override
  State<ScreenTicketsContact> createState() => _ScreenTicketsContactState();
}

class _ScreenTicketsContactState extends State<ScreenTicketsContact> {
  late TicketsCubit cubit;
  @override
  void initState() {
    cubit = context.read<TicketsCubit>();
    cubit.loadTicketsContact(
      id: widget.contact.id,
      filter: FilterTimeTicketContact.home,
      filterTicketStatus: FilterTicketStatus.statusDefault,
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5.0, vertical: 10.0),
      child: BlocConsumer<TicketsCubit, TicketsState>(
        listener: (context, state) => print(state.contacts),
        builder: (context, state) {
          if (state.status == StateStatus.loading) {
            // return ItemLoading();
            return LoadingShimmer.loadingShimmer(type: TypeLoading.ticket);
          }
          if (state.status == StateStatus.failure) {
            return Center(
                child: Text(
              state.message,
              style: TextStyleCustom.dynamicLightTextStyle(
                  fontStyle: FontStyle.italic,
                  fontSize: 13,
                  fontWeight: FontWeight.w300),
            ));
          }
          if (state.status == StateStatus.success) {
            return state.contacts.data.isNotEmpty
                ? ListView.builder(
                    padding: EdgeInsets.zero,
                    itemBuilder: (context, index) {
                      var item = state.contacts.data[index];
                      // return ItemTicket(ticket: state.tickets.data[index]);
                      return ItemTicket(
                          isDeleted: item.isDeleted,
                          indexx: index,
                          fullnameAssign: item.getTicketAssigncontact.fullname,
                          contentSystem:
                              item.getTicketsDetail.last.contentSystem,
                          channel: item.channel,
                          status: item.status,
                          fullnameContact: item.getTicketCreator.fullname,
                          type: item.type,
                          ticket: item.title,
                          priority: item.priority,
                          title: item.title,
                          id: item.id,
                          ticketId: item.ticketId,
                          content: item.getTicketsDetail.last.content,
                          datecreate: item.datecreate);
                    },
                    itemCount: state.contacts.data.length,
                    shrinkWrap: true,
                  )
                : Center(
                    child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset('assets/icon/nulldata.svg',
                          color: kGreyText),
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          'No Tickets Found!',
                          style: TextStyleCustom.dynamicLightTextStyle(
                              textColor: kGreyText),
                        ),
                      )
                    ],
                  ));
          } else {
            return ItemLoading();
          }
        },
      ),
    );
  }
}
