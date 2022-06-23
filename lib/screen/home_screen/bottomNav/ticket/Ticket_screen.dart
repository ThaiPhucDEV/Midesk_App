import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/bloc/ticket_bloc/ticket_bloc.dart';
import 'package:midesk/network/api_provider/api_provider.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_dropdown.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen_newTicket.dart';

import 'package:midesk/accessories/size/scale_size.dart';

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
    // TODO: implement initState
    super.initState();
    BlocProvider.of<TicketBloc>(context).add(onLoadingTicket());
  }

// ignore: prefer_typing_uninitialized_variables
  var size, width, height;

  @override
  Widget build(BuildContext context) {
    function(value) {
      setState(() {
        listData = value;
      });
    }

    size = MediaQuery.of(context).size;
    height = MediaQuery.of(context).size.height;
    width = MediaQuery.of(context).size.width;
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        onPressed: () {
<<<<<<< HEAD
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => NewTicketScreen()),
          ).then((value) {
            setState(() {});
          });
=======
          Navigator.push(context,
              MaterialPageRoute(builder: (context) => NewTicketScreen()));
>>>>>>> 698a9d41d408a60100f457cd3453cf517ec4f316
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
          return Center(child: CircularProgressIndicator());
        }
        if (state is TicketLoaded) {
          return buildItem(ctt);
        } else {
          return Text('data error');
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
              SizedBox(
                width: 150.0,
              ),
              Expanded(flex: 2, child: Item_DropDown(value: 'Tất cả phiếu')),
              Expanded(
                flex: 1,
                child: IconButton(
                  alignment: Alignment.bottomCenter,
                  icon: SvgPicture.asset(
                    'assets/icon/filter-home.svg',
                    width: 25.0,
                    height: 25.0,
                  ),
                  onPressed: () {},
                ),
              )
            ],
          ),
          const Divider(),
          Expanded(
            flex: 10,
            child: CustomScrollView(
              slivers: [
                Item(title: 'Phạm Quang Hải'),
              ],
              shrinkWrap: true,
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
}
