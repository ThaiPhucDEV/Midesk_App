import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/tickets_bloc.dart/cubit/tickets_cubit.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/model/home/contacts/contacts.dart';
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';

import '../../../../model/home/contacts/contact.dart';

class ScreenTicketsContact extends StatefulWidget {
  ScreenTicketsContact({
    required this.contact,
    Key? key,
  }) : super(key: key);
  final Contact contact;
  @override
  State<ScreenTicketsContact> createState() => _ScreenTicketsContactState();
}

class _ScreenTicketsContactState extends State<ScreenTicketsContact> {
  var datas = Ticket.fakeData;
  late TicketsCubit cubit;
  @override
  void initState() {
    cubit = context.read<TicketsCubit>();
    cubit.loadTicketsContact(id: widget.contact.id);
    print('id cubit');
    print('this is id ${widget.contact.id}');
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    List<String> items = [
      '5 ngày gần nhất nhất nhất',
      '1 tuần qua',
      '1 tháng qua',
    ];
    List<String> itemStatus = ['New', 'Open', 'Pending', 'Solved'];
    String? selectedValue;
    return SizedBox(
      child: BlocListener<TicketsCubit, TicketsState>(
        listener: (context, state) {
          // if (state.status == StateStatus.loading) {
          //   context.read<TicketsCubit>().loadTicketsContact;
          // }
          // TODO: implement listener
        },
        child: BlocBuilder<TicketsCubit, TicketsState>(
          builder: (context, state) {
            // if (state.status == StateStatus.loading) {
            //   return ItemLoading(title: 'vui long cho nhe');
            // }
            if (state.status == StateStatus.success) {
              if (state.tickets.data.isEmpty) {
                return Center(child: Text('Không có dữ liệu'));
              } else {
                return Container(
                  padding: EdgeInsets.only(top: 10.0),
                  child: Column(children: [
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            margin: EdgeInsets.symmetric(
                                vertical: 5.0, horizontal: 15.0),
                            decoration: BoxDecoration(
                                border: Border.all(
                                    color: Colors.black, width: 1.0)),
                            child: DropdownButtonHideUnderline(
                                child: DropdownButton2(
                              hint: Padding(
                                padding: EdgeInsets.only(left: 10.0),
                                child: SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.3,
                                  child: Text(
                                    '5 ngày gần đây nhất nhất nhất',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13.0,
                                      color: Theme.of(context).hintColor,
                                    ),
                                  ),
                                ),
                              ),
                              items: items
                                  .map((itemm) => DropdownMenuItem<String>(
                                        value: itemm,
                                        child: SizedBox(
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.3,
                                          child: Text(
                                            itemm,
                                            style: const TextStyle(
                                              fontSize: 13.0,
                                            ),
                                          ),
                                        ),
                                      ))
                                  .toList(),
                              value: selectedValue,
                              onChanged: (value) {
                                setState(() {
                                  selectedValue = value as String;
                                });
                              },
                              buttonHeight: 30,
                              itemHeight: 40,
                            )),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            margin: EdgeInsets.symmetric(
                                vertical: 5.0, horizontal: 15.0),
                            decoration: BoxDecoration(
                                border: Border.all(
                                    color: Colors.black, width: 1.0)),
                            child: DropdownButtonHideUnderline(
                                child: DropdownButton2(
                              hint: SizedBox(
                                width: MediaQuery.of(context).size.width * 0.2,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 10.0),
                                  child: Text(
                                    'New',
                                    style: TextStyle(
                                      fontSize: 13.0,
                                      color: Theme.of(context).hintColor,
                                    ),
                                  ),
                                ),
                              ),
                              items: itemStatus
                                  .map((itemm) => DropdownMenuItem<String>(
                                        value: itemm,
                                        child: Container(
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.2,
                                          child: Text(
                                            itemm,
                                            style: const TextStyle(
                                              fontSize: 13.0,
                                            ),
                                          ),
                                        ),
                                      ))
                                  .toList(),
                              value: selectedValue,
                              onChanged: (value) {
                                setState(() {
                                  selectedValue = value.toString();
                                });
                              },
                              buttonHeight: 30,
                              itemHeight: 40,
                            )),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 2.0,
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemBuilder: (context, index) {
                          var item = state.contacts.data.data[index];
                          // return ItemTicket(ticket: state.tickets.data[index]);
                          return ItemTicket(
                              indexx: index,
                              fullnameAssign: ' Che Anh',
                              contentSystem:
                                  item.getTicketsDetail.first.contentSystem,
                              channel: item.channel,
                              status: item.status,
                              fullnameContact: item.status,
                              type: item.type,
                              priority: item.priority,
                              title: item.title,
                              id: item.id,
                              ticketId: item.ticketId,
                              content: item.getTicketsDetail.first.content,
                              datecreate: item.datecreate);
                        },
                        itemCount: state.contacts.data.data.length,
                        shrinkWrap: true,
                      ),
                    )
                  ]),
                );
              }
            }
            return ItemLoading(title: 'Vui lòng chờ...');
          },
        ),
      ),
    );
  }
}
