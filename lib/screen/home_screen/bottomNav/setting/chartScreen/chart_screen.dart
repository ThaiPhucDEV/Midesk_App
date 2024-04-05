import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:midesk/accessories/style/HexColor.dart';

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
  @override
  Widget build(BuildContext context) {
    List<String> date = ['Hom nay', 'Hom qua', 'Tuan truoc'];
    List<String> department = ['Ke toan', 'Nhan su', 'Thu ngan'];
    List<String> agents = ['Tran dinh Hung van', 'Thi nga', 'Tan trung'];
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
    List<DataPieChart> dbStatus = [
      DataPieChart(title: 'API', value: '50', color: '#A1887F'),
      DataPieChart(title: 'Email', value: '22', color: '#9CCC65'),
      DataPieChart(title: 'Webform', value: '28', color: '#CC0853'),
    ];
    List<DataPieChart> dbChannel = [
      DataPieChart(title: 'Event', value: '80', color: '#A1887F'),
      DataPieChart(title: 'Facebook', value: '15', color: '#6ac1b9'),
      DataPieChart(title: 'Email', value: '5', color: '#CC3FF2'),
    ];
    String dropdownvalue = 'Hom nay';
    String datadepartment = 'Ke toan';
    String dataagents = 'Tran dinh Hung van';
    return Scaffold(
        appBar: AppBar(
          elevation: 0,
          title: const Text("Report"),
        ),
        body: Container(
            padding: const EdgeInsets.all(10.0),
            child: Column(children: [
              Row(
                children: [
                  Expanded(
                      child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey, width: 1.0), borderRadius: BorderRadius.circular(8.0)),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton(
                                isDense: true,
                                padding: EdgeInsets.only(left: 10.0),
                                borderRadius: BorderRadius.circular(12.0),
                                value: dropdownvalue,
                                items: date
                                    .map((e) => DropdownMenuItem(value: e, child: Text(e, style: TextStyle(fontSize: 13))))
                                    .toList(),
                                onChanged: (data) {}),
                          ))),
                  const SizedBox(width: 5.0),
                  Expanded(
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey, width: 1.0), borderRadius: BorderRadius.circular(8.0)),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton(
                            isDense: true,
                            padding: EdgeInsets.only(left: 10.0),
                            borderRadius: BorderRadius.circular(12.0),
                            // hint:  Text('sss'),
                            value: datadepartment,
                            items: department
                                .map((e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(
                                      e,
                                      style: TextStyle(fontSize: 13),
                                    )))
                                .toList(),
                            onChanged: (data) {}),
                      ),
                    ),
                  ),
                  const SizedBox(width: 5.0),
                  Expanded(
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey, width: 1.0), borderRadius: BorderRadius.circular(8.0)),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton(
                            isDense: true,
                            padding: EdgeInsets.only(left: 10.0),
                            borderRadius: BorderRadius.circular(12.0),
                            value: dataagents,
                            items: agents
                                .map((e) => DropdownMenuItem(
                                    value: e,
                                    child: ConstrainedBox(
                                      constraints: BoxConstraints(maxWidth: 80),
                                      child: Text(
                                        e,
                                        maxLines: 2,
                                        style: TextStyle(fontSize: 13),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    )))
                                .toList(),
                            onChanged: (data) {}),
                      ),
                    ),
                  ),
                ],
              ),
              Wrap(children: [for (var i in dataTicket) itemNumber(i.number, i.img, i.subtitle)]),
              Expanded(
                  child: SingleChildScrollView(
                      child: Column(children: [
                SizedBox(height: 20),
                PieChartItem(title: 'Biểu đồ lọc theo SLA', dataPieChart: dbSLA),
                PieChartItem(title: 'Biểu đồ lọc theo trạng thái', dataPieChart: dbStatus),
                PieChartItem(title: 'Biểu đồ lọc theo kênh', dataPieChart: dbChannel)
              ])))
            ])));
  }

  Container itemNumber(String i, String icon, String subtitle) {
    return Container(
        margin: EdgeInsets.all(10.0),
        height: 70,
        decoration: BoxDecoration(color: kThemeApp.withOpacity(0.5), borderRadius: BorderRadius.circular(15.0)),
        width: 90,
        child: Container(
            padding: const EdgeInsets.all(8.0),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    icon != ''
                        ? icon.contains('svg')
                            ? SvgPicture.asset(icon, width: 20, height: 20)
                            : Image.asset(icon, width: 20, height: 20)
                        : Text(''),
                    SizedBox(width: 5),
                    Text(i)
                  ],
                ),
                SizedBox(height: 4.0),
                Text(subtitle, style: TextStyle(fontSize: 10), textAlign: TextAlign.center)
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
