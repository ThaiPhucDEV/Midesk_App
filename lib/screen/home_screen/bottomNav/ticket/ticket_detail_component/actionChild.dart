import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../../accessories/size/size.dart';
import '../../../../../accessories/style/HexColor.dart';
import '../../../../../utils/app_string.dart';

class ActionChild extends StatefulWidget {
  const ActionChild({super.key});

  @override
  State<ActionChild> createState() => _ActionChildState();
}

class _ActionChildState extends State<ActionChild> {
  int index = 0;
  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }

  _buildActionCon(BuildContext context) {
    return showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.black45,
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (BuildContext buildContext, Animation animation, Animation secondaryAnimation) {
          return Center(
            child: Container(
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(15.0)),
                color: kBackGroundParentChild,
              ),
              width: MediaQuery.of(context).size.width - 40,
              height: MediaQuery.of(context).size.height * 0.53,
              padding: const EdgeInsets.all(20),
              child: DefaultTextStyle(
                style: const TextStyle(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildItemParentChild(context),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(children: [
                          index != null && index! % 3 == 0
                              ? GestureDetector(
                                  child: _buildConTicket('Solved', '#1445', '55 minutes ago', 'Cuộc gọi nhỡ tờ số điện thoại 0987132111',
                                      'Chỉ định xử lí:', 'Mặc định/Nguyễn Hằng', kSolvedStatus),
                                  onTap: () {
                                    Navigator.pop(context);
                                    // ScaffoldMessenger.of(context).showSnackBar(
                                    //     const SnackBar(
                                    //         content:
                                    //             Text('Hello i am Snackbar')));
                                  },
                                )
                              : Column(children: [
                                  _buildConTicket('Open', '#1992', '31 minutes ago', 'Tư vấn chăm sóc khách hàng', 'Chỉ định xử lí:',
                                      'Mặc định/Ngọc Thùy', kOpenStatus),
                                  _buildConTicket(
                                      'Pending',
                                      '#1992',
                                      '44 minutes ago',
                                      'Chăm sóc khách hàng của doanh nghiệp và dịch vụ, vexere ,tân cảng và một số doanh nghiệp khác',
                                      'Chỉ định xử lí:',
                                      'Mặc định/Hiếu Hồ',
                                      kPendingStatus),
                                  _buildConTicket('Open', '#1992', '28 minutes ago', 'Tư vấn chăm sóc khách hàng', 'Chỉ định xử lí:',
                                      'Mặc định/Ngọc Thùy', kOpenStatus)
                                ]),
                        ]),
                      ),
                    )
                  ],
                ),
              ),
            ),
          );
        });
  }

  _buildItemParentChild(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
        AppString.textParentChildRelationship,
        style: TextStyle(
          color: Colors.black,
          decoration: TextDecoration.none,
          fontWeight: FontWeight.bold,
          fontSize: textLarge,
        ),
      ),
      const Divider(
        color: Colors.black,
        thickness: 1.0,
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: 8.0, top: 5.0),
        child: index != null && index! % 3 == 0
            ? Text(
                AppString.textParentticket,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: textMedium,
                  fontWeight: FontWeight.w500,
                  decoration: TextDecoration.none,
                ),
              )
            : Text(
                '3 Child ticket',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: textMedium,
                  fontWeight: FontWeight.w500,
                  decoration: TextDecoration.none,
                ),
              ),
      ),
    ]);
  }

  _buildConTicket(String status, String id, String minutes, String title, String action, String nameAssignee, Color color) {
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 5.0),
        child: Container(
            decoration: const BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(10.0)), color: kE7E7E7),
            child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Container(
                      width: MediaQuery.of(context).size.width * 0.135,
                      color: color,
                      child: Center(child: Text(status, style: TextStyle(color: Colors.white, fontSize: textMiniSmall))),
                      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
                    ),
                    Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: DefaultTextStyle(
                            style: const TextStyle(), child: Text(id, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)))),
                    Padding(
                        padding: const EdgeInsets.only(left: 12.0),
                        child: DefaultTextStyle(
                            style: const TextStyle(),
                            child: Text(minutes, style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 12.0, color: kAppBar))))
                  ]),
                  Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10.0),
                      child: DefaultTextStyle(
                          style: const TextStyle(),
                          child: Text(title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.w500, color: k009C50)))),
                  Row(children: [
                    Padding(
                        padding: const EdgeInsets.only(right: 10.0),
                        child: DefaultTextStyle(style: const TextStyle(), child: Text(action, style: const TextStyle(color: kAppBar)))),
                    DefaultTextStyle(
                        style: const TextStyle(), child: Text(nameAssignee, style: const TextStyle(fontWeight: FontWeight.w500, color: k242424)))
                  ])
                ]))));
  }
}
