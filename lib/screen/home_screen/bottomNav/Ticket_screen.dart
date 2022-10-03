import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:flutter_svg/flutter_svg.dart';
// import 'package:lottie/lottie.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/ticket_bloc/ticket_bloc.dart';
import 'package:midesk/bloc/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/bloc/tickets_bloc.dart/cubit/tickets_cubit.dart';
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:midesk/model/home/ticket/ticket2/tickets.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:midesk/respository/ticket_repository.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_dropdown.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/service/service_location.dart';
import 'package:midesk/theme/image.dart';
import 'package:midesk/util/preference_utils.dart';

import 'ticket/screen/screen_newTicket.dart';

class TicketScreen extends StatefulWidget {
  TicketScreen({Key? key}) : super(key: key);

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  var api = DioHttpProvider();
  var data = Ticket.fakeData;
  ScrollController controller = ScrollController();
  @override
  void initState() {
    super.initState();

    BlocProvider.of<TicketsCubit>(context).loadTickets();
    // repositoryTicket = TicketRepository().fetchTickets(limit: null);
    controller = ScrollController()..addListener(_scrollListener);
    // Bloc
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    controller.removeListener(_scrollListener);
  }

// ignore: prefer_typing_uninitialized_variables
  void _scrollListener() {
    print(controller.position.extentAfter);
    if (controller.position.extentAfter < 500) {
      BlocProvider.of<TicketsCubit>(context).loadTickets();
    }
  }

  @override
  Widget build(BuildContext context) {
    //repositoryTicket = TicketRepository().fetchTickets();
    return Scaffold(
      appBar: AppBar(
        title: _buildAppBar(),
        backgroundColor: '#69BC86'.ConvertHextoColor(),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => NewTicketScreen()),
          ).whenComplete(() {
            setState(() {});
          });
        },
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
      body: SafeArea(child: _buildBody()),
    );
  }

  _buildTicketsError() => Center(
        child: Text('Error data'),
      );

  _buildBody() {
    return Column(
      children: [
        // Container(
        //   color: '#69BC86'.ConvertHextoColor(),
        //   child: _buildAppBar(),
        // ),
        Container(
            decoration: BoxDecoration(
          border: Border.all(color: const Color.fromARGB(255, 223, 223, 223)),
        )),
        Expanded(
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
                        text: 'TRẦN VĂN HOÀNG',
                        style: TextStyle(color: Colors.black))
                  ]),
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    BlocProvider.of<TicketsCubit>(context)
                        .loadTickets(refresh: true);
                  },
                  child: BlocBuilder<TicketsCubit, TicketsState>(
                    builder: (context, state) {
                      if (state is TicketsLoading) {
                        return Center(
                            child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(
                              color: Colors.grey,
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                'Loading...',
                              ),
                            )
                          ],
                        )
                            // child: Lottie.asset(
                            //     'assets/lottie/lottie_loading.json',
                            //     height: 40.0),
                            );
                      }
                      if (state is TicketsLoaded) {
                        // final post = state.tickets;
                        //  final listtickets = (state as TicketsLoaded).tickets;
                        return ListView.builder(
                          padding: const EdgeInsets.only(bottom: 20.0),
                          controller: controller,
                          itemBuilder: (context, index) {
                            if (index == state.tickets.data!.length) {
                              if (BlocProvider.of<TicketsCubit>(context)
                                  .canLoadmore) {
                                return Align(
                                    alignment: Alignment.center,
                                    child: CircularProgressIndicator(
                                      color: Colors.redAccent,
                                    ));
                              } else {
                                return Container(
                                    padding: EdgeInsets.all(10.0),
                                    alignment: Alignment.center,
                                    child: Text(
                                      'No more ticket to load!',
                                      style: TextStyle(
                                        fontSize: 16.0,
                                      ),
                                    ));
                              }
                            }

                            var item = state.tickets.data![index];
                            return ItemTicket(
                              ticket: item,
                              indexx: index,
                            );
                          },
                          shrinkWrap: true,
                          itemCount: state.tickets.data!.length + 1,
                        );

                        // ListTicket listtickets = (state as TicketsLoaded).tickets;

                      }
                      if (state is TicketsLoadError) {
                        return _buildTicketsError();
                      } else {
                        return Text('null');
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        )
      ],
    );
  }

  _buildAppBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        //width: MediaQuery.of(context).size.width * 0.75,
        Expanded(
          child: SizedBox(),
          flex: 1,
        ),
        Flexible(
            flex: 3,
            child: Item_DropDown(
              value: 'All Ticket',
            )),

        Flexible(
          child: Container(
              //padding: const EdgeInsets.only(right: 10.0),
              child: Align(
            alignment: Alignment.centerRight,
            child: IconButton(
                icon: SvgPicture.asset(
                  "assets/icon/filter.svg",
                  height: 18.0,
                ),
                onPressed: () {}),
          )),
        ),
      ],
    );
  }
}
