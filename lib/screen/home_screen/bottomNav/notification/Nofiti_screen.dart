import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:midesk/components/snackCustom.dart';
import 'package:midesk/utils/accessories/style/HexColor.dart';
import 'package:midesk/bloc/notification_cubit/notification_cubit.dart';
import 'package:midesk/components/text_customize.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/libs/widgets/widget_emptydata.dart';
import 'package:midesk/screen/home_screen/bottomNav/notification/item_notitication/item_notification.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/component/shimmer.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:midesk/utils/funtion_common.dart';
import 'package:midesk/utils/translateError.dart';
import '../../../../model/user/User.dart';
import '../../../../model/user/user_locator.dart';
import '../../../../service/service_location.dart';
import '../../../../utils/app_string.dart';
import '../../../../utils/preference_utils.dart';
import '../../../navigation/Argument/agrument.dart';
import '../../../navigation/router.dart';

class NotifiScreen extends StatefulWidget {
  NotifiScreen({Key? key, required this.controllerScroll}) : super(key: key);
  ScrollController? controllerScroll;
  int? indexx;
  @override
  State<NotifiScreen> createState() => _NotifiScreenState();
}

class _NotifiScreenState extends State<NotifiScreen> {
  late NotificationCubit cubit;

  //final _firebase = ServiceFireBase();
  int id = 0;

