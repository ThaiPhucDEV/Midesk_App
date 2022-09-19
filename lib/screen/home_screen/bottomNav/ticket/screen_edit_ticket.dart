import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/appdata/HexColor.dart';
import 'package:midesk/appdata/size.dart';
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:midesk/model/home/ticket/ticket2/tickets.dart';

import '../../../../model/home/ticket/ticket2/ticket_model.dart';

class ScreenEditTicket extends StatefulWidget {
  ScreenEditTicket({Key? key, required this.ticket}) : super(key: key);
  Data ticket;
  @override
  State<ScreenEditTicket> createState() => _ScreenEditTicketState();
}

class _ScreenEditTicketState extends State<ScreenEditTicket> {
  TextEditingController _controllerTitle = TextEditingController();
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _controllerTitle = TextEditingController(text: widget.ticket.title);
  }

  buildColorStatus(BuildContext context) {
    Color color;
    var value = widget.ticket.status.toString();
    if (value == 'Open') {
      color = '#C80000'.ConvertHextoColor();
    } else if (value == 'Solved') {
      color = Colors.grey;
    } else if (value == 'New') {
      color = '#B9B811'.ConvertHextoColor();
    } else if (value == 'Pending') {
      color = '#15BDE9'.ConvertHextoColor();
    } else {
      color = Colors.green;
    }
    return color;
  }

  buildColorPriority(BuildContext context, String value) {
    Color color;
    if (value == 'Urgent') {
      color = '#F83636'.ConvertHextoColor();
    } else if (value == 'High') {
      color = '#C8342A'.ConvertHextoColor();
    } else if (value == 'Normal') {
      color = '#65CC14'.ConvertHextoColor();
    } else if (value == 'Low') {
      color = '#9715E7'.ConvertHextoColor();
    } else {
      color = Colors.green;
    }
    return color;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: SafeArea(
            child: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildAppBar(context),
          _buildLineAppbar(),
          Padding(
            padding:
                const EdgeInsets.symmetric(vertical: 15.0, horizontal: 20.0),
            child: TextFormField(
              style: TextStyle(fontWeight: FontWeight.w500),
              maxLines: 10,
              minLines: 1,
              controller: _controllerTitle,
              decoration: InputDecoration(
                border: InputBorder.none,
              ),
            ),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _buildItemAction(
                'Status',
                _buildColorBackground(
                    buildColorStatus(context), '${widget.ticket.status}')),
            _buildItemAction(
                'Priority',
                _buildColorBackground(
                    buildColorPriority(
                        context, widget.ticket.channel.toString()),
                    '${widget.ticket.channel}')),
            _buildItemAction(
                'Assignee',
                Text(
                  //     '${widget.ticket.createby}',
                  'Hoàng Hưng',
                  style: TextStyle(
                    color: Colors.grey,
                    overflow: TextOverflow.ellipsis,
                  ),
                )),
            _buildItemAction(
                'Category',
                Text('Tư vấn bán hàng',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey))),
            _buildItemAction(
                'Tag',
                _buildColorBackground(
                    '#4122FF'.ConvertHextoColor(), 'Sản phẩm')),
            _buildItemAction(
                'Label',
                _buildColorBackground(
                    '#B8AB3A'.ConvertHextoColor(), 'Bảo hành')),
          ])
        ],
      ),
    )));
  }

  _buildColorBackground(Color color, String title) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 5.0, horizontal: 5.0),
      color: color,
      child: Center(
          child: Text(
        title,
        style: TextStyle(color: Colors.white),
      )),
    );
  }

  _buildItemAction(String title, dynamic value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.0, horizontal: 20.0),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                child: Text(
                  title,
                  style: TextStyle(fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
                width: MediaQuery.of(context).size.width * 0.3,
              ),
              Container(
                child: value,
                //  width: MediaQuery.of(context).size.width * 0.4
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Divider(
              thickness: 1,
            ),
          )
        ],
      ),
    );
  }

  Container _buildLineAppbar() {
    return Container(
        decoration: BoxDecoration(
      border: Border.all(color: Color.fromARGB(255, 223, 223, 223)),
    ));
  }

  SizedBox _buildAppBar(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.07,
      child: Container(
        color: '#69BC86'.ConvertHextoColor(),
        child: Row(
          children: [
            Container(
                color: '#69BC86'.ConvertHextoColor(),
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: Icon(Icons.keyboard_backspace_rounded),
                  onPressed: () {
                    Navigator.maybePop(context);
                  },
                )),
            Expanded(
              child: Align(
                child: Text(
                  'Edit Ticket',
                  style: TextStyle(
                      fontSize: textMedium, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            GestureDetector(
              child: Container(
                  padding: const EdgeInsets.only(right: 10.0),
                  alignment: Alignment.centerRight,
                  child: SvgPicture.asset(
                    'assets/icon/send_icon.svg',
                    height: 25.0,
                    width: 25.0,
                  )),
              onTap: () {
                Navigator.pop(context);
              },
            )
          ],
        ),
      ),
    );
  }
}
