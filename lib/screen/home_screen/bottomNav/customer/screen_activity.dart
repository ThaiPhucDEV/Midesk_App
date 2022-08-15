import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:midesk/accessories/size/scale_size.dart';

class ScreenActivity extends StatefulWidget {
  const ScreenActivity({Key? key}) : super(key: key);

  @override
  State<ScreenActivity> createState() => _ScreenActivityState();
}

class _ScreenActivityState extends State<ScreenActivity> {
  List<String> icons = [
    'assets/icon/icon-chat.svg',
    'assets/icon/icon-phone.svg',
    'assets/icon/icon-phone-mess.svg',
    'assets/icon/icon-chat.svg',
    'assets/icon/icon-phone.svg',
    'assets/icon/icon-phone-mess.svg',
    'assets/icon/icon-chat.svg',
    'assets/icon/icon-phone.svg',
    'assets/icon/icon-phone-mess.svg',
    'assets/icon/icon-chat.svg',
  ];
  List<String> dataActivity = [
    'Ngọc Thùy đã gửi tin nhắn SMS cho 0303992889',
    'Outbound campaing : Giữ tháng 9',
    'Nguyễn Lâm vừa gọi ra 03032212432. Trạng thái : no answer',
    'Ngọc Thùy đã gửi tin nhắn SMS cho 0303992889',
    'Outbound campaing : Giữ tháng 1',
    'Trần Minh vừa gọi ra 03032212432. Trạng thái :  answer',
    'Ngọc Thùy đã gửi tin nhắn SMS cho 0303992889',
    'Outbound campaing : Giữ tháng 11',
    'Văn Đức vừa gọi ra 03032212432. Trạng thái : answer',
    'Ngọc Thùy đã gửi tin nhắn SMS cho 0303992889',
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemBuilder: (context, index) {
        return _buildItemActivity(context, icons, index, dataActivity);
      },
      itemCount: 10,
      shrinkWrap: true,
    );
  }

  Widget _buildItemActivity(BuildContext context, List<String> icon, int index,
      List<String> dataActi) {
    return Container(
      padding: EdgeInsets.only(left: 15.0),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Column(
          children: [
            Padding(
                padding: EdgeInsets.only(bottom: 5.0, top: 20.0),
                child: SvgPicture.asset(
                  icon[index],
                  width: 22.0,
                  height: 22.0,
                )),
            RotatedBox(
              quarterTurns: 1,
              child: Container(
                  width: 40.0,
                  child: Divider(
                    color: Colors.grey,
                    thickness: 1,
                  )),
            )
          ],
        ),
        Container(
          padding: EdgeInsets.fromLTRB(10.0, 10.0, 0.0, 0.0),
          width: MediaQuery.of(context).size.width * 0.8,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '25 jul 2020',
                style: TextStyle(color: Colors.grey),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5.0),
                child: Text(
                  dataActivity[index].toString(),
                  maxLines: 15,
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
              Text(
                'Xem chi tiết',
                style: TextStyle(color: Colors.greenAccent),
              )
            ],
          ),
        )
      ]),
    );
  }
}
