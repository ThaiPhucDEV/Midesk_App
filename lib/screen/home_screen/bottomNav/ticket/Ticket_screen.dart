import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/bloc/ticket_bloc/ticket_bloc.dart';
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:midesk/network/api_provider/api_provider.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_dropdown.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen_newTicket.dart';

import 'package:midesk/accessories/size/scale_size.dart';

import 'screen_details_ticket.dart';

class TicketScreen extends StatefulWidget {
  int? page;
  TicketScreen({
    Key? key,
    this.page,
  }) : super(key: key);

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  var api = ApiProvider();
  var data = [
    Ticket(
      id: 2,
      ticket_id: 3,
      title: 'title',
      priority: 21,
      status: 'status',
      category: 21,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: '21',
      channel: 'channel',
      requester_type: 'requester_type',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: null,
      is_delete_creby: null,
      getTicketsDetail: null,
    ),
    Ticket(
      id: 2,
      ticket_id: 3,
      title: 'title',
      priority: 21,
      status: 'status',
      category: 21,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: '21',
      channel: 'channel',
      requester_type: 'requester_type',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: null,
      is_delete_creby: null,
      getTicketsDetail: null,
    ),
    Ticket(
      id: 2,
      ticket_id: 3,
      title: 'title',
      priority: 21,
      status: 'status',
      category: 21,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: '21',
      channel: 'channel',
      requester_type: 'requester_type',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: null,
      is_delete_creby: null,
      getTicketsDetail: null,
    ),
    Ticket(
      id: 2,
      ticket_id: 3,
      title: 'title',
      priority: 21,
      status: 'status',
      category: 21,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: '21',
      channel: 'channel',
      requester_type: 'requester_type',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: null,
      is_delete_creby: null,
      getTicketsDetail: null,
    ),
    Ticket(
      id: 2,
      ticket_id: 3,
      title: 'title',
      priority: 21,
      status: 'status',
      category: 21,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: '21',
      channel: 'channel',
      requester_type: 'requester_type',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: null,
      is_delete_creby: null,
      getTicketsDetail: null,
    ),
    Ticket(
      id: 2,
      ticket_id: 3,
      title: 'title',
      priority: 21,
      status: 'status',
      category: 21,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: '21',
      channel: 'channel',
      requester_type: 'requester_type',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: null,
      is_delete_creby: null,
      getTicketsDetail: null,
    ),
    Ticket(
      id: 2,
      ticket_id: 3,
      title: 'title',
      priority: 21,
      status: 'status',
      category: 21,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: '21',
      channel: 'channel',
      requester_type: 'requester_type',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: null,
      is_delete_creby: null,
      getTicketsDetail: null,
    ),
    Ticket(
      id: 2,
      ticket_id: 3,
      title: 'title',
      priority: 21,
      status: 'status',
      category: 21,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: '21',
      channel: 'channel',
      requester_type: 'requester_type',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: null,
      is_delete_creby: null,
      getTicketsDetail: null,
    ),
    Ticket(
      id: 2,
      ticket_id: 3,
      title: 'title',
      priority: 21,
      status: 'status',
      category: 21,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: '21',
      channel: 'channel',
      requester_type: 'requester_type',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: null,
      is_delete_creby: null,
      getTicketsDetail: null,
    ),
    Ticket(
      id: 2,
      ticket_id: 3,
      title: 'title',
      priority: 21,
      status: 'status',
      category: 21,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: '21',
      channel: 'channel',
      requester_type: 'requester_type',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: null,
      is_delete_creby: null,
      getTicketsDetail: null,
    ),
  ];
  bool isValueCheck = false;

  @override
  void initState() {
    super.initState();
    BlocProvider.of<TicketBloc>(context).add(onLoadingTicket());
  }

// ignore: prefer_typing_uninitialized_variables
  var size, width, height;

