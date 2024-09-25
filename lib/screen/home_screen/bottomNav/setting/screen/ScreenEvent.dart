import 'dart:developer';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:midesk/components/text_customize.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';
import 'package:midesk/utils/accessories/style/HexColor.dart';

import '../../../../../utils/customeRangePicker.dart';
import '../../../../navigation/Argument/agrument.dart';

class ScreenEvent extends StatelessWidget {
  const ScreenEvent({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        child: CalendarScreen(),
      ),
    );
  }
}

class CalendarScreen extends StatefulWidget {
  @override
  _CalendarScreenState createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  String? filterMonth = 'Tháng này';
  String? filterMonth2 = 'Ngày';
  String? filterMonth3 = 'Kích hoạt';

// List of items in our dropdown menu
  var items = [
    'Tháng này',
    'Tháng sau',
    'Tuần này',
    'Tuần sau',
    'Hôm nay',
    'Ngày mai',
    'Nhắc nhở một lần',
    'Nhắc nhở hằng ngày',
    'Nhắc nhở hàng tháng',
    'Nhắc nhở hang năm',
    'Tất cả'
  ];
  var items2 = ['Tháng', 'Tuần', 'Ngày'];
  var items3 = ['Kích hoạt', 'Đã huỷ', 'Đã có phiếu', 'Chưa có phiếu'];
  DateTime selectedDate = DateTime.now();
  List<String> weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  List<String> popUps = ['Mặc định', 'Chế độ danh sách'];
  bool isModeDefault = true;

