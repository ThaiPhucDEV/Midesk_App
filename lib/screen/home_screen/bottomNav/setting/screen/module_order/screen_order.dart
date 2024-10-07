import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:midesk/bloc/order/order_cubit.dart';
import 'package:midesk/screen/home_screen/bottomNav/setting/screen/module_order/screen_new_order.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_ticket_screen.dart';
import 'package:midesk/utils/components/text_customize.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/screen/home_screen/bottomNav/setting/screen/module_order/screen_detail_order.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';
import 'package:midesk/utils/components/widgets/widget_emptydata.dart';
import 'package:midesk/utils/my_navigator.dart';
import '../../../../../../bloc/order/order_state.dart';
import '../../../../../../model/order/Order.dart';
import '../../../../../../utils/custom_dropdown.dart';
import '../../../../../../utils/customeRangePicker.dart';

class ScreenOrder extends StatefulWidget {
  const ScreenOrder({super.key});

  @override
  State<ScreenOrder> createState() => _ScreenOrderState();
}

class _ScreenOrderState extends State<ScreenOrder> {
  List<GlobalKey> listKey = [];
  late OrderCubit cubit;
  bool enableClear = false;
  final searchController = TextEditingController();

  @override
  void initState() {
    cubit = context.read<OrderCubit>();
    cubit.fetchListOrder();
    // TODO: implement initState
    super.initState();
    searchController.addListener(() {
      setState(() {
        enableClear = searchController.text.isNotEmpty;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text('Order'),
          elevation: 0,
        ),
        body: BlocBuilder<OrderCubit, OrderState>(
          builder: (context, state) {
            switch (state.status) {
              case OrderStatus.loaded || OrderStatus.empty:
                listKey = List.generate(state.orders!.length, (index) => GlobalKey());
                return Stack(children: [
                  Column(children: [
                    Container(padding: const EdgeInsets.only(left: 20, right: 20, top: 20), child: _buildHeader()),
                    const Divider(thickness: 1, height: 14),
                    Expanded(
                        child: ListView(
                            children: [for (int index = 0; index < state.orders!.length; index++) _buildItemOrder(index, state.orders![index])]))
                  ]),
                  if (state.status == OrderStatus.empty) EmptyData()
                ]);
              case OrderStatus.loading:
                return EmptyData();
              case OrderStatus.init:
                return const Center(child: CircularProgressIndicator());
              case OrderStatus.failure:
                return EmptyData();
            }
          },
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: kThemeApp,
          onPressed: () {
            MyNavigator.pushScreen(context, const ScreenNewOrder());
          },
          child: const Icon(Icons.add),
        ));
  }

  bool countDownSearch = false;
  _buildHeader() {
    return Row(children: [
      Flexible(
          child: TextFormField(
        controller: searchController,
        decoration: InputDecoration(
            suffixIcon: enableClear
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      searchController.clear();
                      cubit.fetchListOrder();
                    })
                : null,
            contentPadding: EdgeInsets.zero,
            prefixIcon: IconButton(
                splashRadius: 20,
                icon: const Icon(Icons.search),
                onPressed: () {
                  try {
                    if (countDownSearch) return;

                    String text = searchController.text;
                    cubit.fetchListOrder(search: text.isNotEmpty ? text : null);
                    setState(() => countDownSearch = true);
                  } finally {
                    Future.delayed(const Duration(seconds: 3), () => setState(() => countDownSearch = false));
                  }
                }),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
            hintText: 'Nhập tìm kiếm',
            isDense: true),
      )),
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

  _buildText(String title, String input, {bool enableColor = false, bool enableBorder = false, double fontSize = 12.0, bool isLeft = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: EdgeInsets.only(top: isLeft ? 0.0 : 1.0),
          child: Text(style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500), title, overflow: TextOverflow.ellipsis),
        ),
        const SizedBox.square(dimension: 4),
        enableBorder
            ? Flexible(
                child: Container(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12), border: Border.all(width: 0.1, color: kGreyText), color: _buildColor(input)),
                    child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
                        child: Text(maxLines: 1, input, style: const TextStyle(overflow: TextOverflow.ellipsis, fontSize: 10, color: kWhiteColor)))))
            : Flexible(
                child: Text(input,
                    maxLines: 2,
                    style: TextStyle(
                        overflow: TextOverflow.ellipsis,
                        fontSize: fontSize,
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
        const PopupMenuItem<String>(
            value: 'Chi tiết',
            child: Text(
              'Chi tiết đơn hàng',
              style: TextStyle(fontSize: 12),
            )),
        const PopupMenuItem<String>(value: 'Thông tin', child: Text('Thông tin khách', style: TextStyle(fontSize: 12)))
      ],
      elevation: 2.0,
    ).then((value) {
      if (value == 'Chi tiết') {
        _handleOpenDetail();
        // MyNavigator.pushScreen(context, const ScreenEvent());
      } else {}
    });
  }

  _buildItemOrder(int index, Order order) {
    return GestureDetector(
      key: listKey[index],
      onTap: () {
        _showPopupMenu(index);
      },
      child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 6.0),
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(20.0), border: Border.all(width: 0.2), color: Colors.grey.shade100),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _buildText("Khách:", order.ordCustomerName ?? 'Trống', enableColor: true, isLeft: true),
              Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: _buildText("Mã đơn:", '${order.ordCode}', enableColor: true, isLeft: true)),
              _buildText("Phiếu:", "${order.ticketId ?? 'Trống'}", isLeft: true),
              Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: _buildText("Kênh:", "${order.ordGroupName ?? 'Trống'}", isLeft: true)),
            ])),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _buildText("Tổng tiền:", order.formattedTotal(int.parse(order.ordRestOfTotal ?? ""))),
              _buildText("Ghi chú:", order.ordDescription!.isNotEmpty ? order.ordDescription! : 'Trống'),
              _buildText("Ngày tạo:", handleTime("${order.createdAt}"), fontSize: 10),
              _buildText("Cập nhật:", handleTime("${order.updatedAt}"), fontSize: 10),
              _buildText("Trạng thái:", '${order.ordStatusValue}', enableBorder: true),
            ]))
          ])),
    );
  }

  String handleTime(String data) {
    var outPut = DateFormat('dd-MM-yyyy HH:mm').format(DateTime.parse(data));
    return outPut;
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
                      _buildTField(
                          hint: "Ngày tạo",
                          readOnly: true,
                          onTap: () {
                            print('show Dialog filter date');
                            _filterByDate(context, setState);
                          }),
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

  DateTime? start;
  String? selectedDateTime;
  DateTime? end;
  String? timeStart;
  String? timeEnd;

  void _filterByDate(BuildContext context, StateSetter setState) {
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
          timeStart = '${start.day}/${start.month}/${start.year}';
          timeEnd = '${end.day}/${end.month}/${end.year}';
          log('onApplyClick ==> start: $timeStart end:: $timeEnd ');
        });
      },
      onCancelClick: () {},
    );
  }

  _buildTField({String hint = '', bool readOnly = false, Function()? onTap}) {
    var borderRadius = BorderRadius.circular(12);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 3),
      height: 40,
      child: TextFormField(
        onTap: onTap != null ? () => onTap() : null,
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
    MyNavigator.pushScreen(context, const ScreenDetailOrder());
  }

  Color _buildColor(String title) {
    log('_buildColor:: $title');
    switch (title) {
      case 'Hoàn thành':
        return Colors.blue;
      case 'Khởi tạo':
        return Colors.green;
      case 'Huỷ bỏ':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }
}
