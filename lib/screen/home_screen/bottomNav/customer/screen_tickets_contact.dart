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
import '../../../../libs/widgets/widget_emptydata.dart';
import '../../../../model/home/contacts/contact.dart';
import '../../../navigation/Argument/agrument.dart';
import '../../../navigation/router.dart';

class ScreenTicketsContact extends StatefulWidget {
  ScreenTicketsContact({
    this.id,
    required this.contact,
    required this.filterTimeTicketContact,
    Key? key,
    required this.filterTicketStatus,
  }) : super(key: key);
  final FilterTimeTicketContact filterTimeTicketContact;
  int? id;
  final FilterTicketStatus filterTicketStatus;
  final Contact contact;
  @override
  State<ScreenTicketsContact> createState() => _ScreenTicketsContactState();
}

class _ScreenTicketsContactState extends State<ScreenTicketsContact> {
  late TicketsCubit cubit;
  ScrollController scrollController = ScrollController();
  @override
  void initState() {
    cubit = context.read<TicketsCubit>();
    cubit.loadTicketsContact(
      id: widget.id,
      filter: FilterTimeTicketContact.home,
      filterTicketStatus: FilterTicketStatus.statusDefault,
    );
    cubit.changeIdcontact(widget.contact.id);
    super.initState();
    scrollController.addListener(_scrollListener);
  }

  void _scrollListener() {
    print(scrollController.position.extentAfter);
    if (scrollController.position.pixels == scrollController.position.maxScrollExtent) {
      cubit.loadMoreTicketsContact(id: widget.id);
    }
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
              style: TextStyleCustom.dynamicLightTextStyle(fontStyle: FontStyle.italic, fontSize: 13, fontWeight: FontWeight.w300),
            ));
          }
          if (state.status == StateStatus.success) {
            return state.contacts.data.isNotEmpty
                ? Container(
                    color: kWhiteColor,
                    child: ListView.builder(
                      controller: scrollController,
                      padding: EdgeInsets.zero,
                      itemBuilder: (context, index) {
                        if (index == state.contacts.data.length) {
                          if (state.canLoadmore) {
                            print('INDEX ' + index.toString());
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8.0),
                              child: Align(
                                  alignment: Alignment.center,
                                  child: CircularProgressIndicator(
                                    color: kThemeApp,
                                  )),
                            );
                          } else {
                            return Container(
                                padding: const EdgeInsets.all(10.0),
                                alignment: Alignment.center,
                                child: const Text(
                                  'No more ticket to load!',
                                  style: TextStyle(fontSize: 14.0, color: Colors.black54),
                                ));
                          }
                        }
                        var item = state.contacts.data[index];
                        // return ItemTicket(ticket: state.tickets.data[index]);
                        return ItemTicket(
                            isDeleted: item.isDeleted,
                            indexx: index,
                            hasView: false,
                            fullnameAssign: item.getTicketAssigncontact.fullname,
                            contentSystem: item.getTicketsDetail.last.contentSystem,
                            channel: item.channel,
                            status: item.status,
                            fullnameContact: item.requesterInfo.fullname,
                            type: item.type,
                            ticket: item.title,
                            priority: item.priority,
                            title: item.title,
                            id: item.id,
                            ticketId: item.ticketId,
                            content: item.getTicketsDetail.last.content,
                            onTap: () {
                              Navigator.pushNamed(context, RoutePaths.screen_ticketDetail,
                                  arguments: ArgDetailTicket(index: index, id: item.id, isDeleted: item.isDeleted));
                            },
                            datecreate: item.datecreate);
                      },
                      itemCount: state.contacts.data.length + 1,
                      shrinkWrap: true,
                    ),
                  )
                : EmptyData();
          } else {
            return ItemLoading();
          }
        },
      ),
    );
  }
}
