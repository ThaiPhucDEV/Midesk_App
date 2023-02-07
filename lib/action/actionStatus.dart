// ignore_for_file: sort_child_properties_last

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';

class actionChangeStatus {
  final states = ValueNotifier<String>('');
  buildItemStatus(BuildContext context, List<dynamic> status, dynamic color,
      ValueNotifier<String> states) {
    var size = MediaQuery.of(context).size;
    return SizedBox(
      height: size.height * 0.25,
      child: ListView.builder(
          padding: EdgeInsets.zero,
          itemBuilder: (context, index) {
            return ValueListenableBuilder(
              builder: (context, value, child) {
                return GestureDetector(
                  onTap: () {
                    // ScaffoldMessenger.of(context).showSnackBar(
                    //     SnackBar(content: Text(status[index].toString()F)));
                    states.value = status[index].toString();
                    Navigator.pop(context);
                  },
                  child: Container(
                      color: Colors.white,
                      margin: const EdgeInsets.symmetric(
                          horizontal: 20.0, vertical: 5.0),
                      padding: const EdgeInsets.all(10.0),
                      child: Row(
                        children: [
                          Text(status[index].toString()),
                          Container(
                            color: color[index],
                            height: 20.0,
                            width: 20.0,
                          )
                        ],
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      )),
                );
              },
              valueListenable: states,
            );
          },
          itemCount: status.length,
          shrinkWrap: true),
    );
  }

  dynamic actionshowDialog(BuildContext context, String txt, Widget widget) {
    return showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.black45,
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (BuildContext buildContext, Animation animation,
            Animation secondaryAnimation) {
          return BlocProvider.value(
            value: context.read<TicketDetailCubit>(),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Container(
                    child: DefaultTextStyle(
                        style: const TextStyle(color: Colors.black),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              child: Text(txt,
                                  style: const TextStyle(
                                      fontSize: 16.0,
                                      fontWeight: FontWeight.bold)),
                              alignment: Alignment.center,
                              padding: const EdgeInsets.only(
                                  top: 20.0, bottom: 15.0),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 20.0),
                              child: Divider(color: Colors.black),
                            ),
                            Container(
                              height:
                                  MediaQuery.of(context).size.height * 0.266,
                              padding: const EdgeInsets.only(bottom: 15.0),
                              child: widget,
                            )
                          ],
                        )),
                    decoration: BoxDecoration(
                      borderRadius:
                          const BorderRadius.all(Radius.circular(15.0)),
                      color: kF4F4F4,
                    )),
              ),
            ),
          );
        });
  }
}
