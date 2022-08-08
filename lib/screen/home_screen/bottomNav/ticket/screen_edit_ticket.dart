import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/appdata/HexColor.dart';

class ScreenEditTicket extends StatefulWidget {
  ScreenEditTicket({Key? key, required this.title}) : super(key: key);
  final String title;
  @override
  State<ScreenEditTicket> createState() => _ScreenEditTicketState();
}

class _ScreenEditTicketState extends State<ScreenEditTicket> {
  TextEditingController _controllerTitle = TextEditingController();
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _controllerTitle = TextEditingController(text: widget.title);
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
              decoration: InputDecoration(),
            ),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _buildItemAction(
                'Status', _buildColorBackground(Colors.red, 'Open')),
            _buildItemAction(
                'Priority', _buildColorBackground(Colors.red, 'High')),
            _buildItemAction(
                'Assignee',
                Text(
                  'Trương Văn Minh',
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
      padding: EdgeInsets.symmetric(vertical: 3.0, horizontal: 5.0),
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
      child: Row(
        children: [
          Container(
              alignment: Alignment.centerLeft,
              child: IconButton(
                icon: Icon(Icons.keyboard_backspace_rounded),
                onPressed: () {
                  Navigator.maybePop(context);
                },
              )),
          const Expanded(
            child: Align(
              child: Text(
                'Edit Ticket',
                style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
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
    );
  }
}
