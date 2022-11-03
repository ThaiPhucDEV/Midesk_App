import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/model/home/contacts/contact.dart';
import 'package:midesk/model/home/ticket/ticket.dart';

import '../../../../model/home/contacts/contacts.dart';

class ScreenProfile extends StatefulWidget {
  ScreenProfile({Key? key, required this.contact}) : super(key: key);
  Contact contact;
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
          style: TextStyle(color: Colors.black),
        ),
        padding: EdgeInsets.symmetric(vertical: 2.0, horizontal: 10.0),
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
              child: itemTags(e.fullname, '#DEDEDE'.ConvertHextoColor()),
            ))
        .toList();
    var itemTag = widget.contact.getAllTag
        .map<Widget>((e) => Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 2.0, horizontal: 3.0),
              child: itemTags(e.name, e.color.ConvertHextoColor()),
            ))
        .toList();

    ///
    return Container(
      padding: EdgeInsets.all(15.0),
      child: Column(children: [
        Container(
          padding: EdgeInsets.only(top: 20.0, bottom: 20.0),
          child: const CircleAvatar(
            radius: 40.0,
            backgroundImage: AssetImage('assets/images/userunknow.png'),
          ),
        ),
        _buildItem(
            'Name:',
            Text(
              widget.contact.fullname.toString(),
              style: TextStyle(
                  color: '#69BC86'.ConvertHextoColor(),
                  fontWeight: FontWeight.w500),
            )),
        dataCompany.isNotEmpty
            ? _buildItem(
                'Company:',
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [...dataCompany],
                ))
            : _buildItem('Company:', const Text('Unknow')),
        _buildItem('Position:', Text('${widget.contact.position} ')),
        itemPhone.isNotEmpty
            ? _buildItem(
                'Phone:',
                Column(
                  children: [...itemPhone],
                ))
            : _buildItem('Phone:', Text('Unknow')),
        itemEmail.isNotEmpty
            ? _buildItem(
                'Email:',
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [...itemEmail],
                ))
            : _buildItem('Email:', const Text('Unknow')),
        _buildItem(
            'Facebook:',
            Text(
              widget.contact.facebookName.toString(),
            )),
        _buildItem(
            'Zalo:',
            Text(
              widget.contact.zaloName.toString(),
            )),
        _buildItem('Address:', Text(widget.contact.address.toString())),
        (widget.contact.relationTitle != "")
            ? _buildItem(
                'Relationship:',
                itemTags('${widget.contact.relationTitle} ',
                    widget.contact.relationColor.ConvertHextoColor()))
            : _buildItem('Relationship:', Text('')),
        (widget.contact.groupTitle != "")
            ? _buildItem(
                'Group:',
                _buildItemAction('${widget.contact.groupTitle} ',
                    widget.contact.groupColor.ConvertHextoColor()))
            : _buildItem('Group:', Text('')),
        _buildItem(
            'Tag:',
            Wrap(
              children: [...itemTag],
            )),
        _buildItem(
            'Owner:',
            Wrap(
              children: [...itemOwner],
            )),
      ]),
    );
  }

  _buildItemAction(dynamic title, var color) {
    return Container(
        child: Text(
          title.toString(),
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black),
        ),
        padding: EdgeInsets.symmetric(vertical: 2.0, horizontal: 10.0),
        color: color);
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
                    onTap: () {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text('$number')));
                    },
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
