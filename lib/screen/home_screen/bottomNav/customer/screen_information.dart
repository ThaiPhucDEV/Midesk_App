import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/appdata/HexColor.dart';
import 'package:midesk/model/home/ticket/ticket.dart';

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
    var db = Ticket.fakeData.first;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          bottom: TabBar(
            indicatorColor: Colors.redAccent,
            labelColor: Colors.black,
            tabs: [
              Tab(
                text: 'Profile',
              ),
              Tab(
                text: 'Ticket',
              ),
              Tab(
                text: 'Activity',
              ),
            ],
          ),
          backgroundColor: '#FFFFFF'.ConvertHextoColor(),
          automaticallyImplyLeading: false,
          title: _buildAppBar(context),
        ),
        body: Container(
          child: Center(
            child: TabBarView(
              children: [
                ScreenProfile(ticket: widget.name),
                ScreenTicketsContact(
                  ticket: db,
                ),
                Icon(Icons.directions_bike),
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
    return SizedBox(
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
                      Navigator.maybePop(context);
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
                      iconSize: 24.0,
                      icon: Icon(
                        Icons.draw_outlined,
                        color: Colors.black,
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
