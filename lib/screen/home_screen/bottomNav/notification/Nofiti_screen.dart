import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/notification_cubit/notification_cubit.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/libs/sip_ua.dart';
import 'package:midesk/screen/chat/chat_screen.dart';
import 'package:midesk/screen/home_screen/bottomNav/notification/item_notitication/item_notification.dart';

import '../../../../model/user/User.dart';
import '../../../../respository/ticket_repository.dart';
import '../../../../utils/app_string.dart';
import '../../../../utils/preference_utils.dart';
import '../ticket/screen/screen_details_ticket.dart';

class NotifiScreen extends StatefulWidget {
  NotifiScreen({Key? key}) : super(key: key);
  int? indexx;
  @override
  State<NotifiScreen> createState() => _NotifiScreenState();
}

class _NotifiScreenState extends State<NotifiScreen> {
  late final NotificationCubit notificationCubit;

  var userMap = jsonDecode(PreferenceUtils.getString("profile")!);
  @override
  void initState() {
    var data = User.fromJson(userMap);
    super.initState();
    notificationCubit = BlocProvider.of<NotificationCubit>(context);
    notificationCubit.fechNotifications(id: data.data_user.agent_id);
  }

  _buildAppBar() {
    return const Text(
      AppString.textNotification,
      style: TextStyle(
        color: Colors.black,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: _buildAppBar(),
        centerTitle: true,
        backgroundColor: kAppBar,
      ),
      body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          flex: 1,
          child: Container(
            decoration: BoxDecoration(
                border:
                    Border(bottom: BorderSide(color: Colors.grey, width: 0.5))),
            child: Row(
              children: [
                const Expanded(
                    flex: 6,
                    child: Padding(
                      padding: EdgeInsets.only(left: 10.0),
                      child: Text(
                        'All Notification',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    )),
                const Expanded(
                    flex: 1,
                    child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'All',
                          style: TextStyle(
                              color: Colors.blue, fontWeight: FontWeight.bold),
                        ))),
                Expanded(
                  flex: 1,
                  child: IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.more_vert),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 10,
          child: _buildItem(context),
        )
      ]),
    );
  }

  _buildItem(BuildContext contextt) {
    final SIPUAHelper _helper = SIPUAHelper();
    return BlocBuilder<NotificationCubit, NotificationState>(
      builder: (context, state) {
        if (state.state == StateNotifiCation.loading) {
          return ItemLoading(title: AppString.textLoadingWait);
        }
        if (state.state == StateNotifiCation.loaded) {
          return ListView.builder(
            padding: EdgeInsets.only(top: 8.0),
            itemBuilder: (context, index) {
              return ItemNotifications(
                  date: state.notifications.data[index].createdAt,
                  title: state.notifications.data[index].title,
                  voidCallback: () {
                    Navigator.push(context,
                        MaterialPageRoute(builder: (context) {
                      var id = state.notifications.data[index].ticketId;
                      return RepositoryProvider(
                        create: (context) => context.read<TicketRepository>(),
                        child: DetailTicketScreen(
                          id: id.toString(),
                          indexx: widget.indexx,
                        ),
                      );
                    }));
                  },
                  name: state.notifications.data[index].id.toString(),
                  description: state.notifications.data[index].content);
            },
            itemCount: state.notifications.data.length,
          );
        }
        return ItemLoading(title: AppString.textLoading);
      },
    );
  }
}
