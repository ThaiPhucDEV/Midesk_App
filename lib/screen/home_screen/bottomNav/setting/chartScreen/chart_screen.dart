import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:midesk/accessories/style/HexColor.dart';

import '../../../../../utils/customeRangePicker.dart';
import '../../../../../utils/date_common.dart';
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
  String? dropdownTimes;
  String? dropdownTimesBackup;
  String? dropdownDepartments;
  String? dropdownAgents;
  DateTimeRange dateTimeRange = DateTimeRange(start: DateTime.now(), end: DateTime.now());
  bool isFilterDepartment = false;
  bool isFilterAgent = false;
  String? timeStart;
  String? timeEnd;
  DateTime? start;
  String? selectedDate;
  DateTime? end;
  DateTime now = DateTime.now();
  List<String> departments = ["Lọc theo bộ phận", "Lọc theo agent"];

  //item filter
  Widget dropdownSelect() {
    return Center(
      child: Center(
        child: AlertDialog(
          actions: [
            TextButton(onPressed: () {}, child: const Text("Cancel")),
            TextButton(onPressed: () {}, child: const Text("OK"))
          ],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Text('Filter report'),
          content: StatefulBuilder(
            builder: (context, setState) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                itemFilter(
                    clear: () {
                      setState(() {
                        isFilterDepartment = false;
                      });
                    },
                    onTapItem: () {
                      setState(() {
                        isFilterDepartment = true;
                      });
                    },
                    isRemove: isFilterDepartment,
                    title: 'Lọc theo bộ phận'),
                itemFilter(
                    clear: () {
                      setState(() {
                        isFilterAgent = false;
                      });
                    },
                    isRemove: isFilterAgent,
                    onTapItem: () {
                      setState(() {
                        isFilterAgent = true;
                      });
                      print('bophan2');
                    },
                    title: 'Lọc theo nhân viên'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  itemFilter({required Function clear, required Function onTapItem, String? title, required bool isRemove}) {
    return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Colors.grey[200],
        ),
        margin: const EdgeInsets.only(bottom: 10.0),
        padding: const EdgeInsets.only(left: 8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
                flex: 2,
                child: InkWell(
                    onTap: () {
                      onTapItem();
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(title ?? ""),
                    ))),
            IconButton(
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              padding: EdgeInsets.zero,
              icon: isRemove ? const Icon(Icons.highlight_remove) : Icon(null),
              onPressed: () {
                clear();
              },
            )
          ],
        ));
  }

  @override
  Widget build(BuildContext context) {
    String formattedDate = DateFormat('d/M/yyyy').format(now);
    Future pickDate() async {
      DateTimeRange? newDateTimeRange = await showDateRangePicker(
          context: context, initialDateRange: dateTimeRange, firstDate: DateTime(1900), lastDate: DateTime(2100));
      if (newDateTimeRange == null) return;
      setState(() {
        dateTimeRange = newDateTimeRange;
        print('dadadada $dateTimeRange');
        setState(() {
          var dayStart = dateTimeRange.start;
          var dayEnd = dateTimeRange.end;
          dropdownTimesBackup =
              "${dayStart.day}/${dayStart.month}/${dayStart.year} - ${dayEnd.day}/${dayEnd.month}/${dayEnd.year}";
        });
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
                          IconButton(
                              onPressed: () {
                                showDialog(context: context, builder: (context) => dropdownSelect());
                              },
                              icon: buildIconFilter()),
                          // Row(children: [
                          //   PopupMenuButton<int>(
                          //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
                          //     icon: const Stack(
                          //       children: [
                          //         Positioned(
                          //           right: 10,
                          //           top: 6,
                          //           child: Icon(
                          //             Icons.filter_alt_outlined,
                          //             color: Colors.blue,
                          //           ),
                          //         ),
                          //         Positioned(
                          //             top: 16,
                          //             right: 7,
                          //             child: Icon(
                          //               color: Colors.blue,
                          //               Icons.add_circle_outline,
                          //               size: 14,
                          //             ))
                          //       ],
                          //     ),
                          //     itemBuilder: (context) => [
                          //       // popupmenu item 1
                          //       PopupMenuItem(
                          //         padding: EdgeInsets.only(left: 8.0),
                          //         value: 1,
                          //         onTap: () {
                          //           setState(() {
                          //             isFilterDepartment = !isFilterDepartment;
                          //           });
                          //         },
                          //         // row has two child icon and text.
                          //         child: Padding(
                          //           padding: const EdgeInsets.only(left: 8.0),
                          //           child: Text(isFilterDepartment ? "Bỏ lọc bộ phận" : "Lọc theo bộ phận"),
                          //         ),
                          //       ),
                          //       // popupmenu item 2
                          //       PopupMenuItem(
                          //         padding: const EdgeInsets.only(left: 8.0),
                          //         onTap: () {
                          //           setState(() {
                          //             isFilterAgent = !isFilterAgent;
                          //           });
                          //         },
                          //         value: 2,
                          //         // row has two child icon and text
                          //         child: Padding(
                          //           padding: const EdgeInsets.only(left: 8.0),
                          //           child: Text(isFilterAgent ? "Bỏ lọc nhân viên" : "Lọc theo nhân viên"),
                          //         ),
                          //       )
                          //     ],
                          //     offset: const Offset(0, 55),
                          //     elevation: 2,
                          //   )
                          // ]),
                          Expanded(
                            child: ListView(scrollDirection: Axis.horizontal, children: [
                              Container(
                                  height: 40,
                                  margin: const EdgeInsets.only(top: 10, right: 10),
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
                                        value: dropdownTimes,
                                        hint: Text(dropdownTimesBackup ?? "$formattedDate - $formattedDate"),
                                        items: date
                                            .map((e) => DropdownMenuItem(
                                                onTap: () {
                                                  setState(() {
                                                    dropdownTimes = e;
                                                  });
                                                },
                                                value: e,
                                                child: Text(e, style: const TextStyle(fontSize: 13))))
                                            .toList(),
                                        onChanged: (data) {
                                          if (data == 'Tuỳ chỉnh') {
                                            showCustomeDialogRangePicker(context, setState);
                                            setState(() {
                                              dropdownTimes = null;
                                            });
                                          } else {
                                            setState(() {
                                              dropdownTimes = data!;
                                            });
                                          }
                                        }),
                                  )),
                              const SizedBox(width: 5.0),
                              if (isFilterDepartment)
                                Stack(
                                  children: [
                                    Container(
                                        margin: const EdgeInsets.only(top: 10, right: 10),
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
                                                value: dropdownDepartments,
                                                hint: const Text("Tất cả bộ phận"),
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
                                          child: const Icon(Icons.remove_circle, color: Colors.red)),
                                    )
                                  ],
                                ),
                              const SizedBox(width: 5.0),
                              if (isFilterAgent)
                                Stack(
                                  children: [
                                    Container(
                                        margin: const EdgeInsets.only(top: 10, right: 10),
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
                                                value: dropdownAgents,
                                                hint: const Text("Tất cả nhân viên"),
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
                                          child: const Icon(Icons.remove_circle, color: Colors.red)),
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
                  const SizedBox(height: 20)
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

  Stack buildIconFilter() {
    return const Stack(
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
    );
  }

  void showCustomeDialogRangePicker(BuildContext context, StateSetter setState) {
    showCustomDateRangePicker(
      context,
      dismissible: true,
      minimumDate: DateTime.now().subtract(const Duration(days: 1000)),
      maximumDate: DateTime.now().add(const Duration(days: 1130)),
      endDate: end,
      startDate: start,
      backgroundColor: Colors.white,
      primaryColor: kThemeApp,
      onApplyClick: (start, end) {
        setState(() {
          selectedDate = '${start.day}/${start.month}/${start.year} - ${end.day}/${end.month}/${end.year}';
          timeStart = '${start.day}/${start.month}/${start.year}';
          timeEnd = '${end.day}/${end.month}/${end.year}';
          dropdownTimesBackup = selectedDate;
        });
      },
      onCancelClick: () {
        setState(() {
          end = null;
          start = null;
          resetTimeSearch();
        });
      },
    );
  }

  buttonTicket(String i, String icon, String subtitle) {
    return Column(
      children: [
        Container(
            constraints: const BoxConstraints(maxHeight: 35, maxWidth: 68),
            margin: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 8.0),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8.0)),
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
                  ],
                ))),
        Text(subtitle, style: const TextStyle(fontSize: 8), textAlign: TextAlign.center)
      ],
    );
  }

  void resetTimeSearch() {
    setState(() {
      timeStart = null;
      timeEnd = null;
      selectedDate = null;
    });
  }
}

class DataPieChart {
  String title;
  String value;
  String color;
  DataPieChart({this.title = '', this.value = '', this.color = ''});
}