  var border = BoxDecoration(border: Border.all(width: 0.5, color: Colors.grey), borderRadius: BorderRadius.circular(12));
  final List<GlobalKey> listKey = List.generate(3, (index) => GlobalKey());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: const Text('Event'),
      ),
      body: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10.0),
        // padding: const EdgeInsets.all(6.0),
        child: Column(
          children: [
            const SizedBox(height: 10.0),
            SizedBox(
              height: 30,
              child: Row(
                children: [
                  PopupMenuButton<int>(
                    padding: EdgeInsets.zero, splashRadius: 20.0,
                    itemBuilder: (context) {
                      List<PopupMenuEntry<int>> menuItems = [];
                      for (int i = 0; i < popUps.length; i++) {
                        menuItems.add(
                          PopupMenuItem(
                            height: 30.0,
                            value: i,
                            child: Text(
                              popUps[i],
                              style: const TextStyle(fontSize: 13.0),
                            ),
                          ),
                        );
                        if (popUps[i] != popUps.last) {
                          menuItems.add(const PopupMenuDivider());
                        }
                      }
                      return menuItems;
                    },
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                    offset: const Offset(0, 30.0),
                    elevation: 2,
                    // on selected we show the dialog box
                    onSelected: (value) {
                      setState(() {
                        if (value == 0) {
                          isModeDefault = true;
                        } else {
                          isModeDefault = false;
                        }
                      });
                    },
                    icon: const Icon(FontAwesomeIcons.sliders, size: 20),
                  ),
                  Expanded(
                    child: Scaffold(
                      body: ListView(scrollDirection: Axis.horizontal, children: [
                        Row(
                          children: [
                            CustomDropDownCalendar(items: items, data: filterMonth ?? ""),
                            (isModeDefault)
                                ? CustomDropDownCalendar(items: items2, data: filterMonth2 ?? "")
                                : CustomDropDownCalendar(items: items3, data: filterMonth3 ?? ""),
                            const SizedBox(width: 4),
                            InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () {
                                showCustomeDialogRangePicker(context, setState);
                              },
                              child: Ink(
                                height: 35.0,
                                decoration:
                                    BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(width: 0.5, color: Colors.grey)),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6),
                                  child: const Row(
                                    children: [
                                      Icon(Icons.calendar_month),
                                      Text("Tuỳ chỉnh"),
                                    ],
                                  ),
                                ),
                              ),
                            )
                          ],
                        )
                      ]),
                    ),
                  ),
                  // IconButton(padding: EdgeInsets.zero, onPressed: () {}, icon: const Icon(FontAwesomeIcons.sliders, size: 20))
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Divider(height: 5.0),
            Expanded(
              child: isModeDefault
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildHeader(),
                        _buildWeekDays(),
                        _buildCalendar(),
                      ],
                    )
                  : ListView(
                      children: List.generate(
                          3,
                          (index) => GestureDetector(
                                key: listKey[index],
                                onTap: () {
                                  final RenderBox renderBox = listKey[index].currentContext!.findRenderObject() as RenderBox;
                                  // vị trí Card trong màn hình
                                  final position = renderBox.localToGlobal(Offset.zero);
                                  showMenu(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16), // Bo tròn toàn bộ menu
                                    ),
                                    context: context,
                                    position: RelativeRect.fromLTRB(
                                      position.dx, // Tọa độ x
                                      position.dy + 20, // Tọa độ y
                                      0, // position.dx, // Chiều rộng của Card
                                      position.dy + renderBox.size.height, // Chiều cao của Card
                                    ),
                                    items: [
                                      const PopupMenuItem(value: 'open_ticket', child: Text('Mở phiếu')),
                                      const PopupMenuItem(value: 'open_event', child: Text('Mở event')),
                                    ],
                                  ).then((value) {
                                    if (value == 'open_ticket') {
                                      _handleSelectTicket(context);
                                      print('Mở open_ticket');
                                    } else if (value == 'open_event') {
                                      _handleSelectEvent();
                                    }
                                  });
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(top: 10, left: 10, right: 10),
                                  // margin: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                                  padding: const EdgeInsets.all(14),
                                  decoration: border,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                              Padding(
                                                padding: const EdgeInsets.only(top: 5.0),
                                                child: Badge(smallSize: 10, backgroundColor: index % 2 == 0 ? kredAccent : Colors.green),
                                              ),
                                              const SizedBox(width: 5),
                                              const Expanded(
                                                  child: Text(
                                                'Trao đổi sản phẩm  BYE, REFER, SUBSCRIBE, NOTIFY, INFO, PUBLISH, MESSAGE',
                                                style: TextStyle(fontSize: 16, color: kThemeApp),
                                                maxLines: 2,
                                              ))
                                            ]),
                                            const SizedBox(height: 6),
                                            buildRowItem('Bộ phận xử lí:', 'Hân đỗ'),
                                            const SizedBox(height: 6),
                                            buildRowItem('Người xử lí:', 'Hân đỗ'),
                                          ],
                                        ),
                                      ),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            buildRowItem('Phân loại:', 'Một lần'),
                                            const SizedBox(height: 6),
                                            buildRowItem('Ngày:', '23-12-2024 15:11'),
                                            const SizedBox(height: 6),
                                            Row(children: [
                                              const Text('Còn lại:\t'),
                                              const SizedBox(width: 10),
                                              Flexible(
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                                  decoration:
                                                      border.copyWith(color: kThemeApp, borderRadius: const BorderRadius.all(Radius.circular(8))),
                                                  child: Text('Haan do',
                                                      overflow: TextOverflow.ellipsis,
                                                      maxLines: 1,
                                                      style: Theme.of(context).textTheme.labelMedium?.copyWith(color: kWhiteColor)),
                                                ),
                                              )
                                            ]),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ))),
            ),
          ],
        ),
      ),
    );
  }

  DateTime? start;
  String? selectedDateTime;
  DateTime? end;
  String? timeStart;
  String? timeEnd;
  String? dropdownTimesBackup;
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
          // selectedDateTime = '${start.day}/${start.month}/${start.year} - ${end.day}/${end.month}/${end.year}';
          timeStart = '${start.day}/${start.month}/${start.year}';
          timeEnd = '${end.day}/${end.month}/${end.year}';
          // dropdownTimesBackup = selectedDateTime;
          log('start= $timeStart end= $timeEnd ');
        });
      },
      onCancelClick: () {
        setState(() {});
        log('start2= $start end= $end ');
      },
    );
  }

  Row buildRowItem(String title, String data) => Row(children: [
        Text(title, style: const TextStyle(color: kGreyText)),
        Flexible(
            child: Text(
          '\t$data',
          style: const TextStyle(fontSize: 13),
          maxLines: 1,
        ))
      ]);

  // Header for showing current month and year
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              handlePrevious();
            },
          ),
          Text(
            DateFormat('MMMM yyyy').format(selectedDate),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward),
            onPressed: () {
              handleNext();
            },
          ),
        ],
      ),
    );
  }

  var time = DateTime.now();
  //handle when onTap next button
  void handleNext() {
    var timeNow = DateTime(time.year, time.month);
    setState(() {
      if (DateTime(selectedDate.year, selectedDate.month + 1) == timeNow) {
        handleSelectDay(selectedDate);
      } else {
        selectedDate = DateTime(selectedDate.year, selectedDate.month + 1);
      }
    });
  }

