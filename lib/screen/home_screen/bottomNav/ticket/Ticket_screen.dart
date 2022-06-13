import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/bloc/ticket_bloc/ticket_bloc.dart';
import 'package:midesk/network/api_provider/api_provider.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_dropdown.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen_newTicket.dart';

import 'package:midesk/accessories/size/scale_size.dart';

import '../../../../model/home/ticket/ticket.dart';
import 'item_ticket/item_ticket.dart';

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
          Navigator.push(context,
              MaterialPageRoute(builder: (context) => const NewTicketScreen()));
        },
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SafeArea(child: _buildBody(context)),
      ),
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
              icon: SvgPicture.asset(
                'assets/icon/filter-home.svg',
                width: 20.0,
                height: 20.0,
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
    return Container(
      child: Column(
        children: [
          Row(
            children: [
              const SizedBox(
                width: 150.0,
              ),
              Expanded(flex: 2, child: Item_DropDown(value: 'Tất cả phiếu')),
              Expanded(
                flex: 1,
                child: IconButton(
                    onPressed: () {},
                    icon: SvgPicture.asset(
                      'assets/icon/filter-home.svg',
                      width: 20.0,
                      height: 20.0,
                    )),
              )
            ],
          ),
          const Divider(),
          // Expanded(
          //   flex: 1,
          //   child: Row(
          //     children: const [
          //       Padding(
          //         padding: EdgeInsets.all(5.0),
          //         child: Text(
          //           'Nhân viên phụ trách: ',
          //           style: TextStyle(fontWeight: FontWeight.bold),
          //         ),
          //       ),
          //       Text('Phạm văn A'),
          //     ],
          //   ),
          // ),
          const Expanded(
            flex: 10,
            child: CustomScrollView(
              slivers: [
                Item(index: 0,),
                Item(index: 1,),
                Item(index: 2,),
                Item(index: 3,),
                Item(index: 4,),
                Item(index: 5,),
                Item(index: 6,),
              ],
              //shrinkWrap: true,
            ),
            // child: ListView.builder(
            //   shrinkWrap: true,
            //   itemBuilder: (context, index) {
            //     return ItemTicket(
            //       title: '${tickets.data![index].title}',
            //       description: '${tickets.data![index].requester}',
            //       dateTime: '${tickets.data![index].datecreate}',
            //     id: '${tickets.data![index].ticket_id}',
            //       status: '${tickets.data![index].status}',
            //       sdt: '${tickets.data![index].channel}',
            //     );
            //   },
            //   itemCount: tickets.data!.length,
            // ),
          ),
        ],
      ),
    );
  }

  // List<Ticket> datas = [
  //   Ticket(
  //       id: 1,
  //       ticket_id: 123,
  //       title: 'thông báo từ facebook',
  //       priority: null,
  //       status: 'status',
  //       category: null,
  //       assign_agent: null,
  //       assign_team: null,
  //       requester: null,
  //       groupid: null,
  //       createby: null,
  //       channel: null,
  //       requester_type: null,
  //       datecreate: null,
  //       is_delete: null,
  //       is_delete_date: null,
  //       is_delete_creby: null,
  //       getTicketsDetail: null),
  //   Ticket(
  //       id: 2,
  //       ticket_id: 456,
  //       title: 'thông báo từ zalo',
  //       priority: null,
  //       status: 'status',
  //       category: null,
  //       assign_agent: null,
  //       assign_team: null,
  //       requester: null,
  //       groupid: null,
  //       createby: null,
  //       channel: null,
  //       requester_type: null,
  //       datecreate: null,
  //       is_delete: null,
  //       is_delete_date: null,
  //       is_delete_creby: null,
  //       getTicketsDetail: null),
  //   Ticket(
  //       id: 3,
  //       ticket_id: 133,
  //       title: 'thông báo từ telegram',
  //       priority: null,
  //       status: 'status',
  //       category: null,
  //       assign_agent: null,
  //       assign_team: null,
  //       requester: null,
  //       groupid: null,
  //       createby: null,
  //       channel: null,
  //       requester_type: null,
  //       datecreate: null,
  //       is_delete: null,
  //       is_delete_date: null,
  //       is_delete_creby: null,
  //       getTicketsDetail: null),
  //   Ticket(
  //       id: 4,
  //       ticket_id: 123,
  //       title: 'thông báo từ ytb',
  //       priority: null,
  //       status: 'status',
  //       category: null,
  //       assign_agent: null,
  //       assign_team: null,
  //       requester: null,
  //       groupid: null,
  //       createby: null,
  //       channel: null,
  //       requester_type: null,
  //       datecreate: null,
  //       is_delete: null,
  //       is_delete_date: null,
  //       is_delete_creby: null,
  //       getTicketsDetail: null),
  //   Ticket(
  //       id: 5,
  //       ticket_id: 123,
  //       title: 'thông báo từ system',
  //       priority: null,
  //       status: 'status',
  //       category: null,
  //       assign_agent: null,
  //       assign_team: null,
  //       requester: null,
  //       groupid: null,
  //       createby: null,
  //       channel: null,
  //       requester_type: null,
  //       datecreate: null,
  //       is_delete: null,
  //       is_delete_date: null,
  //       is_delete_creby: null,
  //       getTicketsDetail: null),
  //   Ticket(
  //       id: 6,
  //       ticket_id: 123,
  //       title: 'thông báo từ natiphuts',
  //       priority: null,
  //       status: 'status',
  //       category: null,
  //       assign_agent: null,
  //       assign_team: null,
  //       requester: null,
  //       groupid: null,
  //       createby: null,
  //       channel: null,
  //       requester_type: null,
  //       datecreate: null,
  //       is_delete: null,
  //       is_delete_date: null,
  //       is_delete_creby: null,
  //       getTicketsDetail: null)
  // ];
}
