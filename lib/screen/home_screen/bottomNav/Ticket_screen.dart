import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/bloc/tickets_cubit.dart/cubit/tickets_cubit.dart';
import 'package:midesk/components/text_customize.dart';
import 'package:midesk/libs/src/auths/authorize.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_dropdown.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';
import 'package:midesk/utils/app_string.dart';
import 'package:midesk/utils/preference_utils.dart';
import '../../../libs/item_loading.dart';
import '../../../main.dart';
import 'ticket/screen/screen_newTicket.dart';

class TicketScreen extends StatefulWidget {
  TicketScreen({Key? key}) : super(key: key);

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  ScrollController controller = ScrollController();
  final authorize = Authorize();
  late TicketsCubit _bloc;
  var userMap = jsonDecode(PreferenceUtils.getString("profile")!);

  late TicketsCubit cubit;

  @override
  void initState() {
    var data = User.fromJson(userMap);
    print('data of Shared');
    print(data.toString());
    var id = data.data_user.agent_id;

    super.initState();

    authorize.init(userMap);
    _bloc = BlocProvider.of<TicketsCubit>(context);
    _bloc.loadTickets(id: id, refresh: true);
    _bloc.getTotalTicketcubit();
    cubit = context.read<TicketsCubit>();
    controller = ScrollController()..addListener(_scrollListener);
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    controller.removeListener(_scrollListener);
  }

// ignore: prefer_typing_uninitialized_variables
  void _scrollListener() {
    var data = User.fromJson(userMap);
    var id = data.data_user.agent_id;
    print(controller.position.extentAfter);
    if (controller.position.extentAfter < 500) {
      _bloc.loadTickets(id: id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TicketsCubit, TicketsState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            elevation: 0,
            centerTitle: true,
            title: _buildAppBar(state),
            backgroundColor: kAppBar,
            actions: [
              IconButton(
                  padding: const EdgeInsets.fromLTRB(8.0, 8.0, 0.0, 8.0),
                  icon: SvgPicture.asset(
                    "assets/icon/filter.svg",
                    height: 20.0,
                    color: kWhiteColor,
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
                CupertinoPageRoute(
                    builder: (context) => const NewTicketScreen()),
              ).whenComplete(() {
                setState(() {});
              });
            },
            child: const Icon(
              Icons.add,
              color: Colors.white,
            ),
          ),
          body: SafeArea(child: _buildBody(state)),
        );
      },
    );
  }

  _buildAppBar(TicketsState state) {
    if (state.status == StateStatus.loading) {
      return Text(
        AppString.textLoading,
        style: TextStyleCustom.dynamicLightTextStyle(
            textColor: kWhiteColor,
            fontSize: 14.0,
            fontWeight: FontWeight.w500),
      );
    }
    if (state.status == StateStatus.success) {
      return Item_DropDown(value: state.filter, value2: state.dataTotal);
    }
  }

  _buildBody(TicketsState state) {
    var data = User.fromJson(userMap);
    var id = data.data_user.agent_id;
    return Column(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              authorize.IsViewDepartment('type')
                  ? const SizedBox()
                  : Container(
                      color: kF4F4F4,
                      padding: const EdgeInsets.symmetric(
                          vertical: 10.0, horizontal: 12.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Department')));
                              },
                              child: Row(
                                children: const [
                                  Flexible(child: Icon(Icons.people_alt_sharp)),
                                  Flexible(
                                    flex: 5,
                                    child: Padding(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 4.0),
                                      child: Text(
                                        AppString.textDepartment,
                                        style: TextStyle(
                                            overflow: TextOverflow.ellipsis),
                                      ),
                                    ),
                                  ),
                                  Flexible(child: Icon(Icons.arrow_drop_down))
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Agent')));
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: const [
                                  Flexible(child: Icon(Icons.person)),
                                  Flexible(
                                    flex: 5,
                                    child: Padding(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 4.0),
                                      child: Text(
                                        AppString.textAgent,
                                        style: TextStyle(
                                            overflow: TextOverflow.ellipsis),
                                      ),
                                    ),
                                  ),
                                  Flexible(child: Icon(Icons.arrow_drop_down))
                                ],
                              ),
                            ),
                          )
                        ],
                      )
                      // RichText(
                      //   // ignore: prefer_const_literals_to_create_immutables
                      //   text: TextSpan(children: <TextSpan>[
                      //     authorize.IsView('dashboard')
                      //         ? const TextSpan(
                      //             text: AppString.textEmployeeAssignee + ':',
                      //             style: TextStyle(
                      //                 fontWeight: FontWeight.bold,
                      //                 fontSize: 15.0,
                      //                 color: Colors.black))
                      //         : const TextSpan(
                      //             text: 'Error',
                      //             style: TextStyle(
                      //                 fontWeight: FontWeight.bold,
                      //                 fontSize: 15.0,
                      //                 color: Colors.black)),
                      //     const TextSpan(text: '   '),
                      //     TextSpan(
                      //         text: nameUser +
                      //             "\t\t Length:" +
                      //             "\t" +
                      //             state.tickets.data.length.toString(),
                      //         style: const TextStyle(color: Colors.black))
                      //   ]),
                      // ),
                      ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    BlocProvider.of<TicketsCubit>(context)
                        .loadTickets(refresh: true, id: id);
                  },
                  child: BlocBuilder<TicketsCubit, TicketsState>(
                    builder: (context, state) {
                      if (state.status == StateStatus.loading) {
                        return ItemLoading(
                          title: AppString.textLoadingWait,
                        );
                      }
                      if (state.status == StateStatus.success) {
                        // final post = state.tickets;
                        // final listtickets = (state as TicketsLoaded).tickets;
                        // ListTicket listtickets = (state as TicketsLoaded).tickets;
                        return _buildTicketsLoaded(state);
                      }
                      if (state.status == StateStatus.failure) {
                        // return _buildTicketsError(data: state.message);
                        return const Center(
                          child: Text(
                              'Mất kết nối với internet\n   Xin hãy kiểm tra lại!'),
                        );
                      } else {
                        // return Text('initializing');
                        return ItemLoading(title: AppString.textLoading);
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

  _buildTicketsLoaded(TicketsState state) {
    return ListView.builder(
      // physics: BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 20.0),
      controller: controller,
      itemBuilder: (context, index) {
        if (index == state.tickets.data.length) {
          if (BlocProvider.of<TicketsCubit>(context).canLoadmore) {
            return const Padding(
              padding: EdgeInsets.only(top: 8.0),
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
                  style: TextStyle(
                    fontSize: 16.0,
                  ),
                ));
          }
        }
        var item = state.tickets.data[index];
        return ItemTicket(
            indexx: index,
            ticket: item,
            contentSystem: item.getTicketsComment!.contentSystem,
            channel: item.channel,
            status: item.status,
            fullnameAssign: item.getTicketsAssign!.fullname,
            fullnameContact: item.getTicketContact.fullname,
            type: item.type,
            priority: item.priority,
            title: item.title,
            id: item.id,
            ticketId: item.ticketId,
            content: item.getTicketsComment!.content,
            datecreate: item.getTicketsComment!.datecreate);
      },
      shrinkWrap: true,
      itemCount: state.tickets.data.length + 1,
    );
  }
}
