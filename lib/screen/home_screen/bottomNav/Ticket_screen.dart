import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/bloc/ticket_bloc/ticket_bloc.dart';
import 'package:midesk/bloc/tickets_bloc.dart/cubit/tickets_cubit.dart';
import 'package:midesk/model/home/ticket/list_ticket_model.dart';
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:midesk/model/home/ticket/ticket2/tickets.dart';
import 'package:midesk/network/api_provider/api_provider.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:midesk/respository/ticket_repository.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_dropdown.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen_newTicket.dart';

import 'package:midesk/accessories/size/scale_size.dart';

class TicketScreen extends StatefulWidget {
  TicketScreen({Key? key}) : super(key: key);

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  var api = DioHttpProvider();
  var data = Ticket.fakeData;
  late Future<ListTicket>? repositoryTicket;
  @override
  void initState() {
    super.initState();
    BlocProvider.of<TicketsCubit>(context).loadTickets();
    repositoryTicket = TicketRepository().fetchTickets();
    // Bloc
  }

// ignore: prefer_typing_uninitialized_variables
  var size, width, height;

  @override
  Widget build(BuildContext context) {
    //repositoryTicket = TicketRepository().fetchTickets();

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const NewTicketScreen()),
          ).whenComplete(() {
            setState(() {});
          });
        },
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
      body: SafeArea(child: buildBody()),
    );
  }

  BlocBuilder<TicketsCubit, TicketsState> buildBody() {
    BlocProvider.of<TicketsCubit>(context).loadTickets();
    return BlocBuilder<TicketsCubit, TicketsState>(
      builder: (context, state) {
        // if (state is TicketsLoading) {
        //   return Center(
        //     child: CircularProgressIndicator(color: Colors.red),
        //   );
        // }
        if (state is TicketsLoaded) {
          final post = state.tickets;
          final listtickets = (state as TicketsLoaded).tickets;
          return Expanded(
            child: SizedBox(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      //width: MediaQuery.of(context).size.width * 0.75,
                      Expanded(
                        child: SizedBox(),
                        flex: 1,
                      ),
                      Expanded(
                          flex: 2,
                          child: Item_DropDown(
                            value: 'All Ticket',
                          )),

                      Expanded(
                        flex: 1,
                        child: Container(
                            padding: const EdgeInsets.only(right: 10.0),
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: IconButton(
                                  icon: SvgPicture.asset(
                                    "assets/icon/filter.svg",
                                    height: 22.0,
                                  ),
                                  onPressed: () {}),
                            )),
                      ),
                    ],
                  ),
                  Container(
                      decoration: BoxDecoration(
                    border: Border.all(
                        color: const Color.fromARGB(255, 223, 223, 223)),
                  )),
                  data.isNotEmpty
                      ? Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 12.0, horizontal: 18.0),
                                child: RichText(
                                  // ignore: prefer_const_literals_to_create_immutables
                                  text: const TextSpan(children: <TextSpan>[
                                    TextSpan(
                                        text: 'Nhân viên phụ trách:',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15.0,
                                            color: Colors.black)),
                                    TextSpan(text: '   '),
                                    TextSpan(
                                        text: 'TRẦN MINH VỆ',
                                        style: TextStyle(color: Colors.black))
                                  ]),
                                ),
                              ),
                              Expanded(
                                child: FutureBuilder<ListTicket>(
                                  builder: (context, snapshot) {
                                    if (snapshot.connectionState ==
                                        ConnectionState.done) {
                                      if (snapshot.hasData) {
                                        return ListView.builder(
                                          itemBuilder: (context, index) {
                                            var item =
                                                snapshot.data!.data![index];
                                            // return Text(item.toString());
                                            // // return Text(snapshot
                                            // //     .data!.data![index].title
                                            // //     .toString());
                                            return ItemTicket(
                                              ticket: item,
                                              indexx: index,
                                            );
                                          },
                                          shrinkWrap: true,
                                          itemCount:
                                              snapshot.data!.data!.length,
                                        );
                                      } else if (snapshot.hasError) {
                                        return Text('snapshot.hasError');
                                      }
                                    }
                                    return Center(
                                        child: CircularProgressIndicator(
                                      color: Colors.redAccent,
                                    ));
                                  },
                                  future: repositoryTicket,
                                ),
                              ),
                            ],
                          ),
                        )
                      : Center(
                          child: Column(
                            children: [
                              SvgPicture.asset('assets/icon/nulldata.svg'),
                              const Text('Empty!!! '),
                              const Text('Please Create New Ticket')
                            ],
                          ),
                        ),
                ],
              ),
            ),
          );
          // ListTicket listtickets = (state as TicketsLoaded).tickets;

        } else {
          return const Text('data error');
        }
      },
    );
  }

  // Widget buildItem(BuildContext context, dynamic db) {
  //   BlocProvider.of<TicketsCubit>(context).loadTickets();
  //   SizeExtension().init(context);
  //   return SizedBox(
  //     child: Column(
  //       children: [
  //         Row(
  //           mainAxisAlignment: MainAxisAlignment.spaceAround,
  //           children: [
  //             //width: MediaQuery.of(context).size.width * 0.75,
  //             Expanded(
  //               child: SizedBox(),
  //               flex: 1,
  //             ),
  //             Expanded(
  //                 flex: 2,
  //                 child: Item_DropDown(
  //                   value: 'All Ticket',
  //                 )),

  //             Expanded(
  //               flex: 1,
  //               child: Container(
  //                   padding: const EdgeInsets.only(right: 10.0),
  //                   child: Align(
  //                     alignment: Alignment.centerRight,
  //                     child: IconButton(
  //                         icon: SvgPicture.asset(
  //                           "assets/icon/filter.svg",
  //                           height: 22.0,
  //                         ),
  //                         onPressed: () {}),
  //                   )),
  //             ),
  //           ],
  //         ),
  //         Container(
  //             decoration: BoxDecoration(
  //           border: Border.all(color: const Color.fromARGB(255, 223, 223, 223)),
  //         )),
  //         data.isNotEmpty
  //             ? Expanded(
  //                 child: CustomScrollView(shrinkWrap: true, slivers: [
  //                   SliverStickyHeader.builder(
  //                     builder: (context, state) => Container(
  //                       height: 50.0,
  //                       color: (state.isPinned ? Colors.white : Colors.white)
  //                           .withOpacity(1.0 - state.scrollPercentage),
  //                       padding: const EdgeInsets.symmetric(horizontal: 16.0),
  //                       alignment: Alignment.centerLeft,
  //                       child: RichText(
  //                         // ignore: prefer_const_literals_to_create_immutables
  //                         text: const TextSpan(children: <TextSpan>[
  //                           TextSpan(
  //                               text: 'Nhân viên phụ trách:',
  //                               style: TextStyle(
  //                                   fontWeight: FontWeight.bold,
  //                                   fontSize: 15.0,
  //                                   color: Colors.black)),
  //                           TextSpan(
  //                               text: ' TRẦN ĐĂNG KHOA',
  //                               style: TextStyle(color: Colors.black))
  //                         ]),
  //                       ),
  //                     ),
  //                     sliver: SliverList(
  //                       key: UniqueKey(),
  //                       delegate: SliverChildBuilderDelegate(
  //                           (context, indexx) => Slidable(
  //                               key: UniqueKey(),
  //                               child: FutureBuilder<ListTicket>(
  //                                 builder: (context, snapshot) {
  //                                   if (snapshot.connectionState ==
  //                                       ConnectionState.done) {
  //                                     if (snapshot.hasData) {
  //                                       return ListView.builder(
  //                                         itemBuilder: (context, index) {
  //                                           dynamic item =
  //                                               snapshot.data!.data![index];
  //                                           // return Text(snapshot
  //                                           //     .data!.data![index].title
  //                                           //     .toString());
  //                                           return ItemTicket(ticket: item);
  //                                         },
  //                                         shrinkWrap: true,
  //                                         itemCount:
  //                                             snapshot.data!.data!.length,
  //                                       );
  //                                     } else if (snapshot.hasError) {
  //                                       return Text('snapshot.hasError');
  //                                     }
  //                                   }
  //                                   return Center(
  //                                       child: CircularProgressIndicator(
  //                                     color: Colors.redAccent,
  //                                   ));
  //                                 },
  //                                 future: repositoryTicket,
  //                               ),
  //                               // ItemTicket(
  //                               //   ticket: data[indexx],
  //                               //   indexx: indexx,
  //                               // ),
  //                               endActionPane: ActionPane(
  //                                 motion: const ScrollMotion(),
  //                                 dismissible: DismissiblePane(
  //                                     key: UniqueKey(),
  //                                     onDismissed: () async {
  //                                       return await showDialog(
  //                                           context: context,
  //                                           builder: (BuildContext context) {
  //                                             return AlertDialog(
  //                                               title:
  //                                                   const Text('Delete Ticket'),
  //                                               content: SingleChildScrollView(
  //                                                 child: ListBody(children: [
  //                                                   const Text(
  //                                                       'You deleted this Ticket!'),
  //                                                 ]),
  //                                               ),
  //                                               actions: [
  //                                                 ElevatedButton(
  //                                                   style: ButtonStyle(
  //                                                     backgroundColor:
  //                                                         MaterialStateProperty
  //                                                             .resolveWith(
  //                                                                 (states) {
  //                                                       // If the button is pressed, return green, otherwise blue
  //                                                       if (states.contains(
  //                                                           MaterialState
  //                                                               .pressed)) {
  //                                                         return Colors.green;
  //                                                       }
  //                                                       return Colors.grey[200];
  //                                                     }),
  //                                                   ),
  //                                                   child: const Text(
  //                                                     'Ok',
  //                                                     style: TextStyle(
  //                                                         color: Colors.black),
  //                                                   ),
  //                                                   onPressed: () {
  //                                                     // Map<String, dynamic> arr = {};
  //                                                     // data.forEach((Ticket) =>
  //                                                     //     arr[Ticket.id.toString()] =
  //                                                     //         [Ticket.title]);

  //                                                     // arr.removeWhere((key, value) =>
  //                                                     //     key ==
  //                                                     //     context
  //                                                     //         .read<TicketBloc>()
  //                                                     //         .selected[indexx]
  //                                                     //         .id
  //                                                     //         .toString());
  //                                                     // setState(() {
  //                                                     data.removeAt(indexx);
  //                                                     setState(() {});
  //                                                     // });
  //                                                     Navigator.pop(context);
  //                                                   },
  //                                                 ),
  //                                               ],
  //                                             );
  //                                           });
  //                                     }),
  //                                 children: [
  //                                   SlidableAction(
  //                                     spacing: 2,
  //                                     borderRadius: const BorderRadius.all(
  //                                         Radius.circular(20.0)),
  //                                     key: UniqueKey(),
  //                                     // An action can be bigger than the others.
  //                                     flex: 1,
  //                                     onPressed: null,
  //                                     backgroundColor: const Color(0xFF7BC043),
  //                                     foregroundColor: Colors.white,
  //                                     icon: Icons.mode_edit_outline_outlined,
  //                                     label: 'Update',
  //                                   ),
  //                                   SlidableAction(
  //                                     borderRadius: const BorderRadius.all(
  //                                         Radius.circular(20.0)),
  //                                     key: UniqueKey(),
  //                                     flex: 1,
  //                                     onPressed: (context) async {
  //                                       return await showDialog(
  //                                           context: context,
  //                                           builder: (BuildContext context) {
  //                                             return AlertDialog(
  //                                               title: const Text(
  //                                                   'Delete Ticket?'),
  //                                               content: SingleChildScrollView(
  //                                                 child: ListBody(children: [
  //                                                   const Text(
  //                                                       'Do you want to delete this ticket?'),
  //                                                 ]),
  //                                               ),
  //                                               actions: [
  //                                                 ElevatedButton(
  //                                                   style: ButtonStyle(
  //                                                     backgroundColor:
  //                                                         MaterialStateProperty
  //                                                             .resolveWith(
  //                                                                 (states) {
  //                                                       // If the button is pressed, return green, otherwise blue
  //                                                       if (states.contains(
  //                                                           MaterialState
  //                                                               .pressed)) {
  //                                                         return Colors.green;
  //                                                       }
  //                                                       return Colors.grey[200];
  //                                                     }),
  //                                                   ),
  //                                                   child: const Text(
  //                                                     'Ok',
  //                                                     style: TextStyle(
  //                                                         color: Colors.black),
  //                                                   ),
  //                                                   onPressed: () {
  //                                                     // List items = listData;
  //                                                     data.removeAt(indexx);
  //                                                     setState(() {});
  //                                                     Navigator.pop(context);
  //                                                   },
  //                                                 ),
  //                                                 ElevatedButton(
  //                                                   style: ButtonStyle(
  //                                                     backgroundColor:
  //                                                         MaterialStateProperty
  //                                                             .resolveWith(
  //                                                                 (states) {
  //                                                       // If the button is pressed, return green, otherwise blue
  //                                                       if (states.contains(
  //                                                           MaterialState
  //                                                               .pressed)) {
  //                                                         return Colors.green;
  //                                                       }
  //                                                       return Colors.grey[200];
  //                                                     }),
  //                                                   ),
  //                                                   child: const Text(
  //                                                     'Canel',
  //                                                     style: TextStyle(
  //                                                         color: Colors.black),
  //                                                   ),
  //                                                   onPressed: () {
  //                                                     Navigator.pop(context);
  //                                                   },
  //                                                 ),
  //                                               ],
  //                                             );
  //                                           });
  //                                     },
  //                                     backgroundColor: Colors.redAccent,
  //                                     foregroundColor: Colors.white,
  //                                     icon: Icons.delete_forever,
  //                                     label: 'Delete',
  //                                   ),
  //                                 ],
  //                               )),
  //                           childCount: data.length),
  //                     ),

  //                     // ListView.separated(
  //                     //   separatorBuilder: (context, index) => const Divider(
  //                     //     thickness: 1,
  //                     //   ),
  //                     //   shrinkWrap: true,
  //                     //   itemBuilder: (context, index) {
  //                     //     return ItemTicket(
  //                     //       title: '${datas[index].id}',
  //                     //       description: '${datas[index].title}',
  //                     //       dateTime: 'dateTime',
  //                     //       id: '123',
  //                     //       status: 'new',
  //                     //       sdt: '01234567',
  //                     //     );
  //                     //   },
  //                     //   itemCount: datas.length,
  //                   ),
  //                 ]),
  //               )
  //             : Center(
  //                 child: Column(
  //                   children: [
  //                     SvgPicture.asset('assets/icon/nulldata.svg'),
  //                     const Text('Empty!!! '),
  //                     const Text('Please Create New Ticket')
  //                   ],
  //                 ),
  //               ),
  //       ],
  //     ),
  //   );
  // }

}
