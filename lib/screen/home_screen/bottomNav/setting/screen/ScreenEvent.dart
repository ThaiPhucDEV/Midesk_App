import 'dart:developer';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:midesk/utils/accessories/style/HexColor.dart';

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
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(elevation: 0, title: const Text('Event')),
      body: Padding(
        padding: const EdgeInsets.all(6.0),
        child: Column(
          children: [
            const SizedBox(height: 10),
            SizedBox(
              height: 30,
              child: Row(
                children: [
                  Expanded(
                    child: ListView(scrollDirection: Axis.horizontal, children: [
                      Row(
                        children: [
                          CustomDropDownCalendar(items: items, data: filterMonth ?? ""),
                          (isModeDefault)
                              ? CustomDropDownCalendar(items: items2, data: filterMonth2 ?? "")
                              : CustomDropDownCalendar(items: items3, data: filterMonth3 ?? ""),
                          CustomDropDownCalendar(items: items, data: filterMonth ?? ""),
                        ],
                      )
                    ]),
                  ),
                  // IconButton(padding: EdgeInsets.zero, onPressed: () {}, icon: const Icon(FontAwesomeIcons.sliders, size: 20))
                  PopupMenuButton<int>(
                    padding: EdgeInsets.zero,
                    itemBuilder: (context) {
                      List<PopupMenuEntry<int>> menuItems = [];
                      for (int i = 0; i < popUps.length; i++) {
                        menuItems.add(
                          PopupMenuItem(
                            value: i,
                            child: Text(
                              popUps[i],
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        );
                        if (popUps[i] != popUps.last) {
                          menuItems.add(const PopupMenuDivider());
                        }
                      }
                      return menuItems;
                    },
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    offset: const Offset(0, 30), color: 'E9E9E9'.HexToColor(),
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
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Divider(),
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
                          (index) => Container(
                                margin: const EdgeInsets.fromLTRB(14, 10, 14, 0),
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
                                            SizedBox(width: 5),
                                            Expanded(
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
                              ))),
            ),
          ],
        ),
      ),
    );
  }

  Row buildRowItem(String title, String data) => Row(children: [
        Text(title, style: TextStyle(color: kGreyText)),
        Flexible(
            child: Text(
          '\t$data',
          style: TextStyle(fontSize: 13),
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
              setState(() {
                selectedDate = DateTime(selectedDate.year, selectedDate.month - 1);
              });
            },
          ),
          Text(
            DateFormat('MMMM yyyy').format(selectedDate),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward),
            onPressed: () {
              setState(() {
                selectedDate = DateTime(selectedDate.year, selectedDate.month + 1);
              });
            },
          ),
        ],
      ),
    );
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

  // Build each day tile
  Widget _buildDayTile(DateTime day, {bool? changeColor}) {
    bool isSelected = selectedDate.year == day.year && selectedDate.month == day.month && selectedDate.day == day.day;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedDate = day;
        });
      },
      child: Container(
        margin: const EdgeInsets.all(4.0),
        decoration: BoxDecoration(
          color: isSelected ? 'FCF8E3'.HexToColor() : Colors.transparent,
          borderRadius: BorderRadius.circular(8.0),
          border: isSelected ? Border.all(width: 0.5, color: Colors.grey) : null,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                day.day.toString(),
                style: TextStyle(
                  color: changeColor != true
                      ? isSelected
                          ? Colors.blue
                          : Colors.black
                      : Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CustomDropDownCalendar extends StatefulWidget {
  CustomDropDownCalendar({super.key, this.items = const [], this.data = ''});
  List<String> items;
  String data;
  @override
  State<CustomDropDownCalendar> createState() => _CustomDropDownCalendarState();
}

class _CustomDropDownCalendarState extends State<CustomDropDownCalendar> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: buildDropdownButton2(),
    );
  }

  DropdownButton2<String> buildDropdownButton2() {
    var border = BoxDecoration(border: Border.all(width: 0.5, color: Colors.grey), borderRadius: BorderRadius.circular(12));
    return DropdownButton2(
      buttonHeight: 35, itemPadding: const EdgeInsets.only(left: 12),
      // buttonPadding: EdgeInsets.symmetric(vertical: 0),
      isDense: true,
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
