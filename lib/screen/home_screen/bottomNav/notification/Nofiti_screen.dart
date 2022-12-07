import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/notification_cubit/notification_cubit.dart';
import 'package:midesk/components/text_customize.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/libs/sip_ua.dart';
import 'package:midesk/screen/chat/chat_screen.dart';
import 'package:midesk/screen/home_screen/bottomNav/notification/item_notitication/item_notification.dart';

import 'package:flutter/cupertino.dart';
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

  @override
  Widget build(BuildContext context) {
    var data = User.fromJson(userMap);
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Text(
          AppString.textNotification,
          style: TextStyleCustom.dynamicLightTextStyle(
              textColor: kWhiteColor,
              fontSize: 20.0,
              fontWeight: FontWeight.w500),
        ),
        centerTitle: true,
        backgroundColor: kAppBar,
      ),
      body: Column(children: [
        Expanded(
          flex: 1,
          child: Container(
            decoration: BoxDecoration(color: kF3F3F3),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    context
                        .read<NotificationCubit>()
                        .maskReallAllCubit(id: data.data_user.agent_id)
                        .whenComplete(() =>
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                backgroundColor: Colors.black54,
                                width: 150,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10.0),
                                ),
                                content: const Text(
                                  AppString.textMarkSuccess,
                                  textAlign: TextAlign.center,
                                ))));
                  },
                  child: Text(
                    AppString.textMarkasread,
                    style: TextStyleCustom.dynamicBoldTextStyle(
                        textColor: k03A9F4, fontSize: 14.0),
                  ),
                ),
                const SizedBox(width: 20.0)
              ],
            ),
          ),
        ),
        Expanded(
          flex: 10,
          child: _buildItem(context, data.data_user.agent_id),
        )
      ]),
    );
  }

  _buildItem(BuildContext contextt, var data) {
    return BlocBuilder<NotificationCubit, NotificationState>(
      builder: (context, state) {
        if (state.state == StateNotifiCation.loading) {
          return ItemLoading(title: AppString.textLoadingWait);
        }
        if (state.state == StateNotifiCation.loaded) {
          return RefreshIndicator(
            onRefresh: () async {
              notificationCubit.fechNotifications(id: data);
            },
            child: Container(
              color: kWhiteColor,
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemBuilder: (context, index) {
                  return ItemNotifications(
                      hasView: state.notifications.data[index].hasView,
                      date: state.notifications.data[index].createdAt,
                      title: state.notifications.data[index].title,
                      voidCallback: () async {
                        var id = state.notifications.data[index];
                        await context
                            .read<NotificationCubit>()
                            .maskRealCubit(id: data, idNoti: id.id);
                        Navigator.push(context,
                            CupertinoPageRoute(builder: (context) {
                          return RepositoryProvider(
                            create: (context) =>
                                context.read<TicketRepository>(),
                            child: DetailTicketScreen(
                              id: id.ticketId.toString(),
                              indexx: widget.indexx,
                            ),
                          );
                        })).then((value) {
                          notificationCubit.fechNotifiAfterBack(id: data);
                        });
                      },
                      name: state.notifications.data[index].id.toString(),
                      description: state.notifications.data[index].content);
                },
                itemCount: state.notifications.data.length,
              ),
            ),
          );
        }
        return ItemLoading(title: AppString.textLoading);
      },
    );
  }
}