//handle when onTap Previous button
  void handlePrevious() {
    var timeNow = DateTime(time.year, time.month);
    setState(() {
      if (DateTime(selectedDate.year, selectedDate.month - 1) == timeNow) {
        handleSelectDay(selectedDate);
      } else {
        selectedDate = DateTime(selectedDate.year, selectedDate.month - 1);
      }
    });
  }

  // Display weekdays
  Widget _buildWeekDays() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: weekdays
          .map(
            (day) => Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    day,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  // Calendar with days in a grid
  Widget _buildCalendar() {
    DateTime firstDayOfMonth = DateTime(selectedDate.year, selectedDate.month, 1);
    int firstWeekday = firstDayOfMonth.weekday - 1; // 0 for Sunday, 1 for Monday, ...
    int daysInMonth = DateTime(selectedDate.year, selectedDate.month + 1, 0).day;

    // Tính số ngày trong tháng trước cần hiển thị
    int daysInPreviousMonth = DateTime(selectedDate.year, selectedDate.month, 0).day;
    List<Widget> dayWidgets = [];

    // Thêm những ngày cuối cùng của tháng trước
    for (int i = firstWeekday - 1; i >= 0; i--) {
      DateTime previousMonthDate = DateTime(selectedDate.year, selectedDate.month - 1, daysInPreviousMonth - i);
      dayWidgets.add(_buildDayTile(previousMonthDate, changeColor: true));
    }

    // Thêm các ngày trong tháng hiện tại
    for (int day = 1; day <= daysInMonth; day++) {
      DateTime currentDate = DateTime(selectedDate.year, selectedDate.month, day);
      dayWidgets.add(_buildDayTile(currentDate));
    }

    // Thêm những ngày đầu của tháng tiếp theo để hoàn thành hàng cuối cùng
    int remainingDays = (7 - (dayWidgets.length % 7)) % 7;
    for (int nextDay = 1; nextDay <= remainingDays; nextDay++) {
      DateTime nextMonthDate = DateTime(selectedDate.year, selectedDate.month + 1, nextDay);
      dayWidgets.add(_buildDayTile(nextMonthDate, changeColor: true));
    }

    return Expanded(
      child: GridView.count(
        crossAxisCount: 7, // 7 cột cho các ngày trong tuần
        children: dayWidgets,
      ),
    );
  }

  formatTime(DateTime day) {
    return DateFormat('dd/MM/yyyy').format(day);
  }

  // Build each day tile
  Widget _buildDayTile(DateTime day, {bool? changeColor}) {
    bool isSelected = selectedDate.year == day.year && selectedDate.month == day.month && selectedDate.day == day.day;
    var colorToday = 'FCF8E3'.HexToColor();

    return GestureDetector(
        onTap: () {
          setState(() => selectedDate = day);
          handleOpenEvent();
        },
        child: Container(
            margin: const EdgeInsets.all(2.0),
            decoration: BoxDecoration(
              color: isSelected ? colorToday : Colors.transparent,
              borderRadius: BorderRadius.circular(8.0),
              border: isSelected ? Border.all(width: 0.5, color: Colors.grey) : null,
            ),
            child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(day.day.toString(),
                  style: TextStyle(
                      color: changeColor != true
                          ? isSelected
                              ? Colors.blue
                              : Colors.black
                          : Colors.grey,
                      fontWeight: FontWeight.bold)),
              if ("${formatTime(day)}" == '${formatTime(DateTime.now())}')
                Column(
                  children: [buildEvent(), buildEvent(isColor: false), const Text("+2", style: TextStyle(color: Colors.blue, fontSize: 10))],
                )
            ]))));
  }

  void handleOpenEvent() {
    showDialog(
        context: context,
        builder: (context) => Dialog(
            backgroundColor: Colors.transparent,
            child: Stack(children: [
              Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    shape: BoxShape.rectangle,
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  margin: const EdgeInsets.only(top: 13.0, right: 6, left: 6),
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        'Thursday, August 29',
                        style: Theme.of(context).textTheme.titleLarge!.copyWith(fontSize: 18, fontWeight: FontWeight.w500),
                      ),
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 400.0, minHeight: 100.0),
                      child: ListView(
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          children: List.generate(
                              9,
                              (index) => GestureDetector(
                                    onTap: () {
                                      Navigator.push(context, MaterialPageRoute(builder: (context) => ScreenDetailEvent()));
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
                                      child: Card(
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                        color: Colors.white,
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Padding(
                                                  padding: const EdgeInsets.symmetric(vertical: 4),
                                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                                    Text("Kiểm tra sản phẩm đang lỗi va dang dang dang danh ga ga g dang dang danh ga ga  ",
                                                        style: TextStyleCustom.bodyLarge(context, fontWeight: FontWeight.w500),
                                                        overflow: TextOverflow.ellipsis,
                                                        maxLines: 2),
                                                    const SizedBox(height: 4.0),
                                                    Text("${translation(context).assignTo} : Nguyễn hoàng thiên",
                                                        style: TextStyleCustom.bodySmall(context))
                                                  ]),
                                                ),
                                              ),
                                              const SizedBox(width: 5.0),
                                              Text("1$index:3$index", style: TextStyleCustom.bodySmall(context))
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ))),
                    ),
                    const SizedBox(height: 15.0)
                  ])),
              Positioned(
                  right: 0.0,
                  child: GestureDetector(
                      onTap: () {
                        Navigator.of(context).pop();
                      },
                      child: const CircleAvatar(radius: 14.0, backgroundColor: Colors.deepOrange, child: Icon(Icons.close, color: Colors.white))))
            ])));
  }

