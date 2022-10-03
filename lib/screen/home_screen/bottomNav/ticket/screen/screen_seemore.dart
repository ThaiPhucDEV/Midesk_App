import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/model/home/ticket/ticket2/ticket_model.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';

import '../item_ticket/item_tag.dart';

class SeemoreScreen extends StatefulWidget {
  SeemoreScreen({Key? key, required this.ticket}) : super(key: key);
  Data ticket;
  @override
  State<SeemoreScreen> createState() => _SeemoreScreenState();
}

class _SeemoreScreenState extends State<SeemoreScreen> {
  Object? selectedRadioPriority;
  Object? selectedRadioStatus;
  Object? selectedRadioType;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
          child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [_buildAppBar(context), _buildBody()],
        ),
      )),
    );
  }

  _buildBody() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: kDefaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ItemRow(
              text: 'Category',
              widget: Text('${widget.ticket.getTicketCategory?.name ?? "-"}')),
          _ItemRow(
              text: 'Tag',
              widget: Container(
                //color: '#B85BEA'.ConvertHextoColor(),
                child: Container(
                    height: 22.0,
                    width: 350.0,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      physics: ClampingScrollPhysics(),
                      itemBuilder: (context, index) => ItemTag(
                          itemtag: '${widget.ticket.tags?[index].name}'),
                      itemCount: widget.ticket.tags?.length,
                      shrinkWrap: true,
                    )

                    //  width: MediaQuery.of(context).size.width * 0.4
                    ),
                padding: EdgeInsets.all(5.0),
              )),
          _ItemRow(
              text: 'Label',
              widget: widget.ticket.getTicketLabel?.name != null
                  ? Container(
                      padding: EdgeInsets.all(5.0),
                      color: '#3FFF3C'.ConvertHextoColor(),
                      child:
                          Text('${widget.ticket.getTicketLabel?.name ?? '-'}'))
                  : Text('-')),
          _ItemRow(
              text: 'Event',
              widget: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tư vấn(Meeting)'),
                  _text('2022-07-23 00:00 (2 days)'),
                  _text('Địa điểm: 271/10 An Dương Vương P3, Q5'),
                  _text('Ghi chú: Tư vẫn khách hàng')
                ],
              )),
          _ItemRow(
              text: 'Link ticket',
              widget: Column(
                children: [
                  _buildLinkTicket(
                      'New',
                      '#1941',
                      '39 minutes ago',
                      'Gọi điện hỗ trợ khách hàng ',
                      'Chỉ định xử lí:',
                      'Mặc định/Chế Anh',
                      '#C1C000'),
                  Padding(
                    padding: EdgeInsets.only(top: 10.0),
                    child: _buildLinkTicket(
                        'Open',
                        '#1992',
                        '11 minutes ago',
                        'Tư vấn chăm sóc khách hàng',
                        'Chỉ định xử lí:',
                        'Mặc định/Ngọc Thùy',
                        '#C80000'),
                  ),
                ],
              ))
        ],
      ),
    );
  }

  _buildLinkTicket(String status, String id, String minutes, String title,
      String action, String nameAssignee, String color) {
    return Container(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(10.0)),
          color: '#EBEBEB'.ConvertHextoColor()),
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(
            children: [
              Container(
                width: MediaQuery.of(context).size.width * 0.12,
                color: color.ConvertHextoColor(),
                child: DefaultTextStyle(
                  style: TextStyle(),
                  child: DefaultTextStyle(
                    style: TextStyle(),
                    child: Center(
                      child: Text(
                        status,
                        style: TextStyle(color: Colors.white, fontSize: 12.0),
                      ),
                    ),
                  ),
                ),
                padding: EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Text(
                  id,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Text(
                  minutes,
                  style: TextStyle(fontStyle: FontStyle.italic, fontSize: 12.0),
                ),
              )
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              title,
              style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.w500,
                  color: '#009C50'.ConvertHextoColor()),
            ),
          ),
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 10.0),
                child: Text(action,
                    style: TextStyle(
                        color: ColorHex.subtitle.ConvertHextoColor())),
              ),
              Text(nameAssignee,
                  style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: '#242424'.ConvertHextoColor()))
            ],
          )
        ]),
      ),
    );
  }

  _text(String data) {
    return Text(
      data,
      style: TextStyle(color: ColorHex.subtitle.ConvertHextoColor()),
    );
  }

  _ItemRow({required String text, required Widget widget}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 0.0, vertical: 15.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
          Padding(
            padding: EdgeInsets.only(top: 10.0),
            child: widget,
          ),
        ],
      ),
    );
  }

  _buildAppBar(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    var height = MediaQuery.of(context).size.height;
    return Column(
      children: [
        Container(
          color: '#69BC86'.ConvertHextoColor(),
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height * 0.07,
          child: Row(
            children: [
              Expanded(
                flex: 1,
                // width: MediaQuery.of(context).size.width * 0.1,
                child: IconButton(
                  alignment: Alignment.centerLeft,
                  onPressed: () {
                    Navigator.maybePop(context);
                  },
                  icon: Icon(Icons.keyboard_backspace_rounded),
                ),
              ),
              const Expanded(
                flex: 7,
                child: Align(
                  alignment: Alignment.center,
                  child: Text(
                    'Properties',
                    style:
                        TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const Expanded(flex: 1, child: SizedBox())
            ],
          ),
        ),
        // Padding(
        //   padding: EdgeInsets.symmetric(horizontal: 10.0),
        //   child: Container(
        //       decoration: BoxDecoration(
        //     border: Border.all(color: Color.fromARGB(255, 223, 223, 223)),
        //   )),
        // )
      ],
    );
  }
}
