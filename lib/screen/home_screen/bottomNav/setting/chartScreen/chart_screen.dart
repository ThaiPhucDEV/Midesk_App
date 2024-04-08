import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:midesk/accessories/style/HexColor.dart';

import 'chartt.dart';
import 'itembarchart.dart';

class ItemNumber {
  String img;
  String number;
  String subtitle;

  ItemNumber({this.img = '', this.subtitle = '', this.number = ''});
  factory ItemNumber.fromJson(Map<String, dynamic> json) {
    return ItemNumber(img: json['img'], number: json['number'], subtitle: json['subtitle']);
  }
}

class ChartScreenMain extends StatefulWidget {
  const ChartScreenMain({super.key});

  @override
  State<ChartScreenMain> createState() => _ChartScreenMainState();
}

class _ChartScreenMainState extends State<ChartScreenMain> {
  int touchedIndex = -1;
  List<String> date = ['Hôm nay', 'Hom qua', 'Tuỳ chỉnh'];
  List<String> department = ['Kế toán', 'Nhan su', 'Thu ngan'];
  List<String> agents = ['Nguyễn thu thảo', 'Thi nga', 'Tan trung'];
  //'23', '33', '123', '45', '66', '31'
  List<ItemNumber> dataTicket = [
    ItemNumber(img: '', number: '32', subtitle: "Phiếu chưa xử lí"),
    ItemNumber(img: 'assets/icon/ticket_new.svg', number: '122', subtitle: 'Phiếu mở mới'),
    ItemNumber(img: 'assets/icon/ticket_over_time.svg', number: '122', subtitle: "Phiếu quá hạn"),
    ItemNumber(img: 'assets/icon/ticket_not_assign.svg', number: '55', subtitle: "Phiếu chưa phân công"),
    ItemNumber(img: 'assets/icon/ticket_pending.svg', number: '12', subtitle: "Phiếu đang chờ"),
    ItemNumber(img: 'assets/images/bell_ring.png', number: '77', subtitle: "Phiếu đã xử lí"),
  ];
  List<DataPieChart> dbSLA = [
    DataPieChart(title: 'Đạt SLA', value: '60', color: '#D32F2F'),
    DataPieChart(title: 'Không đạt SLA', value: '40', color: '#616161'),
  ];
  List<DataPieChart> dbChannel = [
    DataPieChart(title: 'API', value: '50', color: '#ca87de'),
    DataPieChart(title: 'Zalo', value: '12', color: '#32a86f'),
    DataPieChart(title: 'Voice', value: '8', color: '#F2887F'),
    DataPieChart(title: 'Event', value: '8', color: '#CC3FF2'),
    DataPieChart(title: 'SMS', value: '16', color: '#A1887F'),
    DataPieChart(title: 'Email', value: '22', color: '#9CCC65'),
    DataPieChart(title: 'Webform', value: '28', color: '#CC0853'),
  ];
  List<DataPieChart> dbStatus = [
    DataPieChart(title: 'Open', value: '40', color: '#F2887F'),
    DataPieChart(title: 'New', value: '20', color: '#6ac1b9'),
    DataPieChart(title: 'Pending', value: '25', color: '#9CCC65'),
    DataPieChart(title: 'Solved', value: '15', color: '#CC3FF2'),
  ];
  String? valueDropDate;
  String? valueDropDateBackup;
  String? valueDropDepartment;
  String? valueDropAgent;
  DateTimeRange dateTimeRange = DateTimeRange(start: DateTime.now(), end: DateTime.now());
  bool isFilterDepartment = false;
  bool isFilterAgent = false;

