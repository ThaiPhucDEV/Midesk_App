import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/appdata/HexColor.dart';
import 'package:midesk/model/home/ticket/ticket.dart';

import 'screen_activity.dart';
import 'screen_profile.dart';
import 'screen_tickets_contact.dart';

class ScreenInformation extends StatefulWidget {
  ScreenInformation({Key? key, required this.name}) : super(key: key);
  Ticket name;
  @override
  State<ScreenInformation> createState() => _ScreenInformationState();
}

class _ScreenInformationState extends State<ScreenInformation> {
  @override
  Widget build(BuildContext context) {
    var _dbTab = ['Profile', 'Ticket', 'Activity'];
    var ticket = Ticket.fakeData.first;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          bottom: TabBar(
            indicator: BoxDecoration(
              color: Colors.grey,
            ),
            indicatorColor: Colors.redAccent,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.black,
            tabs: _dbTab
                .map((e) => Tab(
                      height: 40.0,
                      text: e,
                    ))
                .toList(),
          ),
          backgroundColor: '#69BC86'.ConvertHextoColor(),
          automaticallyImplyLeading: false,
          title: _buildAppBar(context),
        ),
        body: Container(
          child: Center(
            child: TabBarView(
              children: [
                ScreenProfile(ticket: widget.name),
                ScreenTicketsContact(
                  ticket: ticket,
                ),
                ScreenActivity(
                  ticket: widget.name,
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  _buildAppBar(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    var height = MediaQuery.of(context).size.height;
    return Container(
      color: '#69BC86'.ConvertHextoColor(),
      width: width,
      height: height * 0.07,
      child: Padding(
        padding: EdgeInsets.only(top: 5.0),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 1,
                  // width: MediaQuery.of(context).size.width * 0.1,
                  child: IconButton(
                    alignment: Alignment.centerLeft,
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: Icon(
                      Icons.keyboard_backspace_rounded,
                      color: Colors.black,
                    ),
                  ),
                ),
                Expanded(
                  flex: 8,
                  child: Align(
                    alignment: Alignment.center,
                    child: Text(
                      widget.name.createby.toString(),
                      style: TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.bold,
                          color: Colors.black),
                    ),
                  ),
                ),
                Expanded(
                    flex: 1,
                    child: IconButton(
                      icon: Image.asset(
                        'assets/images/pen-edit.png',
                        width: 14.0,
                        height: 14.0,
                      ),
                      onPressed: () {},
                    ))
              ],
            ),
            Container(
              decoration: BoxDecoration(
                  border: Border.all(
                      width: 0.5, color: '#BDBDBD'.ConvertHextoColor())),
            )
          ],
        ),
      ),
    );
  }
}
