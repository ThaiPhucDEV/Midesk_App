import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/model/home/contacts/contact.dart';
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:midesk/screen/navigation/router.dart';
import 'package:path/path.dart';

import '../../../../model/home/contacts/contacts.dart';
import '../../../../utils/app_string.dart';

class ScreenProfile extends StatefulWidget {
  ScreenProfile({Key? key, required this.contact}) : super(key: key);
  Contact contact;
  @override
  State<ScreenProfile> createState() => _ScreenProfileState();
}

class _ScreenProfileState extends State<ScreenProfile> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: _buildBody(context),
    );
  }

  itemTags(String title, var color) {
    return Container(
        child: Text(
          title.toString(),
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: kWhiteColor),
        ),
        padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 10.0),
        color: color);
  }

  _buildBody(BuildContext context) {
    var dataCompany = widget.contact.getCustomer
        .map((e) => Text(e.fullname.toString()))
        .toList();
    //map data to widget
    var itemPhone = widget.contact.phone
        .map((e) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 3.0),
            child: _buildItemPhone(number: e)))
        .toList();
    var itemEmail = widget.contact.email
        .map((e) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 3.0),
            child: Text(e)))
        .toList();
    var itemOwner = widget.contact.getAssginAgent
        .map((e) => Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 2.0, horizontal: 3.0),
              child: itemTags(e.fullname, '#DEDEDE'.HextoColor()),
            ))
        .toList();
    var itemTag = widget.contact.getAllTag
        .map<Widget>((e) => Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 2.0, horizontal: 3.0),
              child: itemTags(e.name, e.color.HextoColor()),
            ))
        .toList();

    ///
    return Container(
      padding: const EdgeInsets.all(15.0),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.only(top: 20.0, bottom: 20.0),
          child: const CircleAvatar(
            radius: 40.0,
            backgroundImage: AssetImage('assets/images/userunknow.png'),
          ),
        ),
        Text(
          widget.contact.fullname,
          style: TextStyle(fontSize: textLarge, fontWeight: FontWeight.w500),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [...itemEmail],
        ),
        SizedBox(height: 5),
        InkWell(
          onTap: () {
            Navigator.pushNamed(context, RoutePaths.screen_createTicket);
          },
          child: Container(
            decoration: BoxDecoration(
                color: kDarkTurquoiseColor,
                borderRadius: BorderRadius.circular(5)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Image.asset(
                'assets/images/ticketplus.png',
                height: 30,
              ),
            ),
          ),
        ),
        SizedBox(height: 15),
        // _buildItem(
        //     AppString.textName + ":",
        //     Text(
        //       widget.contact.fullname.toString(),
        //       style: TextStyle(fontWeight: FontWeight.w500),
        //     )),
        dataCompany.isNotEmpty
            ? _buildItem(
                AppString.textCompany + ':',
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [...dataCompany],
                ))
            : _buildItem(
                AppString.textCompany + ':', const Text(AppString.textUnknow)),
        _buildItem(
            AppString.textPosition + ':', Text('${widget.contact.position} ')),
        // không xóa ,ẩn tạm thời icon Phone
        // _buildItem(
        //     AppString.textPhone + ':',
        //     Column(
        //       children: [...itemPhone],
        //     )),
        Container(
          padding: const EdgeInsets.all(10.0),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
                flex: 1,
                child: Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(AppString.textPhone + ' :'.toString(),
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                )),
            Expanded(
                flex: 2,
                child: Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                        padding: const EdgeInsets.only(left: 15.0),
                        child: Column(
                          children: [...itemPhone],
                        ))))
          ]),
        ),

        Row(children: const [
          Expanded(
            child: Text(' '),
          ),
        ]),
        _buildItem(
            AppString.textEmail + ':',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [...itemEmail],
            )),
        _buildItem(
            AppString.textFacebook + ':',
            Text(
              widget.contact.facebookName.toString(),
            )),
        _buildItem(
            AppString.textZalo + ':',
            Text(
              widget.contact.zaloName.toString(),
            )),
        _buildItem(AppString.textAddress + ":",
            Text(widget.contact.address.toString())),
        (widget.contact.relationTitle != "")
            ? _buildItem(
                AppString.textRelationship + ':',
                itemTags('${widget.contact.relationTitle} ',
                    widget.contact.relationColor.HextoColor()))
            : _buildItem(AppString.textRelationship + ':', const Text('')),
        (widget.contact.groupTitle != "")
            ? _buildItem(
                AppString.textGroup + ' :',
                _buildItemAction('${widget.contact.groupTitle} ',
                    widget.contact.groupColor.HextoColor()))
            : _buildItem(AppString.textGroup + ' :', const Text('')),
        _buildItem(
            AppString.textTag + ':',
            Wrap(
              children: [...itemTag],
            )),
        _buildItem(
            AppString.textOwner + ':',
            Wrap(
              children: [...itemOwner],
            )),
        _buildItem(
            AppString.textCreatedTime + ' :', Text('15/02/2022 (FakeData)')),
        _buildItem(
            AppString.textCreatedBy + ' :', Text('Trần Văn Thành (FakeData)')),
      ]),
    );
  }

  _buildItemAction(dynamic title, var color) {
    return Container(
        child: Text(
          title.toString(),
          textAlign: TextAlign.center,
          style: const TextStyle(color: kWhiteColor),
        ),
        padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 10.0),
        color: color);
  }

  _buildItemPhone({required String number}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 0.0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${number}',
              style: const TextStyle(fontSize: 13.0),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 0.0, right: 8.0),
                  child: PopupMenuButton(
                    icon: Icon(
                      Icons.phone,
                      size: 20,
                    ),
                    offset: const Offset(-10, 50),
                    itemBuilder: (BuildContext context) => [
                      PopupMenuItem(child: Text(AppString.textDiDong)),
                      PopupMenuItem(child: Text(AppString.textZalo)),
                    ],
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
      padding: const EdgeInsets.all(10.0),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
            flex: 1,
            child: Text(title.toString(),
                style: const TextStyle(fontWeight: FontWeight.bold))),
        Expanded(
            flex: 2,
            child: Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                    padding: const EdgeInsets.only(left: 15.0), child: widget)))
      ]),
    );
  }
}
