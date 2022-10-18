import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/model/home/ticket/ticket2/ticket_model.dart'; 
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_priority.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_status_detail.dart';
import 'package:midesk/utils/funtion_common.dart';

import '../item_ticket/item_tag.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          backgroundColor: '#69BC86'.ConvertHextoColor(),
          title: _buildAppBar(context),
          leading: IconButton(
            icon: Icon(Icons.keyboard_backspace_rounded, color: Colors.black),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: SafeArea(
            child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLineAppbar(),
              Padding(
                padding: const EdgeInsets.symmetric(
                    vertical: 15.0, horizontal: 20.0),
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
                  ItemStatusDetail(
                      selectedRadioStatus: widget.ticket.status.toString()),
                ),
                _buildItemAction(
                    'Priority',
                    ItemPriority(
                        selectedRadioPriority:
                            widget.ticket.priority.toString())),
                _buildItemAction(
                    'Assignee',
                    Text(
                      //     '${widget.ticket.createby}',
                      widget.ticket.getTicketAssign?.fullname.toString() ?? '-',
                      style: TextStyle(
                        color: Colors.grey,
                        overflow: TextOverflow.ellipsis,
                      ),
                    )),
                _buildItemAction(
                    'Category',
                    Container(
                      width: 230.0,
                      child: Text(
                          functionCommon.textCategory(
                            widget.ticket.getTicketCategory?.childrenLevel1
                                    ?.name ??
                                "-",
                            widget.ticket.getTicketCategory?.childrenLevel2
                                    ?.name ??
                                "-",
                            widget.ticket.getTicketCategory?.childrenLevel3
                                    ?.name ??
                                "-",
                          ),
                          style: TextStyle(color: Colors.grey)),
                    )),
                Padding(
                  padding:
                      EdgeInsets.symmetric(vertical: 12.0, horizontal: 20.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            child: Text(
                              'Tag',
                              style: TextStyle(fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                            ),
                            width: MediaQuery.of(context).size.width * 0.3,
                          ),
                          Expanded(
                            child: widget.ticket.tags != []
                                ? Container(
                                    height: 22.0,
                                    width: 200.0,
                                    child: ListView.builder(
                                      scrollDirection: Axis.horizontal,
                                      physics: ClampingScrollPhysics(),
                                      itemBuilder: (context, index) => ItemTag(
                                          itemtag:
                                              '${widget.ticket.tags?[index].name}'),
                                      itemCount: widget.ticket.tags?.length,
                                      shrinkWrap: true,
                                    )

                                    //  width: MediaQuery.of(context).size.width * 0.4
                                    )
                                : Text('-'),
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
                ),
                _buildItemAction('Label',
                    Text('${widget.ticket.getTicketLabel?.name ?? '-'}')),
              ])
            ],
          ),
        )));
  }

  _buildColorBackground(dynamic color, String title) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 5.0, horizontal: 5.0),
      child: Center(
          child: Text(
        title,
        style: TextStyle(color: Colors.red),
      )),
    );
  }

  _buildItemAction(String title, Widget value) {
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
              value,
              //  width: MediaQuery.of(context).size.width * 0.4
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
            Expanded(
              flex: 5,
              child: Align(
                child: Text(
                  'Edit Ticket',
                  style: TextStyle(
                      fontSize: textMedium,
                      fontWeight: FontWeight.bold,
                      color: Colors.black),
                ),
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  child: SvgPicture.asset(
                    'assets/icon/send_icon.svg',
                    height: 22.0,
                    width: 22.0,
                  ),
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
