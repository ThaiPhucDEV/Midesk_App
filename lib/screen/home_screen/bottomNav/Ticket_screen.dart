import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
// import 'package:lottie/lottie.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/tickets_bloc.dart/cubit/tickets_cubit.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_dropdown.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';
import 'ticket/screen/screen_newTicket.dart';

class TicketScreen extends StatefulWidget {
  TicketScreen({Key? key}) : super(key: key);

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  ScrollController controller = ScrollController();

  late TicketsCubit _bloc;
  @override
  void initState() {
    super.initState();

    _bloc = BlocProvider.of<TicketsCubit>(context);
    _bloc.loadTickets();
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
      _bloc.loadTickets();
    }
  }

  @override
  Widget build(BuildContext context) {
    //repositoryTicket = TicketRepository().fetchTickets();
    return BlocBuilder<TicketsCubit, TicketsState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: _buildAppBar(state),
            backgroundColor: '#69BC86'.ConvertHextoColor(),
            actions: [
              IconButton(
                  padding: const EdgeInsets.fromLTRB(8.0, 8.0, 0.0, 8.0),
                  icon: SvgPicture.asset(
                    "assets/icon/filter.svg",
                    height: 20.0,
                  ),
                  onPressed: () {
                    // ticketDropdownKey.currentContext.callTap();
                  })
            ],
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
      },
    );
  }

  _buildTicketsError() => Center(
        child: Text('Error data'),
      );

  _buildAppBar(TicketsState state) {
    return Item_DropDown(
      value: state.filter,
    );
  }

  _buildBody() {
    return Column(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                    vertical: 12.0, horizontal: 18.0),
                child: RichText(
                  // ignore: prefer_const_literals_to_create_immutables
                  text: TextSpan(children: <TextSpan>[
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
                      if (state.status == StateStatus.loading) {
                        return _buildLoading();
                      }
                      if (state.status == StateStatus.success) {
                        // final post = state.tickets;
                        //  final listtickets = (state as TicketsLoaded).tickets;
                        // ListTicket listtickets = (state as TicketsLoaded).tickets;
                        return _buildTicketsLoaded(state);
                      }
                      if (state.status == StateStatus.failure) {
                        return _buildTicketsError();
                      } else {
                        return Text('initializing');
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

  Center _buildLoading() {
    return Center(
        child: Column(
      mainAxisSize: MainAxisSize.min,
      children: const [
        CircularProgressIndicator(
          color: Colors.grey,
        ),
        Padding(
          padding: EdgeInsets.only(top: 8.0),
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

  _buildTicketsLoaded(TicketsState state) {
    return ListView.builder(
      // physics: BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 20.0),
      controller: controller,
      itemBuilder: (context, index) {
        if (index == state.tickets.data.length) {
          if (BlocProvider.of<TicketsCubit>(context).canLoadmore) {
            return const Align(
                alignment: Alignment.center,
                child: CircularProgressIndicator(
                  color: Colors.redAccent,
                ));
          } else {
            return Container(
                padding: const EdgeInsets.all(10.0),
                alignment: Alignment.center,
                child: const Text(
                  'No more ticket to load!',
                  style: TextStyle(
                    fontSize: 16.0,
                  ),
                ));
          }
        }
        var item = state.tickets.data[index];
        return ItemTicket(
          ticket: item,
          indexx: index,
        );
      },
      shrinkWrap: true,
      itemCount: state.tickets.data.length + 1,
    );
  }
}