  @override
  Widget build(BuildContext context) {
    var start = dateTimeRange.start;
    var end = dateTimeRange.end;
    Future pickDate() async {
      DateTimeRange? newDateTimeRange = await showDateRangePicker(
          context: context, initialDateRange: dateTimeRange, firstDate: DateTime(1900), lastDate: DateTime(2100));
      if (newDateTimeRange == null) return;
      setState(() {
        dateTimeRange = newDateTimeRange;
        print('dadadada $dateTimeRange');
      });
    }

    return Scaffold(
        appBar: AppBar(
          elevation: 0,
          title: const Text("Report"),
        ),
        body: Column(
          children: [
            // BarChartSample4(),
            Container(
                decoration: const BoxDecoration(
                    color: kF4F4F4,
                    borderRadius: BorderRadius.only(bottomLeft: Radius.circular(12), bottomRight: Radius.circular(12))),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Column(children: [
                  SizedBox(
                    height: 50,
                    child: Scrollbar(
                      child: Row(
                        children: [
                          Row(children: [
                            PopupMenuButton<int>(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
                              icon: const Stack(
                                children: [
                                  Positioned(
                                    right: 10,
                                    top: 6,
                                    child: Icon(
                                      Icons.filter_alt_outlined,
                                      color: Colors.blue,
                                    ),
                                  ),
                                  Positioned(
                                      top: 16,
                                      right: 7,
                                      child: Icon(
                                        color: Colors.blue,
                                        Icons.add_circle_outline,
                                        size: 14,
                                      ))
                                ],
                              ),
                              itemBuilder: (context) => [
                                // popupmenu item 1
                                PopupMenuItem(
                                  padding: EdgeInsets.only(left: 8.0),
                                  value: 1,
                                  onTap: () {
                                    setState(() {
                                      isFilterDepartment = !isFilterDepartment;
                                    });
                                  },
                                  // row has two child icon and text.
                                  child: Text(isFilterDepartment ? "Bỏ lọc bộ phận" : "Lọc theo bộ phận"),
                                ),
                                // popupmenu item 2
                                PopupMenuItem(
                                  padding: EdgeInsets.only(left: 8.0),
                                  onTap: () {
                                    setState(() {
                                      isFilterAgent = !isFilterAgent;
                                    });
                                  },
                                  value: 2,
                                  // row has two child icon and text
                                  child: Text(isFilterAgent ? "Bỏ lọc nhân viên" : "Lọc theo nhân viên"),
                                )
                              ],
                              offset: const Offset(0, 55),
                              elevation: 2,
                            )
                          ]),
                          Expanded(
                            child: ListView(scrollDirection: Axis.horizontal, children: [
                              Container(
                                  height: 40,
                                  margin: EdgeInsets.only(top: 10, right: 10),
                                  decoration: BoxDecoration(
                                      border: Border.all(color: Colors.grey, width: 1.0),
                                      borderRadius: BorderRadius.circular(8.0)),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton2(
                                        dropdownDecoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        dropdownMaxHeight: 200,
                                        isDense: true,
                                        // padding: const EdgeInsets.only(left: 10.0),
                                        // borderRadius: BorderRadius.circular(12.0),    buttonDecoration: BoxDecoration(borderRadius: BorderRadius.circular(12.0)),
                                        value: valueDropDate,
                                        hint: Text("$valueDropDateBackup"),
                                        items: date
                                            .map((e) => DropdownMenuItem(
                                                onTap: () {
                                                  setState(() {
                                                    valueDropDate = e;
                                                  });
                                                },
                                                value: e,
                                                child: Text(e, style: const TextStyle(fontSize: 13))))
                                            .toList(),
                                        onChanged: (data) {
                                          if (data == 'Tuỳ chỉnh' || data == 'Custom') {
                                            pickDate();
                                            setState(() {
                                              valueDropDate = null;
                                              String dayStart = "${start.day}/${start.month}/${start.year}";
                                              String dayEnd = "${end.day}/${end.month}/${end.year}";
                                              valueDropDateBackup = '$dayStart - $dayEnd';
                                            });
                                          } else {
                                            setState(() {
                                              valueDropDate = data!;
                                            });
                                          }
                                        }),
                                  )),
                              const SizedBox(width: 5.0),
                              if (isFilterDepartment)
                                Stack(
                                  children: [
                                    Container(
                                        margin: EdgeInsets.only(top: 10, right: 10),
                                        height: 40,
                                        decoration: BoxDecoration(
                                            border: Border.all(color: Colors.grey, width: 1.0),
                                            borderRadius: BorderRadius.circular(8.0)),
                                        child: DropdownButtonHideUnderline(
                                            child: DropdownButton2(
                                                dropdownDecoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(10),
                                                ),
                                                isDense: true,
                                                // padding: const EdgeInsets.only(left: 10.0),
                                                // borderRadius: BorderRadius.circular(12.0),
                                                // hint:  Text('sss'),
                                                value: valueDropDepartment,
                                                hint: Text("Tất cả bộ phận"),
                                                items: department
                                                    .map((e) => DropdownMenuItem(
                                                        value: e,
                                                        child: Text(
                                                          e,
                                                          style: const TextStyle(fontSize: 13),
                                                        )))
                                                    .toList(),
                                                onChanged: (data) {}))),
                                    Positioned(
                                      right: 0,
                                      top: 4.0,
                                      child: GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              isFilterDepartment = !isFilterDepartment;
                                            });
                                          },
                                          child: Icon(Icons.remove_circle, color: Colors.red)),
                                    )
                                  ],
                                ),
                              const SizedBox(width: 5.0),
                              if (isFilterAgent)
                                Stack(
                                  children: [
                                    Container(
                                        margin: EdgeInsets.only(top: 10, right: 10),
                                        height: 40,
                                        decoration: BoxDecoration(
                                            border: Border.all(color: Colors.grey, width: 1.0),
                                            borderRadius: BorderRadius.circular(8.0)),
                                        child: DropdownButtonHideUnderline(
                                            child: DropdownButton2(
                                                dropdownDecoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(10),
                                                ),
                                                isDense: true,
                                                value: valueDropAgent,
                                                hint: Text("Tất cả nhân viên"),
                                                items: agents
                                                    .map((e) => DropdownMenuItem(
                                                        value: e,
                                                        child: SizedBox(
                                                          child: Text(
                                                            e,
                                                            maxLines: 1,
                                                            style: const TextStyle(fontSize: 13),
                                                            overflow: TextOverflow.ellipsis,
                                                          ),
                                                        )))
                                                    .toList(),
                                                onChanged: (data) {}))),
                                    Positioned(
                                      right: 0,
                                      top: 4.0,
                                      child: GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              isFilterAgent = !isFilterAgent;
                                            });
                                          },
                                          child: Icon(Icons.remove_circle, color: Colors.red)),
                                    )
                                  ],
                                )
                            ]),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(children: [for (var i in dataTicket) buttonTicket(i.number, i.img, i.subtitle)]),
                ])),
            Expanded(
                child: SingleChildScrollView(
                    child: Column(children: [
              const SizedBox(height: 20),
              PieChartItem(title: 'Biểu đồ lọc theo SLA', dataPieChart: dbSLA),
              PieChartItem(title: 'Biểu đồ lọc theo trạng thái', dataPieChart: dbStatus),
              PieChartItem(title: 'Biểu đồ lọc theo kênh', dataPieChart: dbChannel)
            ]))),
          ],
        ));
  }

  Container buttonTicket(String i, String icon, String subtitle) {
    return Container(
        constraints: const BoxConstraints(maxHeight: 55, maxWidth: 80),
        margin: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
        decoration: BoxDecoration(color: kThemeApp.withOpacity(0.4), borderRadius: BorderRadius.circular(18.0)),
        child: Container(
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    icon != ''
                        ? icon.contains('svg')
                            ? SvgPicture.asset(icon, width: 18, height: 18)
                            : Image.asset(icon, width: 18, height: 18)
                        : const Text(''),
                    const SizedBox(width: 5),
                    Text(
                      i,
                      style: const TextStyle(fontSize: 12.0),
                    )
                  ],
                ),
                const SizedBox(height: 4.0),
                Text(subtitle, style: const TextStyle(fontSize: 8), textAlign: TextAlign.center)
              ],
            )));
  }
}

class DataPieChart {
  String title;
  String value;
  String color;
  DataPieChart({this.title = '', this.value = '', this.color = ''});
}