  @override
  void initState() {
    super.initState();
    cubit = context.read<NotificationCubit>();
    //_firebase.init();
    // await Firebase.initializeApp();
    FirebaseMessaging.onMessage.listen(firebaseMessagingBackgroundHandler);
    id = locator.get<UserLocator>().getId();
    cubit.fetchNotifications(id: id);
    widget.controllerScroll?.addListener(_scrollListener);
    cubit.initSocket();
    // bloc.initTotal();
  }

  Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
    print("[FCM] Handling a background message call API NOTIFI: ${message}");
    cubit.fetchNotifications(id: id);
  }

  void _scrollListener() {
    if (mounted) {
      if (widget.controllerScroll?.position.pixels == widget.controllerScroll?.position.maxScrollExtent) {
        cubit.loadMoreNotifications(id: locator.get<UserLocator>().getId());
      }
    }
  }

  @override
  void dispose() {
    // TODO: implement dispose
    // widget.controllerScroll?.removeListener(_scrollListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String contentAlert = translation(context).markSuccess;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        title: Text(
          translation(context).notification,
          style: TextStyleCustom.dynamicLightTextStyle(textColor: kWhiteColor, fontSize: 20.0, fontWeight: FontWeight.w500),
        ),
        centerTitle: true,
      ),
      body: BlocConsumer<NotificationCubit, NotificationState>(listener: (context, state) {
        if (state.state == StateNotifiCation.successMarkAsRead) {
          MySnackBar.showSnackBar(
            context,
            title: contentAlert,
            color: kThemeApp,
            icon: SizedBox(height: 25.0, width: 25.0, child: Lottie.asset('assets/lottie/checked.json', animate: true, height: 25.0, width: 25.0)),
          );
          // ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          //     padding: const EdgeInsets.all(6.0),
          //     backgroundColor: kThemeApp.withOpacity(0.9),
          //     behavior: SnackBarBehavior.floating,
          //     shape: RoundedRectangleBorder(
          //       borderRadius: BorderRadius.circular(10.0),
          //     ),
          //     content: Row(
          //       mainAxisSize: MainAxisSize.min,
          //       children: [
          //         SizedBox(
          //             height: 30.0,
          //             width: 30.0,
          //             child: Lottie.asset('assets/lottie/checked.json', animate: true, height: 35.0, width: 35.0)),
          //         const SizedBox(width: 5.0),
          //         Text(translation(context).markSuccess, textAlign: TextAlign.center),
          //       ],
          //     )));
        }
        if (state.state == StateNotifiCation.handleByStatusCode || state.state == StateNotifiCation.noInternet) {
          showDialog(
            context: context,
            builder: (context) {
              return Container(
                color: Colors.black26.withOpacity(0.2),
                child: CupertinoAlertDialog(
                  title: Text(FunctionCommon.getAlert(state.message)),
                  actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text("OK"))],
                  content: Center(
                      child: Text(
                    TranslateError.changeLanguageError(state.message),
                    style: TextStyleCustom.dynamicLightTextStyle(
                        // fontStyle: FontStyle.italic,
                        fontSize: 13,
                        fontWeight: FontWeight.w300),
                  )),
                ),
              );
            },
          );
        }
      }, builder: (context, state) {
        // if (state.state == StateNotifiCation.failure) {
        //   return Center(
        //       child: Text(
        //     state.message,
        //     style:
        //         TextStyleCustom.dynamicLightTextStyle(fontStyle: FontStyle.italic, fontSize: 13, fontWeight: FontWeight.w300),
        //   ));
        // }

        if (state.state == StateNotifiCation.loading) {
          // return ItemLoading();
          return LoadingShimmer.loadingShimmer(type: TypeLoading.notification);
        }
        // if (state.state == StateNotifiCation.success) {
        if (state.state == StateNotifiCation.success ||
            state.state == StateNotifiCation.handleByStatusCode ||
            state.state == StateNotifiCation.noInternet) {
          return Stack(
            children: [
              Column(
                children: [
                  Container(
                      height: 40,
                      decoration: const BoxDecoration(color: kF3F3F3),
                      child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                        TextButton(
                            onPressed: () async {
                              await cubit.maskReadAllCubit(id: id);
                            },
                            child: Text(
                              translation(context).markAllRead,
                              style: TextStyleCustom.dynamicBoldTextStyle(textColor: k03A9F4, fontSize: 14.0),
                            )),
                        const SizedBox(width: 20.0)
                      ])),
                  Expanded(flex: 10, child: _buildItem(context, id))
                ],
              ),
            ],
          );
        }
        return EmptyData();
      }
          // return LoadingShimmer.loadingShimmer(type: TypeLoading.notification);
          // },
          ),
    );
  }

  _buildItem(BuildContext contextt, int data) {
    return BlocBuilder<NotificationCubit, NotificationState>(
      builder: (context, state) {
        return RefreshIndicator(
          onRefresh: () async {
            cubit.fetchNotifications(id: data, refresh: true);
          },
          child: Container(
            color: kWhiteColor,
            child: Column(
              children: [
                state.notifications.isNotEmpty
                    ? Expanded(
                        child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            shrinkWrap: true,
                            controller: widget.controllerScroll,
                            padding: const EdgeInsets.only(top: 5.0),
                            itemBuilder: (context, index) {
                              if (index == state.notifications.length) {
                                if (state.canLoadmore) {
                                  return const Padding(
                                      padding: EdgeInsets.symmetric(vertical: 8.0),
                                      child: Align(alignment: Alignment.center, child: CircularProgressIndicator(color: kThemeApp)));
                                } else {
                                  return Container(
                                      padding: const EdgeInsets.all(10.0),
                                      alignment: Alignment.center,
                                      child: Text(
                                        '',
                                        // translation(context).noNotifiToLoad,
                                        style: TextStyle(fontSize: 14.0, color: Colors.black54),
                                      ));
                                }
                              }
                              return Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                                child: ItemNotifications(
                                    hasView: state.notifications[index].hasView,
                                    date: state.notifications[index].createdAt,
                                    title: state.notifications[index].title,
                                    ticket_title: state.notifications[index].title,
                                    voidCallback: () async {
                                      var id = state.notifications[index];
                                      cubit.maskReadCubit(id: data, idNoti: id.id);

                                      // ignore: use_build_context_synchronously
                                      Navigator.pushNamed(context, RoutePaths.screen_ticketDetail, arguments: ArgDetailTicket(id: id.ticketId))
                                          .then((value) {
                                        cubit.fetchNotifications(id: data);
                                        print('id notifi $data');
                                      });
                                    },
                                    name: state.notifications[index].id.toString(),
                                    description: state.notifications[index].content ?? "Unknown"),
                              );
                            },
                            itemCount: state.notifications.length + 1),
                      )
                    : Expanded(
                        child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                              height: MediaQuery.of(context).size.height - 260.0,
                              child: Column(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [const SizedBox(), EmptyData(), const SizedBox()]))
                        ],
                      ))
              ],
            ),
          ),
        );
      },
    );
  }
}
