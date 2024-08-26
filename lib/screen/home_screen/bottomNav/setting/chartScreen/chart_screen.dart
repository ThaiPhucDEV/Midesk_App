import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:midesk/screen/home_screen/bottomNav/setting/chartScreen/sample-view.dart';
import 'package:midesk/utils/accessories/style/HexColor.dart';
import 'package:midesk/bloc/chart/chart_cubit.dart';
import 'package:midesk/libs/item_loading.dart';
import '../../../../../bloc/chart/chart_state.dart';
import '../../../../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import '../../../../../lang/l10n/language_constant.dart';
import '../../../../../model/home/contacts/contacts.dart';
import '../../../../../model/home/setting/pieChart.dart';
import '../../../../../utils/customeRangePicker.dart';
import 'chart_with.dart';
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
  late TicketsCubit cubit;
  late ChartCubit cubitChart;
  int touchedIndex = -1;
  List<String> date = ['Hôm nay', 'Hôm qua', 'Tháng trước', 'Tuỳ chỉnh'];
  List<String> department = ['Kế toán', 'Nhan su', 'Thu ngan'];
  List<String> agents = ['Nguyễn thu thảo', 'Thi nga', 'Tan trung'];

  List<DataPieChart> dbChannel = [
    DataPieChart(title: 'API', value: '50', color: '#ca87de'),
    DataPieChart(title: 'Zalo', value: '12', color: '#32a86f'),
    DataPieChart(title: 'Voice', value: '8', color: '#F2887F'),
    DataPieChart(title: 'Event', value: '8', color: '#CC3FF2'),
    DataPieChart(title: 'SMS', value: '16', color: '#A1887F'),
    DataPieChart(title: 'Email', value: '22', color: '#9CCC65'),
    DataPieChart(title: 'Webform', value: '28', color: '#CC0853'),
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
  Map<String, dynamic> addItemDepartments = {'team_name': 'Tất cả phòng ban'};
  DataContacts addItemAgents = DataContacts(fullname: 'Tất cả nhân viên', id: 0);
  //item filter

  String getStringListPicker(String data) {
    switch (data) {
      // case "Today":
      case "Hôm nay":
        return translation(context).today;
      // case "Yesterday":
      case "Hôm qua":
        return translation(context).yesterday;
      case "Tháng trước":
        // case "Last month":
        return translation(context).lastMonth;
      case "Tuỳ chỉnh":
        // case "Custom":
        return translation(context).custom;
      default:
        return '';
    }
  }

  String translationTitle(String title) {
    switch (title) {
      case 'Tất cả nhân viên':
        return translation(context).allAgents;
      case 'Tất cả phòng ban':
        return translation(context).allDepartments;
      default:
        return title;
    }
  }

  Widget dropdownSelect() {
    return Center(child: BlocBuilder<ChartCubit, ChartState>(
      builder: (context, state) {
        print('state chart ${state.statusChart}');
        if (state.statusChart == StateChart.loaded) {
          return Center(
              child: AlertDialog(
                  actions: [
                TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text("Cancel")),
                TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      cubitChart.getDataChart(
                          rangeDate: state.dataFiler == '' ? "this:day" : state.dataFiler,
                          idAgent: '${state.selectedAgents?.id ?? ""}',
                          idTeam: '${state.selectedDepartment?['team_id'] ?? ""}');
                    },
                    child: const Text("OK"))
              ],
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  title: Row(
                    children: [
                      const Icon(Icons.filter_alt_outlined, size: 20.0),
                      const SizedBox(width: 4.0),
                      Text(
                        translation(context).filter,
                        style: const TextStyle(fontSize: 18.0),
                      ),
                    ],
                  ),
                  content: Column(mainAxisSize: MainAxisSize.min, children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 38.0,
                            child: DropdownButtonHideUnderline(
                                child: DropdownButton2(
                                    buttonDecoration: BoxDecoration(
                                        color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.black26)),
                                    scrollbarAlwaysShow: true,
                                    dropdownMaxHeight: 200,
                                    // buttonWidth: SizeExtension.maxWidth * 0.3,
                                    icon: ((state.selectedDepartment != null))
                                        ? SizedBox(
                                            height: 20,
                                            child: IconButton(
                                                padding: EdgeInsets.zero,
                                                iconSize: 20,
                                                onPressed: () {
                                                  cubitChart.loadDataContacts();
                                                  cubitChart.handleSelectedDepartment(null);
                                                  cubitChart.onUpdateSelectedAgents(null);
                                                },
                                                icon: const Icon(Icons.highlight_remove)))
                                        : const Padding(
                                            padding: EdgeInsets.only(right: 8.0),
                                            child: Icon(
                                              Icons.arrow_drop_down_outlined,
                                              color: Colors.blueGrey,
                                            ),
                                          ),
                                    hint: Text(
                                      translation(context).allDepartments,
                                      style: TextStyle(fontWeight: FontWeight.w500, color: Colors.grey, fontSize: 14),
                                    ),
                                    dropdownDecoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    isExpanded: false,
                                    onChanged: (newValue) {
                                      print('department $newValue');
                                      cubitChart.handleSelectedDepartment(newValue);
                                      var teamId = newValue['team_id'];
                                      List<DataContacts> data = [];
                                      Future(() async {
                                        if (teamId == null) {
                                          cubitChart.handleSelectedDepartment(null);
                                        } else {
                                          data = await cubit.fetchAgentByDepartmentsCubit(id: teamId);
                                          cubitChart.initData(dataContact: data);
                                          cubitChart.onUpdateSelectedAgents(null);
                                          cubitChart.insertFirstItem(addItemAgents: addItemAgents);
                                        }
                                      });
                                    },
                                    value: state.selectedDepartment,
                                    items: state.dataDepartments
                                        .map((e) => DropdownMenuItem<dynamic>(
                                              value: e,
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(translationTitle(e['team_name']), style: const TextStyle(fontSize: 14.0)),
                                                  e['countAgent'] != null
                                                      ? Text("${e['countAgent']} members", style: const TextStyle(fontSize: 10))
                                                      : const SizedBox()
                                                ],
                                              ),
                                            ))
                                        .toList())),
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 10.0),
                    Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                      Expanded(
                        child: SizedBox(
                          height: 38.0,
                          child: DropdownButtonHideUnderline(
                              child: DropdownButton2<DataContacts>(
                                  buttonDecoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: Colors.black26),
                                  ),
                                  scrollbarAlwaysShow: true,
                                  dropdownMaxHeight: 200,
                                  // buttonWidth: 180,
                                  icon: (state.selectedAgents != null)
                                      ? SizedBox(
                                          height: 20,
                                          child: IconButton(
                                              iconSize: 20,
                                              padding: EdgeInsets.zero,
                                              onPressed: () {
                                                cubitChart.onUpdateSelectedAgents(null);
                                              },
                                              icon: const Icon(Icons.highlight_remove)),
                                        )
                                      : const Padding(
                                          padding: EdgeInsets.only(right: 8.0),
                                          child: Icon(
                                            Icons.arrow_drop_down_outlined,
                                            color: Colors.blueGrey,
                                          ),
                                        ),
                                  hint: Text(
                                    translation(context).allAgents,
                                    style: TextStyle(fontWeight: FontWeight.w500, color: Colors.grey, fontSize: 14),
                                  ),
                                  dropdownDecoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  isExpanded: false,
                                  onChanged: (newValue) {
                                    print('agents $newValue');
                                    if (newValue?.groupid == -1) {
                                      cubitChart.onUpdateSelectedAgents(null);
                                    } else {
                                      cubitChart.insertFirstItem(addItemAgents: addItemAgents);
                                      cubitChart.onUpdateSelectedAgents((newValue));
                                    }
                                  },
                                  value: state.selectedAgents,
                                  items: state.dataContact
                                      .map((e) => DropdownMenuItem<DataContacts>(
                                            value: e,
                                            child: Text(
                                              translationTitle(e.fullname),
                                              style: const TextStyle(fontSize: 14),
                                            ),
                                          ))
                                      .toList())),
                        ),
                      )
                    ])
                  ])));
        }
        return const Text('loading');
      },
    ));
  }

  @override
  void initState() {
    super.initState();
    cubit = context.read<TicketsCubit>();
    cubitChart = context.read<ChartCubit>();
    cubitChart.initData(dataDepartment: cubit.departments, dataContact: cubit.agents);
    // departments = cubit.departments;
    // agentsCopy = cubit.agents;
    cubitChart.getDataChart();
    cubitChart.insertFirstItem(addItemDepartments: addItemDepartments, addItemAgents: addItemAgents);
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String formattedDate = DateFormat('d/M/yyyy').format(now);
    Future pickDate() async {
      DateTimeRange? newDateTimeRange =
          await showDateRangePicker(context: context, initialDateRange: dateTimeRange, firstDate: DateTime(1900), lastDate: DateTime(2100));
      if (newDateTimeRange == null) return;
      setState(() {
        dateTimeRange = newDateTimeRange;
        print('dateTimeRange $dateTimeRange');
        setState(() {
          var dayStart = dateTimeRange.start;
          var dayEnd = dateTimeRange.end;
          dropdownTimesBackup = "${dayStart.day}/${dayStart.month}/${dayStart.year} - ${dayEnd.day}/${dayEnd.month}/${dayEnd.year}";
        });
      });
    }

    return Scaffold(body: BlocBuilder<ChartCubit, ChartState>(
      builder: (context, state) {
        if (state.statusChart == StateChart.loaded || state.statusChart == StateChart.reportLoaded || state.statusChart == StateChart.failure) {
          return Stack(
            children: [
              Column(
                children: [
                  // BarChartSample4(),
                  // if (state.statusChart == StateChart.loaded)
                  Container(
                      decoration: BoxDecoration(
                        color: kF4F4F4,
                        border: Border.fromBorderSide(BorderSide(width: 0, color: Colors.grey.shade300)),
                        // borderRadius: BorderRadius.only(bottomLeft: Radius.circular(12), bottomRight: Radius.circular(12))
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5.0),
                      child: Column(children: [
                        const SizedBox(height: 10),
                        SizedBox(
                          child: Row(
                            // mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                  height: 40,
                                  margin: const EdgeInsets.only(top: 0, right: 10.0),
                                  decoration:
                                      BoxDecoration(border: Border.all(color: Colors.grey, width: 1.0), borderRadius: BorderRadius.circular(14.0)),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton2(
                                        icon: dropdownTimes != null || selectedDate != null
                                            ? IconButton(
                                                onPressed: () {
                                                  setState(() {
                                                    dropdownTimes = null;
                                                    selectedDate = null;
                                                    cubitChart.onUpdateSelectedAgents(null);
                                                    cubitChart.handleSelectedDepartment(null);
                                                    setState(() {
                                                      dropdownTimesBackup = "$formattedDate - $formattedDate";
                                                    });
                                                  });
                                                  cubitChart.getDataChart();
                                                },
                                                icon: const Icon(Icons.highlight_remove, color: Colors.grey))
                                            : const Icon(Icons.arrow_drop_down_outlined, color: Colors.grey),
                                        dropdownDecoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        // dropdownMaxHeight: 200,
                                        // padding: const EdgeInsets.only(left: 10.0),
                                        // borderRadius: BorderRadius.circular(12.0),    buttonDecoration: BoxDecoration(borderRadius: BorderRadius.circular(12.0)),
                                        value: dropdownTimes,
                                        hint: Text(dropdownTimesBackup ?? "$formattedDate - $formattedDate", style: const TextStyle(fontSize: 14)),
                                        items: date
                                            .map((e) => DropdownMenuItem(
                                                onTap: () {
                                                  setState(() {
                                                    dropdownTimes = e;
                                                  });
                                                },
                                                value: e,
                                                child: Text(getStringListPicker(e), style: const TextStyle(fontSize: 13))))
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
                                              cubitChart.handleSelectFilter(dropdownTimes ?? "");
                                            });
                                          }
                                        }),
                                  )),
                              // const SizedBox(width: 10),
                              Container(
                                height: 40,
                                width: 40,
                                decoration: BoxDecoration(borderRadius: BorderRadius.circular(16.0), color: Colors.grey[300]),
                                child: IconButton(
                                    padding: EdgeInsets.zero,
                                    onPressed: () {
                                      showDialog(
                                          context: context,
                                          builder: (context) => BlocProvider.value(
                                                value: cubitChart,
                                                child: dropdownSelect(),
                                              )).whenComplete(() {
                                        // cubitChart.changeSelectedAgents(null);
                                        // cubitChart.changeSelectedDepartment(null);
                                      });
                                    },
                                    icon: buildIconFilter()),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(spacing: 20.0, runSpacing: 5.0, children: [for (var i in state.itemNumbers) buttonTicket(i.number, i.img, i.subtitle)]),
                        const SizedBox(height: 20)
                      ])),

                  Expanded(
                      child: SingleChildScrollView(
                          child: Column(children: [
                    const SizedBox(height: 20),
                    LegendDefault(
                      listData: state.chartSla,
                      listColor: state.colorSla,
                      title: "${translation(context).chartSLA}:",
                    ),
                    LegendDefault(
                      listData: state.chartStatus,
                      listColor: state.colorStatus,
                      title: "${translation(context).chartStatus}:",
                    ),
                    LegendDefault(
                      listData: state.chartChannel,
                      listColor: state.colorChannel,
                      title: "${translation(context).chartChannel}:",
                    ),
                    // PieChartItem(
                    //     title: "${translation(context).chartSLA}:",
                    //     dataPieChart: state.chartSla,
                    //     isHidden: state.chartSla.every((element) => element.value.contains('0.0'))),
                    // PieChartItem(
                    //     title: "${translation(context).chartStatus}:",
                    //     dataPieChart: state.chartStatus,
                    //     isHidden: state.chartStatus.every((element) => element.value.contains('0.0'))),
                    // PieChartItem(
                    //     title: "${translation(context).chartChannel}:",
                    //     dataPieChart: state.chartChannel,
                    //     isHidden: state.chartChannel.every((element) => element.value.contains('0.0'))),
                  ]))),
                ],
              ),
              if (state.statusChart == StateChart.reportLoaded) LoadingWidget(title: translation(context).loading),
              if (state.statusChart == StateChart.failure)
                Container(
                  color: Colors.grey.withOpacity(0.5),
                  child: CupertinoAlertDialog(
                    title: const Text("Filter failed"),
                    content: const Text('Error , please try again!'),
                    actions: [
                      TextButton(
                          onPressed: () {
                            cubitChart.resetState();
                          },
                          child: const Text("OK"))
                    ],
                  ),
                )
            ],
          );
        }
        return LoadingWidget(title: 'no status');
      },
    ));
  }

  buildIconFilter() => const Icon(Icons.filter_alt_outlined, color: Colors.blue);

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
      onApplyClick: (start, end) async {
        setState(() {
          selectedDate = '${start.day}/${start.month}/${start.year} - ${end.day}/${end.month}/${end.year}';
          timeStart = '${start.day}/${start.month}/${start.year}';
          timeEnd = '${end.day}/${end.month}/${end.year}';
          dropdownTimesBackup = selectedDate;
        });
        ChartCubit.date = selectedDate ?? "";
        print('tuychinh ${ChartCubit.date}');
        Future.value(cubitChart.handleSelectFilter(ChartCubit.date));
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

  String getFilterName(String name) {
    switch (name) {
      case "Phiếu chưa xử lí":
        return translation(context).unsolvedTickets;
      case 'Phiếu mở mới':
        return translation(context).newOpenTicket;
      case "Phiếu quá hạn":
        return translation(context).overdueTickets;
      case 'Phiếu chưa phân công':
        return translation(context).unassignedTickets;
      case 'Phiếu đang chờ':
        return translation(context).pendingTickets;
      case 'Phiếu đã xử lí':
        return translation(context).solvedTickets;
      default:
        return '';
    }
  }

  Widget buttonTicket(String i, String icon, String subtitle) {
    return Column(
      children: [
        Container(
            constraints: const BoxConstraints(maxHeight: 25.0, maxWidth: 68.0),
            margin: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 2.0),
            // decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8.0)),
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
        Text(getFilterName(subtitle), style: const TextStyle(fontSize: 8), textAlign: TextAlign.center)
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
