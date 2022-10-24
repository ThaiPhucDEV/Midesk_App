import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/model/home/ticket/ticket.dart';

class ScreenTicketsContact extends StatefulWidget {
  ScreenTicketsContact({Key? key, required this.ticket}) : super(key: key);
  Ticket ticket;

  @override
  State<ScreenTicketsContact> createState() => _ScreenTicketsContactState();
}

class _ScreenTicketsContactState extends State<ScreenTicketsContact> {
  var datas = Ticket.fakeData;
  Color colors = const Color.fromARGB(255, 167, 167, 167);
  String formatTime(DateTime? time) {
    if (time != null) {
      String dateString = DateFormat('dd/MM/yyyy - hh:mm').format(time);
      return dateString;
    }
    return 'n/a';
  }

  buildColor(BuildContext context) {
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

  _buildBody(BuildContext context) {
    // SizeExtension().init(context);
    // double? text = SizeExtension.textSize(10.0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 5.0),
      child: ClipPath(
        clipper: const ShapeBorderClipper(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(10.0),
                    bottomLeft: Radius.circular(10.0)))),
        child: Container(
          decoration: BoxDecoration(
              border: Border(
                  left: BorderSide(color: buildColor(context), width: 8.0))),
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    border: Border.all(width: 0.2),
                    borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(15.0),
                        bottomRight: Radius.circular(15.0)),
                    color: '#FBFBFB'.ConvertHextoColor()),
                padding: const EdgeInsets.fromLTRB(5.0, 3.5, 5.0, 6.0),
                child: Row(children: [
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Expanded(
                            flex: 1,
                            child: CircleAvatar(
                                radius: 15.0,
                                backgroundColor: Colors.blue,
                                child: Text(
                                  widget.ticket.createby
                                      .toString()
                                      .substring(0, 1),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14.0),
                                )),
                          ),
                          Expanded(
                            flex: 8,
                            child: Container(
                              //   width: MediaQuery.of(context).size.width * 0.75,
                              padding: const EdgeInsets.only(
                                  top: 4.0, left: 5.0, bottom: 8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 5.0),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          flex: 3,
                                          child: Text(
                                            '${widget.ticket.createby} ', // '#${widget.ticket.requester} ',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                                color: '#69BC86'
                                                    .ConvertHextoColor(),
                                                fontWeight: FontWeight.w500,
                                                fontSize: 15.0),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.only(right: 14.0),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Text('#${widget.ticket.id} ',
                                                maxLines: 1,
                                                style: TextStyle(
                                                    color: '#9E9E9E'
                                                        .ConvertHextoColor(),
                                                    fontSize: 12.0)),
                                          ],
                                        ),
                                        Text(
                                          '${formatTime(DateTime.now())}',
                                          style: TextStyle(
                                              color: colors, fontSize: 12.0),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ]),
                        Container(
                          padding: const EdgeInsets.only(
                              right: 10.0, bottom: 5.0, left: 10.0),
                          child: Text(
                            '${widget.ticket.title}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14.0,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.only(
                              right: 12.0, bottom: 5.0, left: 10.0),
                          // width: c_width,
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                    'Vui lòng hỗ trợ tư vấn gói dịch vụ của công ty...',
                                    // widget.ticket.getTicketsDetail![0].content
                                    //     .toString(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        color: colors, fontSize: 14.0)),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<String> items = [
      '5 ngày gần nhất nhất nhất',
      '1 tuần qua',
      '1 tháng qua',
    ];
    List<String> itemStatus = ['New', 'Open', 'Pending', 'Solved'];
    String? selectedValue;
    return Container(
      padding: const EdgeInsets.only(top: 10.0),
      child: Column(children: [
        Row(
          children: [
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 5.0, horizontal: 15.0),
                decoration: BoxDecoration(
                    border: Border.all(color: Colors.black, width: 1.0)),
                child: DropdownButtonHideUnderline(
                    child: DropdownButton2(
                  hint: Padding(
                    padding: const EdgeInsets.only(left: 10.0),
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width * 0.3,
                      child: Text(
                        '5 ngày gần đây nhất nhất nhất',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.0,
                          color: Theme.of(context).hintColor,
                        ),
                      ),
                    ),
                  ),
                  items: items
                      .map((itemm) => DropdownMenuItem<String>(
                            value: itemm,
                            child: SizedBox(
                              width: MediaQuery.of(context).size.width * 0.3,
                              child: Text(
                                itemm,
                                style: const TextStyle(
                                  fontSize: 13.0,
                                ),
                              ),
                            ),
                          ))
                      .toList(),
                  value: selectedValue,
                  onChanged: (value) {
                    setState(() {
                      selectedValue = value as String;
                    });
                  },
                  buttonHeight: 30,
                  itemHeight: 40,
                )),
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 5.0, horizontal: 15.0),
                decoration: BoxDecoration(
                    border: Border.all(color: Colors.black, width: 1.0)),
                child: DropdownButtonHideUnderline(
                    child: DropdownButton2(
                  hint: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.2,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 10.0),
                      child: Text(
                        'New',
                        style: TextStyle(
                          fontSize: 13.0,
                          color: Theme.of(context).hintColor,
                        ),
                      ),
                    ),
                  ),
                  items: itemStatus
                      .map((itemm) => DropdownMenuItem<String>(
                            value: itemm,
                            child: Container(
                              width: MediaQuery.of(context).size.width * 0.2,
                              child: Text(
                                itemm,
                                style: const TextStyle(
                                  fontSize: 13.0,
                                ),
                              ),
                            ),
                          ))
                      .toList(),
                  value: selectedValue,
                  onChanged: (value) {
                    setState(() {
                      selectedValue = value.toString();
                    });
                  },
                  buttonHeight: 30,
                  itemHeight: 40,
                )),
              ),
            ),
          ],
        ),
        const SizedBox(
          height: 2.0,
        ),
        Expanded(
          child: ListView.builder(
            itemBuilder: (context, index) {
              var items = datas;
              return _buildBody(context);
            },
            itemCount: 7,
            shrinkWrap: true,
          ),
        )
      ]),
    );
  }
}
