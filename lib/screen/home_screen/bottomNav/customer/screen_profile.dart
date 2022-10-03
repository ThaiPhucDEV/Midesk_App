import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/model/home/ticket/ticket.dart';

class ScreenProfile extends StatefulWidget {
  ScreenProfile({Key? key, required this.ticket}) : super(key: key);
  Ticket ticket;
  @override
  State<ScreenProfile> createState() => _ScreenProfileState();
}

class _ScreenProfileState extends State<ScreenProfile> {
  final _random = Random();
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    var dataImage;
  }

  var dataImage = [
    'assets/images/user_2.png',
    'assets/images/user_3.png',
    'assets/images/user_4.png',
    'assets/images/user_5.png',
    'assets/images/user_2.png',
    'assets/images/user_5.png',
    'assets/images/user_4.png'
  ];
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: _buildBody(),
    );
  }

  Container _buildBody() {
    var element = dataImage[_random.nextInt(dataImage.length)];
    return Container(
      padding: EdgeInsets.all(15.0),
      child: Column(children: [
        Container(
          padding: EdgeInsets.only(top: 20.0, bottom: 10.0),
          child: ClipOval(
            child: Image.asset(
              element.toString(),
              width: 105.0,
              height: 105.0,
            ),
          ),
        ),
        _buildItem(
            'Name:',
            Text(
              widget.ticket.createby.toString(),
              style: TextStyle(
                  color: '#69BC86'.ConvertHextoColor(),
                  fontWeight: FontWeight.w500),
            )),
        _buildItem(
            'Company:',
            Text(
                'Ngân hàng thương mại cổ phần Ngoại thương Việt Nam (Vietcombank)')),
        _buildItem('Position:', Text('Giám sát')),
        _buildItem(
            'Phone:',
            Column(
              children: [
                _buildItemPhone(
                  number: '09095467482',
                ),
                _buildItemPhone(
                  number: '0919774984',
                ),
                _buildItemPhone(
                  number: '0375019471',
                ),
              ],
            )),
        _buildItem('Email:', Text('mitek.group@gmail.com')),
        _buildItem(
            'Facebook:',
            Text(
              widget.ticket.createby.toString(),
            )),
        _buildItem(
            'Zalo:',
            Text(
              widget.ticket.createby.toString(),
            )),
        _buildItem('Address:',
            Text('271/10 An dương vương , Quận 5 , Tp.Hồ Chí Minh')),
        _buildItem('Relationship:', _buildItemAction('Lead', Colors.green)),
        _buildItem('Group:', _buildItemAction('Direct Marketing', Colors.blue)),
        _buildItem('Tag:', _buildItemAction('Midesk', Colors.greenAccent)),
        _buildItem('Owner:', _buildItemAction('Hoàng Anh', Colors.redAccent)),
      ]),
    );
  }

  _buildItemAction(String title, Color color) {
    return Container(
      child: Text(
        title.toString(),
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white),
      ),
      padding: EdgeInsets.symmetric(vertical: 2.0, horizontal: 10.0),
      color: color,
    );
  }

  _buildItemPhone({required String number}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3.0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${number}',
              style: TextStyle(fontSize: 13.0),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 0.0, right: 8.0),
                  child: InkWell(
                    child: Icon(
                      Icons.call_outlined,
                      size: 20.0,
                    ),
                    onTap: () {},
                  ),
                ),
                InkWell(
                  child: SvgPicture.asset(
                    'assets/icon/chat-profile.svg',
                    width: 20.0,
                    height: 20.0,
                  ),
                  onTap: () {},
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  _buildItem(String title, Widget widget) {
    return Container(
      padding: EdgeInsets.all(10.0),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
            flex: 1,
            child: Text(title.toString(),
                style: TextStyle(fontWeight: FontWeight.bold))),
        Expanded(
            flex: 2,
            child: Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                    padding: EdgeInsets.only(left: 15.0), child: widget)))
      ]),
    );
  }
}
