import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jwt_decode/jwt_decode.dart';
import 'package:midesk/bloc/auth_bloc/auth_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
import 'package:midesk/bloc/ticket_bloc/ticket_bloc.dart';
import 'package:midesk/bloc/tickets_bloc.dart/cubit/tickets_cubit.dart';
import 'package:midesk/model/home/ticket/list_ticket_model.dart';
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:midesk/model/home/ticket/ticket2/tickets.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:midesk/respository/ticket_repository.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_dropdown.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen_newTicket.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/service/service_location.dart';
import 'package:midesk/theme/image.dart';
import 'package:midesk/util/preference_utils.dart';

class TicketScreen extends StatefulWidget {
  TicketScreen({Key? key}) : super(key: key);

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  var api = DioHttpProvider();
  var data = Ticket.fakeData;
  late Future<ListTicket>? repositoryTicket;
  bool tokenExpired = false;
  final NavigationService navigationService = locator<NavigationService>();
  final _storage = const FlutterSecureStorage();
  late Timer _timer;
  @override
  void initState() {
    super.initState();
    BlocProvider.of<TicketsCubit>(context).loadTickets();
    repositoryTicket = TicketRepository().fetchTickets();
    //checkTokenExpire();
    // Bloc
  }

  void checkTokenExpire() async {
    var token = await _storage.read(key: 'token');
    tokenExpired = isTokenExpired(token);
    if (!tokenExpired) {
      BlocProvider.of<TicketsCubit>(context).loadTickets();
    } else {
      Future.delayed(Duration.zero, () {
        showMyDialog();
      });
    }
  }

  bool isTokenExpired(String? token) {
    DateTime? expiryDate = Jwt.getExpiryDate(token!);
    bool isExpired = expiryDate!.compareTo(DateTime.now()) < 0;
    return isExpired;
  }

  void showMyDialog() {
    showDialog(
        barrierDismissible: false,
        context: navigationService.navigatorKey.currentContext!,
        builder: (_) {
          _timer = Timer(const Duration(seconds: 5), () {
            BlocProvider.of<AuthenticationBloc>(context).add(LoggedOut());
            PreferenceUtils.remove("profile");
            Navigator.pop(navigationService.navigatorKey.currentContext!);
          });
          return Dialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 0,
            backgroundColor: Colors.transparent,
            child: _buildChild(navigationService.navigatorKey.currentContext!),
          );
        }).then((value) => {
          if (_timer.isActive) {_timer.cancel()}
        });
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
      body: SafeArea(child: _buildBody(context)),
    );
  }

  _buildChild(BuildContext context) {
    return Container(
      height: 150,
      decoration: const BoxDecoration(
          color: Colors.redAccent,
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.all(Radius.circular(12))),
      child: Column(
        children: <Widget>[
          Container(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Image.asset(
                dialogImage,
                height: 40,
                width: 40,
              ),
            ),
            width: double.infinity,
            decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.rectangle,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12))),
          ),
          const SizedBox(
            height: 20,
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 5.0),
            child: Text(
              'Login Expired',
              style: TextStyle(
                  fontSize: 20,
                  color: Colors.white,
                  fontWeight: FontWeight.bold),
            ),
          ),
          Container(
            alignment: Alignment.center,
            child: const Padding(
              padding: EdgeInsets.only(right: 16, left: 16),
              child: Text(
                'Log back into the app',
                style: TextStyle(color: Colors.white, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  _buildBody(BuildContext context) {
    //BlocProvider.of<TicketsCubit>(context).loadTickets();
    return BlocBuilder<TicketsCubit, TicketsState>(
      builder: (context, state) {
        if (state is TicketsLoaded) {
          // final post = state.tickets;
          // final listtickets = (state as TicketsLoaded).tickets;
          return _buildTicketsLoaded();
          // ListTicket listtickets = (state as TicketsLoaded).tickets;

        }
        if (state is TicketsLoadError) {
          return _buildTicketsError();
        } else {
          return Text('null');
        }
      },
    );
  }

  _buildTicketsError() => Center(
        child: Text('Error data'),
      );

  _buildTicketsLoading() => Container(
      // child: CircularProgressIndicator(color: Colors.black),
      );

  _buildTicketsLoaded() {
    return SizedBox(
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
            border: Border.all(color: const Color.fromARGB(255, 223, 223, 223)),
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
                                text: 'TRẦN VĂN HOÀNG',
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
                                    var item = snapshot.data!.data![index];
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
                                  itemCount: snapshot.data!.data!.length,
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
    );
  }
}