//line color row
  buildEvent({bool isColor = true}) {
    return Container(
      margin: const EdgeInsets.only(top: 1.5),
      height: 5,
      width: 25,
      decoration: BoxDecoration(color: isColor ? Colors.red : Colors.blue, borderRadius: BorderRadius.circular(10)),
    );
  }

  void handleSelectDay(DateTime input) {
    setState(() {
      selectedDate = DateTime.now();
    });
    return;
  }

  void _handleSelectEvent() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => ScreenDetailEvent()));
  }
}

void _handleSelectTicket(BuildContext context) {
  Navigator.pushNamed(context, RoutePaths.screen_ticketDetail,
      arguments: ArgDetailTicket(
        id: 6076,
      ));
}

class ScreenDetailEvent extends StatefulWidget {
  ScreenDetailEvent({super.key});

  @override
  State<ScreenDetailEvent> createState() => _ScreenDetailEventState();
}

class _ScreenDetailEventState extends State<ScreenDetailEvent> {
  DateTime? start;
  String? selectedDateTime;
  DateTime? end;
  String? timeStart;
  String? timeEnd;
  String? dropdownTimesBackup;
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
          // selectedDateTime = '${start.day}/${start.month}/${start.year} - ${end.day}/${end.month}/${end.year}';
          timeStart = '${start.day}/${start.month}/${start.year}';
          timeEnd = '${end.day}/${end.month}/${end.year}';
          // dropdownTimesBackup = selectedDateTime;
          log('start= $timeStart end= $timeEnd ');
        });
      },
      onCancelClick: () {
        setState(() {});
        log('start2= $start end= $end ');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        // resizeToAvoidBottomInset: true, // Giúp điều chỉnh layout khi bàn phím xuất hiện
        appBar: AppBar(title: const Text("Detail Event"), elevation: 0),
        body: ListView(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15), children: [
          buildItemTField('Tiêu đề*'),
          buildItemDropDown('Phân loại*', ['Sinh nhật', 'Bữa tối', 'Cà phê'], isExpanded: true, value: filter),
          buildItemTField('Ghi chú*'),
          buildItemTField('Địa điểm*'),
          buildItemDate(context),
          buildItemContact(),
          buildItemTField('Phiếu :', onlyRead: true),
          buildItemDropDown('Bộ phận xử lý*', ['Hoang han', 'Van quoc', 'Tan tien'], isExpanded: true, value: filter3),
          buildItemDropDown('Người xử lý*', ['Hoang han', 'Van quoc', 'Tan tien'], isExpanded: true, value: filter3),
          SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 100),
            child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                    backgroundColor: kThemeApp,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    )),
                child: Text(translation(context).submit)),
          )
        ]));
  }

  Column buildItemDate(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text.rich(TextSpan(children: _buildTextSpans('Chọn ngày*'), style: TextStyle(fontWeight: FontWeight.w600))),
          Row(children: [
            Expanded(
                child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: GestureDetector(
                        child: Container(
                            decoration:
                                BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(width: 0.5, color: Colors.grey.shade400)),
                            child: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                                child: Text("- Chọn ngày -", style: TextStyle(color: kGreyText)))),
                        onTap: () {
                          showCustomeDialogRangePicker(context, setState);
                        })))
          ])
        ])),
        ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 150, minWidth: 100),
            child: buildItemDropDown('Loại nhắc nhở*', ['Một lần', 'Hàng ngày'], isExpanded: true, value: filter2)),
      ])
    ]);
  }

  String? dataDanhxung = 'ong';
  String? dataRelation = 'Ban be';
  Row buildItemContact() {
    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
      Expanded(child: buildItemDropDown('Liên hệ*', ['Hoang han', 'Van quoc', 'Tan tien'], isExpanded: true, value: filter3)),
      Padding(
          padding: const EdgeInsets.only(top: 20.0, right: 10),
          child: SizedBox.square(
              dimension: 30,
              child: ElevatedButton(
                  style: const ButtonStyle(
                      shape: MaterialStatePropertyAll(CircleBorder()),
                      backgroundColor: MaterialStatePropertyAll(Colors.blue),
                      padding: MaterialStatePropertyAll(
                        EdgeInsets.zero,
                      )),
                  child: const Icon(Icons.add),
                  onPressed: () {
                    showDialog(
                        context: context,
                        builder: (context) {
                          return Dialog(
                              backgroundColor: Colors.transparent,
                              child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                                  child: Stack(children: [
                                    Container(
                                        decoration: BoxDecoration(
                                            color: Colors.grey.shade100, shape: BoxShape.rectangle, borderRadius: BorderRadius.circular(12.0)),
                                        margin: const EdgeInsets.only(top: 13.0, right: 6, left: 6),
                                        padding: const EdgeInsets.only(top: 10, right: 14, left: 14),
                                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                                          Text('Thêm liên hệ', style: TextStyleCustom.titleLarge(context)),
                                          const Divider(height: 1, color: Colors.black54),
                                          Flexible(
                                              child: SingleChildScrollView(
                                                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                                            const SizedBox(height: 10),
                                            buildItemTField('Họ và tên*'),
                                            buildItemDropDown('Danh xưng', ['ong', 'ba'], value: dataDanhxung, isExpanded: true),
                                            buildItemTField('Điện thoại*', isPhone: true),
                                            buildItemTField('Email'),
                                            buildItemTField('Địa chỉ'),
                                            buildItemDropDown('Mối quan hệ', ['Nguoi than', 'Ban be'], value: dataRelation, isExpanded: true),
                                            ElevatedButton(
                                              onPressed: () {},
                                              style: ElevatedButton.styleFrom(
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), backgroundColor: kThemeApp),
                                              child: Text(translation(context).submit),
                                            )
                                          ])))
                                        ])),
                                    Positioned(
                                        top: 0,
                                        right: 0,
                                        child: GestureDetector(
                                            onTap: () => Navigator.pop(context),
                                            child: const CircleAvatar(minRadius: 14, backgroundColor: Colors.red, child: Icon(Icons.close))))
                                  ])));
                        });
                  })))
    ]);
  }

  //color *
  List<TextSpan> _buildTextSpans(String text) {
    List<TextSpan> spans = [];
    StringBuffer buffer = StringBuffer();

    for (int i = 0; i < text.length; i++) {
      if (text[i] == '*') {
        if (buffer.isNotEmpty) {
          spans.add(TextSpan(text: "$buffer"));
          buffer.clear();
        }
        // Thêm dấu '*' với màu đỏ
        spans.add(const TextSpan(text: '*', style: TextStyle(color: Colors.red, fontSize: 19)));
      } else {
        buffer.write(text[i]);
      }
    }
    // Thêm phần còn lại của chuỗi
    if (buffer.isNotEmpty) {
      spans.add(
        TextSpan(text: "$buffer"),
      );
    }
    return spans;
  }

  buildItemTField(String title, {bool onlyRead = false, bool isPhone = false}) {
    var _border = OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(width: 1, color: Colors.grey.shade400));

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // Sử dụng DefaultTextStyle
      Text.rich(TextSpan(children: _buildTextSpans(title), style: TextStyle(fontWeight: FontWeight.w600))),
      Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextFormField(
            keyboardType: isPhone ? const TextInputType.numberWithOptions(signed: true) : null,
            maxLines: 2,
            minLines: 1,
            initialValue: onlyRead ? 'Phieu goi ra 083233534 da duoc kich hoat cho thiet bi ip12' : null,
            readOnly: onlyRead,
            style: const TextStyle(fontWeight: FontWeight.w500),
            decoration: InputDecoration(
                isDense: true,
                hintText: !onlyRead ? 'Nhập ${title.toLowerCase().replaceAll("*", '')}' : null,
                enabledBorder: _border,
                focusedBorder: _border),
          ))
    ]);
  }

  String? filter = 'Sinh nhật';
  String? filter2 = 'Một lần';
  String? filter3 = 'Hoang han';

  Column buildItemDropDown(String title, List<String> listData, {bool isExpanded = false, String? value}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text.rich(TextSpan(children: _buildTextSpans(title), style: TextStyle(fontWeight: FontWeight.w600))),
      Row(children: [
        Expanded(
            child: Container(
                height: 66.0,
                padding: const EdgeInsets.all(8.0),
                child: CustomDropDownCalendar(items: listData, data: value ?? "", isExpanded: isExpanded)))
      ])
    ]);
  }
}

