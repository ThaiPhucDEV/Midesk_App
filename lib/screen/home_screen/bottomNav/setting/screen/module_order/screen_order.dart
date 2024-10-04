import 'package:flutter/material.dart';
import 'package:midesk/screen/home_screen/bottomNav/setting/screen/module_order/screen_new_order.dart';
import 'package:midesk/utils/components/text_customize.dart';
import 'package:midesk/utils/lang/l10n/language_constant.dart';
import 'package:midesk/screen/home_screen/bottomNav/setting/screen/module_order/screen_detail_order.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';
import 'package:midesk/utils/my_navigator.dart';

import '../../../../../../utils/custom_dropdown.dart';

class ScreenOrder extends StatefulWidget {
  const ScreenOrder({super.key});

  @override
  State<ScreenOrder> createState() => _ScreenOrderState();
}

class _ScreenOrderState extends State<ScreenOrder> {
  List<GlobalKey> listKey = [];
  List<int> dataM = [1, 2, 3, 4];
  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    listKey = List.generate(dataM.length, (index) => GlobalKey());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text('Order'),
          elevation: 0,
        ),
        body: Column(
          children: [
            Container(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 20),
              child: _buildHeader(),
            ),
            const Divider(),
            Expanded(
              child: ListView(
                children: [for (int index = 0; index < dataM.length; index++) _buildItemOrder(index)],
              ),
            )
          ],
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: kThemeApp,
          onPressed: () {
            MyNavigator.pushScreen(context, ScreenNewOrder());
          },
          child: Icon(Icons.add),
        ));
  }

  _buildHeader() {
    return Row(children: [
      Flexible(
        child: TextFormField(
          decoration: InputDecoration(
              contentPadding: EdgeInsets.zero,
              prefixIcon: IconButton(
                splashRadius: 20,
                icon: const Icon(Icons.search),
                onPressed: () {},
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              hintText: 'Nhập tìm kiếm',
              isDense: true),
        ),
      ),
      const SizedBox(width: 10),
      SizedBox(
          width: 40,
          child: TextButton(
              style: TextButton.styleFrom(
                  backgroundColor: Colors.grey[300],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.0),
                  )),
              onPressed: () {
                _showDialogFilter();
              },
              child: buildIconFilter()))
    ]);
  }

  buildIconFilter() => const Icon(Icons.filter_alt_outlined, color: Colors.blue);

  _buildText(String title, String input, {bool enableColor = false, bool enableBorder = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.0),
      child: Row(children: [
        Flexible(child: Text(style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500), title, overflow: TextOverflow.ellipsis)),
        const SizedBox.square(dimension: 4),
        enableBorder
            ? Flexible(
                child: Container(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12), border: Border.all(width: 0.1, color: kGreyText), color: Colors.orange.shade200),
                    child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        child: Text(maxLines: 1, input, style: const TextStyle(overflow: TextOverflow.ellipsis, fontSize: 10)))))
            : Flexible(
                child: Text(input,
                    maxLines: 1,
                    style: TextStyle(
                        overflow: TextOverflow.ellipsis,
                        fontSize: 12,
                        color: enableColor ? kThemeApp : null,
                        fontWeight: enableColor ? FontWeight.bold : null)))
      ]),
    );
  }

  void _showPopupMenu(int index) async {
    final RenderBox renderBox = listKey[index].currentContext!.findRenderObject() as RenderBox;
    final position = renderBox.localToGlobal(Offset.zero);
    final RelativeRect popupPosition = RelativeRect.fromLTRB(1, position.dy + 20, 0, 0);
    await showMenu(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      context: context,
      position: popupPosition,
      items: [
        const PopupMenuItem<String>(value: 'Chi tiết', child: Text('Chi tiết đơn hàng')),
        const PopupMenuItem<String>(value: 'Thông tin', child: Text('Thông tin khách'))
      ],
      elevation: 2.0,
    ).then((value) {
      if (value == 'Chi tiết') {
        _handleOpenDetail();
        // MyNavigator.pushScreen(context, const ScreenEvent());
      } else {}
    });
  }

  _buildItemOrder(int index) {
    return GestureDetector(
      key: listKey[index],
      onTap: () {
        _showPopupMenu(index);
      },
      child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(20.0), border: Border.all(width: 0.2), color: Colors.grey.shade100),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _buildText("Mã đơn:", 'DH92382', enableColor: true),
              _buildText("Khách:", 'Nguyễn Hằng', enableColor: true),
              _buildText("Phụ huynh:", 'Hằng Nguyễn'),
              _buildText("Phiếu:", '#3252'),
              _buildText("Kênh:", 'Cơ sở')
            ])),
            Expanded(
                child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      _buildText("Tổng tiền:", '22.000.000'),
                      _buildText("Trạng thái:", 'Chưa phát được', enableBorder: true),
                      _buildText("Ghi chú:", 'Note ghi chu'),
                      _buildText("Ngày tạo:", '2024-02-22'),
                      _buildText("Cập nhật:", '2024-03-12')
                    ])))
          ])),
    );
  }

  void _showDialogFilter() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              margin: const EdgeInsets.only(top: 14.0, right: 10.0),
              padding: const EdgeInsets.all(14.0),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                          margin: const EdgeInsets.only(bottom: 16.0, top: 4.0),
                          alignment: Alignment.center,
                          child: Text(translation(context).filter, style: TextStyleCustom.titleMedium(context, fontWeight: FontWeight.w500))),
                      _buildTField(hint: "Mã đơn hàng"),
                      _buildTField(hint: "Khách hàng"),
                      _buildTField(hint: "Phiếu"),
                      _buildTField(hint: "Ngày tạo", readOnly: true),
                      _buildDropDown(selectChannel, data, 'Channel'),
                      _buildDropDown(selectCreate, data2, 'Creator'),
                      _buildDropDown(selectStatus, data3, 'Status'),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () {},
                            style: OutlinedButton.styleFrom(
                                backgroundColor: kThemeApp, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                            child: Text(translation(context).submit, style: const TextStyle(color: kWhiteColor)),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton(
                              style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: Text(translation(context).cancel)),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: const CircleAvatar(minRadius: 14, backgroundColor: Colors.redAccent, child: Icon(Icons.close)),
              ),
            )
          ],
        ),
      ),
    );
  }

  _buildTField({String hint = '', bool readOnly = false}) {
    var borderRadius = BorderRadius.circular(12);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 3),
      height: 40,
      child: TextFormField(
        readOnly: readOnly,
        decoration: InputDecoration(
            hintStyle: const TextStyle(fontSize: 14),
            contentPadding: const EdgeInsets.all(12),
            isCollapsed: true,
            isDense: true,
            hintText: hint,
            border: OutlineInputBorder(borderRadius: borderRadius)),
      ),
    );
  }

  String? selectChannel;
  String? selectCreate;
  String? selectStatus;
  List<String> data = ['item11', 'item22'];
  List<String> data2 = ['item11', 'item22'];
  List<String> data3 = ['item31', 'item41'];

  _buildDropDown(String? selected, List<String> data, String? hint) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: CustomDropDown(isExpanded: true, data: selected, items: data, height: 40.0, hint: hint),
    );
  }

  void _handleOpenDetail() {
    MyNavigator.pushScreen(context, ScreenDetailOrder());
  }
}
