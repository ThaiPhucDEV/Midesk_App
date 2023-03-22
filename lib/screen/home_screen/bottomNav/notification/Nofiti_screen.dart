import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/notification_cubit/notification_cubit.dart';
import 'package:midesk/components/text_customize.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/screen/home_screen/bottomNav/notification/item_notitication/item_notification.dart';

import '../../../../model/user/User.dart';
import '../../../../utils/app_string.dart';
import '../../../../utils/preference_utils.dart';
import '../../../navigation/Argument/agrument.dart';
import '../../../navigation/router.dart';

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
    super.initState();
    var data = User.fromJson(userMap);
    notificationCubit = BlocProvider.of<NotificationCubit>(context);
    notificationCubit.fetchNotifications(id: data.data_user.agent_id);
  }

  @override
  Widget build(BuildContext context) {
    var data = User.fromJson(userMap);
    int id = data.data_user.agent_id;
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
      body: BlocBuilder<NotificationCubit, NotificationState>(
        builder: (context, state) {
          if (state.state == StateNotifiCation.failure) {
            return Center(
                child: Text(
              state.message,
              style: TextStyleCustom.dynamicLightTextStyle(
                  fontStyle: FontStyle.italic,
                  fontSize: 13,
                  fontWeight: FontWeight.w300),
            ));
          }
          return Column(children: [
            Container(
              height: 40,
              decoration: const BoxDecoration(color: kF3F3F3),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {
                      context
                          .read<NotificationCubit>()
                          .maskReadAllCubit(id: id)
                          .whenComplete(() => ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(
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
            Expanded(
              flex: 10,
              child: _buildItem(context, id),
            )
          ]);
        },
      ),
    );
  }

  _buildItem(BuildContext contextt, int data) {
    return BlocBuilder<NotificationCubit, NotificationState>(
      builder: (context, state) {
        return Stack(children: [
          RefreshIndicator(
            onRefresh: () async {
              notificationCubit.fetchNotifications(id: data);
            },
            child: Container(
              color: kWhiteColor,
              child: ListView.builder(
                padding: EdgeInsets.only(top: 5.0),
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: ItemNotifications(
                        hasView: state.notifications[index]['hasView'],
                        date: state.notifications[index]['created_at'],
                        title: state.notifications[index]['title'],
                        ticket_title: state.notifications[index]
                            ['ticket_title'],
                        voidCallback: () async {
                          var id = state.notifications[index];
                          await context
                              .read<NotificationCubit>()
                              .maskReadCubit(id: data, idNoti: id['id']);
                          // ignore: use_build_context_synchronously
                          // Navigator.push(context,
                          //     MaterialPageRoute(builder: (context) {
                          //   return DetailTicketScreen(
                          //     id: id['ticket_id'],
                          //     indexx: widget.indexx,
                          //     titleTicket: state.notifications[index]
                          //         ['ticket_title'],
                          //   );
                          // }))
                          Navigator.pushNamed(
                                  context, RoutePaths.screen_ticketDetail,
                                  arguments:
                                      ArgDetailTicket(id: id['ticket_id']))
                              .then((value) {
                            notificationCubit.fetchNotificationAfterBack(
                                id: data);
                          });
                        },
                        name: state.notifications[index]['id'].toString(),
                        description:
                            state.notifications[index]['content'] ?? "Unknown"),
                  );
                },
                itemCount: state.notifications.length,
              ),
            ),
          ),
          if (state.state == StateNotifiCation.loading)
            LoadingWidget(title: AppString.textLoadingWait)
        ]);
      },
    );
  }
}