class CustomDropDownCalendar extends StatefulWidget {
  CustomDropDownCalendar({super.key, this.items = const [], this.isExpanded = false, this.data = ''});
  List<String> items;
  String data;
  bool isExpanded;
  @override
  State<CustomDropDownCalendar> createState() => _CustomDropDownCalendarState();
}

class _CustomDropDownCalendarState extends State<CustomDropDownCalendar> {
  @override // Icon(Icons.calendar_month),
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: buildDropdownButton2(),
    );
  }

  buildDropdownButton2() {
    var border = BoxDecoration(border: Border.all(width: 0.5, color: Colors.grey), borderRadius: BorderRadius.circular(10));
    return DropdownButton2(
      buttonHeight: widget.isExpanded ? 55 : 35, itemPadding: const EdgeInsets.only(left: 12),
      // buttonPadding: EdgeInsets.symmetric(vertical: 0),
      isDense: true,
      isExpanded: widget.isExpanded ? true : false,
      underline: const SizedBox(),
      buttonDecoration: border,
      value: widget.data,
      dropdownDecoration: border,
      icon: const Icon(Icons.arrow_drop_down), itemHeight: 30,
      // Array list of items
      items: widget.items.map((String items) {
        return DropdownMenuItem(
          value: items,
          child: Text(
            items,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 13),
          ),
        );
      }).toList(),
      // After selecting the desired option,it will
      // change button value to selected value
      onChanged: (String? newValue) {
        setState(() {
          widget.data = newValue!;
        });
      },
    );
  }
}
