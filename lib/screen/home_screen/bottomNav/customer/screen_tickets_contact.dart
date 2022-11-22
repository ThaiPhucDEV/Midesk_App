import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/tickets_cubit.dart/cubit/tickets_cubit.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';

import '../../../../model/home/contacts/contact.dart';
import '../../../../utils/app_string.dart';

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
        refresh: true);
    // cubit.changeFilterStatus2(
    //     id: widget.contact.id,
    //     filterTimeTicketStatus: widget.filterTicketStatus,
    //     filterTimeTicketContact: widget.filterTimeTicketContact);
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    String? selectedValue;
    return SizedBox(
      child: BlocBuilder<TicketsCubit, TicketsState>(
        builder: (context, state) {
          if (state.status == StateStatus.success) {
            return Column(children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                          vertical: 5.0, horizontal: 15.0),
                      child: DropdownButtonHideUnderline(
                          child: DropdownButton2<FilterTimeTicketContact>(
                        buttonDecoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.black26,
                          ),
                        ),
                        dropdownDecoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        items: FilterTimeTicketContact.values
                            .map((FilterTimeTicketContact item) {
                          return DropdownMenuItem<FilterTimeTicketContact>(
                            value: item,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 10.0),
                              child: Text(
                                '${item.nameTimeTicketContact}',
                                maxLines: 3,
                                style: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w500),
                              ),
                            ),
                          );
                        }).toList(),
                        value: state.filterTimeTicketContact,
                        onChanged: (value) {
                          if (value != null) {
                            context.read<TicketsCubit>().changeFilter(
                                id: widget.contact.id,
                                filterTicketStatus: state.filterTicketStatus,
                                filterTimeTicket: value);
                          }
                        },
                        buttonHeight: 35,
                        itemHeight: 30,
                      )),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                          vertical: 5.0, horizontal: 12.0),
                      // decoration: BoxDecoration(
                      //     border: Border.all(color: Colors.black, width: 1.0)),
                      child: DropdownButtonHideUnderline(
                          child: DropdownButton2<FilterTicketStatus>(
                        buttonDecoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.black26,
                          ),
                        ),
                        dropdownDecoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        items: FilterTicketStatus.values
                            .map((FilterTicketStatus itemm) =>
                                DropdownMenuItem<FilterTicketStatus>(
                                  value: itemm,
                                  child: SizedBox(
                                    // width:
                                    //     MediaQuery.of(context).size.width * 0.3,
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.only(left: 10.0),
                                      child: Text(
                                        '${itemm.nameStatusTicketContact}',
                                        maxLines: 3,
                                        style: const TextStyle(
                                            fontSize: 13.0,
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                  ),
                                ))
                            .toList(),
                        value: state.filterTicketStatus,
                        onChanged: (value) {
                          if (value != null) {
                            context.read<TicketsCubit>().changeFilter(
                                filterTicketStatus: value,
                                id: widget.contact.id,
                                filterTimeTicket:
                                    state.filterTimeTicketContact);
                          }
                        },
                        buttonHeight: 35,
                        itemHeight: 30,
                      )),
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 2.0,
              ),
              Expanded(
                child: ListView.builder(
                  itemBuilder: (context, index) {
                    var item = state.contacts.data[index];
                    // return ItemTicket(ticket: state.tickets.data[index]);
                    return ItemTicket(
                        indexx: index,
                        fullnameAssign: item.getTicketAssigncontact.fullname,
                        contentSystem: item.getTicketsDetail.last.contentSystem,
                        channel: item.channel,
                        status: item.status,
                        fullnameContact: item.getTicketCreator.fullname,
                        type: item.type,
                        priority: item.priority,
                        title: item.title,
                        id: item.id,
                        ticketId: item.ticketId,
                        content: item.getTicketsDetail.last.content,
                        datecreate: item.datecreate);
                  },
                  itemCount: state.contacts.data.length,
                  shrinkWrap: true,
                ),
              )
            ]);
          } else {
            return ItemLoading(title: AppString.textLoadingWait);
          }
        },
      ),
    );
  }
}