  @override
  Widget build(BuildContext context) {
    size = MediaQuery.of(context).size;
    height = MediaQuery.of(context).size.height;
    width = MediaQuery.of(context).size.width;
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const NewTicketScreen()),
          ).then((value) {
            setState(() {});
          });
        },
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
      body: SafeArea(child: _buildBody(context)),
    );
  }

  Widget builLoading() {
    return Container(
      padding: const EdgeInsets.only(left: 150.0),
      child: Row(children: [
        const Expanded(
            flex: 2,
            child: Text(
              'Tất cả phiếu',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.0),
            )),
        Expanded(
          flex: 1,
          child: IconButton(
              onPressed: () {},
              icon: const Icon(
                Icons.sort,
                color: Colors.black87,
              )),
        )
      ]),
    );
  }

  _buildBody(BuildContext ctt) {
    return BlocBuilder<TicketBloc, TicketState>(
      builder: (ctt, state) {
        if (state is TicketInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is TicketLoaded) {
          return buildItem(ctt);
        } else {
          return const Text('data error');
        }
      },
    );
  }

  Widget buildItem(BuildContext context) {
    SizeExtension().init(context);
    return Padding(
      padding: const EdgeInsets.all(0.0),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(flex: 3, child: Item_DropDown(value: 'Tất cả phiếu')),
              Expanded(
                flex: 1,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 0, 10.0, 0),
                  child: IconButton(
                    alignment: Alignment.bottomRight,
                    icon: const Icon(
                      Icons.sort,
                      color: Colors.black87,
                    ),
                    onPressed: () {},
                  ),
                ),
              )
            ],
          ),
          const Divider(),
          Expanded(
            child: CustomScrollView(shrinkWrap: true, slivers: [
              SliverStickyHeader.builder(
                builder: (context, state) => Container(
                    // height: 60.0,
                    // color: (state.isPinned
                    //         ? Color.fromARGB(255, 125, 186, 214)
                    //         : Colors.red)
                    //     .withOpacity(1.0 - state.scrollPercentage),
                    // alignment: Alignment.centerLeft,
                    // child: Row(
                    //   children: [
                    //     const Padding(
                    //       padding: EdgeInsets.all(5.0),
                    //       child: Text(
                    //         'Nhân Viên Phụ Trách:',
                    //         style: TextStyle(fontWeight: FontWeight.bold),
                    //       ),
                    //     ),
                    //     Text('Đinh văn công'),
                    //   ],
                    // ),
                    ),
                sliver: SliverList(
                  key: UniqueKey(),
                  delegate: SliverChildBuilderDelegate(
                      (context, indexx) => Slidable(
                          key: UniqueKey(),
                          child: InkWell(
                            onLongPress: () {
                              setState(() {
                                isValueCheck = !isValueCheck;
                              });
                            },
                            child: ItemTicket(
                              ticket: data[indexx],
                            ),
                          ),
                          endActionPane: ActionPane(
                            motion: ScrollMotion(),
                            dismissible: DismissiblePane(
                                key: UniqueKey(),
                                onDismissed: () async {
                                  return await showDialog(
                                      context: context,
                                      builder: (BuildContext context) {
                                        return AlertDialog(
                                          title: Text('Delete Ticket'),
                                          content: SingleChildScrollView(
                                            child: ListBody(children: [
                                              Text('You deleted this Ticket!'),
                                            ]),
                                          ),
                                          actions: [
                                            ElevatedButton(
                                              style: ButtonStyle(
                                                backgroundColor:
                                                    MaterialStateProperty
                                                        .resolveWith((states) {
                                                  // If the button is pressed, return green, otherwise blue
                                                  if (states.contains(
                                                      MaterialState.pressed)) {
                                                    return Colors.green;
                                                  }
                                                  return Colors.grey[200];
                                                }),
                                              ),
                                              child: const Text(
                                                'Ok',
                                                style: TextStyle(
                                                    color: Colors.black),
                                              ),
                                              onPressed: () {
                                                setState(() {
                                                  data.removeAt(indexx);
                                                });
                                                Navigator.pop(context);
                                              },
                                            ),
                                          ],
                                        );
                                      });
                                }),
                            children: [
                              SlidableAction(
                                key: UniqueKey(),
                                // An action can be bigger than the others.
                                flex: 1,
                                onPressed: null,
                                backgroundColor: Color(0xFF7BC043),
                                foregroundColor: Colors.white,
                                icon: Icons.draw_outlined,
                                label: 'Update',
                              ),
                              SlidableAction(
                                key: UniqueKey(),
                                flex: 1,
                                onPressed: (context) async {
                                  return await showDialog(
                                      context: context,
                                      builder: (BuildContext context) {
                                        return AlertDialog(
                                          title: Text('Delete Ticket?'),
                                          content: SingleChildScrollView(
                                            child: ListBody(children: [
                                              Text(
                                                  'Do you want to delete this ticket?'),
                                            ]),
                                          ),
                                          actions: [
                                            ElevatedButton(
                                              style: ButtonStyle(
                                                backgroundColor:
                                                    MaterialStateProperty
                                                        .resolveWith((states) {
                                                  // If the button is pressed, return green, otherwise blue
                                                  if (states.contains(
                                                      MaterialState.pressed)) {
                                                    return Colors.green;
                                                  }
                                                  return Colors.grey[200];
                                                }),
                                              ),
                                              child: const Text(
                                                'Ok',
                                                style: TextStyle(
                                                    color: Colors.black),
                                              ),
                                              onPressed: () {
                                                // List items = listData;
                                                // items.removeAt(indexx);
                                                setState(() {});
                                                Navigator.pop(context);
                                              },
                                            ),
                                            ElevatedButton(
                                              style: ButtonStyle(
                                                backgroundColor:
                                                    MaterialStateProperty
                                                        .resolveWith((states) {
                                                  // If the button is pressed, return green, otherwise blue
                                                  if (states.contains(
                                                      MaterialState.pressed)) {
                                                    return Colors.green;
                                                  }
                                                  return Colors.grey[200];
                                                }),
                                              ),
                                              child: const Text(
                                                'Canel',
                                                style: TextStyle(
                                                    color: Colors.black),
                                              ),
                                              onPressed: () {
                                                Navigator.pop(context);
                                              },
                                            ),
                                          ],
                                        );
                                      });
                                },
                                backgroundColor: Colors.redAccent,
                                foregroundColor: Colors.white,
                                icon: Icons.delete_forever,
                                label: 'Delete',
                              ),
                            ],
                          )),
                      childCount: data.length),
                ),

                // ListView.separated(
                //   separatorBuilder: (context, index) => const Divider(
                //     thickness: 1,
                //   ),
                //   shrinkWrap: true,
                //   itemBuilder: (context, index) {
                //     return ItemTicket(
                //       title: '${datas[index].id}',
                //       description: '${datas[index].title}',
                //       dateTime: 'dateTime',
                //       id: '123',
                //       status: 'new',
                //       sdt: '01234567',
                //     );
                //   },
                //   itemCount: datas.length,
              ),
            ]),
          ),
        ],
      ),
    );
  }
}
