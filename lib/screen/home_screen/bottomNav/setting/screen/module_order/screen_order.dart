import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:midesk/bloc/order/detail_order/detail_order_cubit.dart';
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
import '../../../../../../utils/components/item_loading.dart';
import '../../../../../../utils/custom_dropdown.dart';
import '../../../../../../utils/customeRangePicker.dart';
import '../../../customer/screen_profile.dart';

class ScreenOrder extends StatefulWidget {
  ScreenOrder({super.key, this.scrollController});

  ScrollController? scrollController;
  @override
  State<ScreenOrder> createState() => _ScreenOrderState();
}

class _ScreenOrderState extends State<ScreenOrder> {
  late List<GlobalKey> listKey = [];
  late OrderCubit cubit;
  bool enableClear = false;
  final searchController = TextEditingController();
  int page = 1;

  @override
  void initState() {
    cubit = context.read<OrderCubit>();
    cubit.fetchListOrder();
    // TODO: implement initState
    super.initState();
    searchController.addListener(() {
      setState(() => enableClear = searchController.text.isNotEmpty);
    });
    widget.scrollController!.addListener(() {
      if (mounted) {
        if (widget.scrollController!.position.pixels == widget.scrollController!.position.maxScrollExtent) {
          log('loadmore TRUE');
          setState(() => page++);
          cubit.fetchListOrder(page: page, loadMore: true);
        }
      }
    });
  }

  // ScrollController scrollController = ScrollController();
  String? startForOneDate;
  String? endForOneDate;
  DateTime selectedDate = DateTime.now();

  Future _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2035),
    );
    if (picked != null && picked != selectedDate) {
      setState(() => selectedDate = picked);
    }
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
              case OrderStatus.loaded:
              case OrderStatus.empty:
              case OrderStatus.searching:
              case OrderStatus.loadMore:
                listKey = List.generate(state.orders?.length ?? 0, (index) => GlobalKey());
                return Stack(children: [
                  Column(children: [
                    Container(padding: const EdgeInsets.only(left: 20, right: 20, top: 10), child: _buildHeader(state)),
                    Container(
                        margin: const EdgeInsets.only(top: 10),
                        padding: const EdgeInsets.only(bottom: 10),
                        color: Colors.grey,
                        height: 0.5,
                        width: double.infinity),
                    Expanded(
                        child: Stack(
                      children: [
                        state.orders!.isNotEmpty
                            ? ListView.builder(
                                physics: const AlwaysScrollableScrollPhysics(),
                                controller: widget.scrollController,
                                padding: const EdgeInsets.only(top: 10.0),
                                itemBuilder: (context, index) {
                                  if (index < state.orders!.length) {
                                    return _buildItemOrder(index, state.orders![index]);
                                  } else {
                                    if (state.loadMore == true) {
                                      return const Center(
                                          child: SizedBox.square(dimension: 20.0, child: CircularProgressIndicator(color: kThemeApp)));
                                    } else if (state.loadMore == false) {
                                      return Container(
                                          alignment: Alignment.center,
                                          margin: const EdgeInsets.only(top: 5),
                                          child: const Text('No data to load!', style: TextStyle(color: kGreyText, fontStyle: FontStyle.italic)));
                                    } else if (state.loadMore == null) {
                                      return const SizedBox();
                                    }
                                  }
                                },
                                itemCount: state.orders!.length + 1)
                            : EmptyData(),
                        if (state.status == OrderStatus.searching) LoadingWidget(title: translation(context).loading)
                      ],
                    )),
                  ]),
                ]);
              case OrderStatus.loading:
                return EmptyData();
              case OrderStatus.init:
                return const Center(child: CircularProgressIndicator());
              case OrderStatus.failure:
                return EmptyData();
              default:
                return const Center(child: Text('Vui lòng liên hệ với Quản lý để được giải quyết'));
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

  _buildHeader(OrderState state) {
    return Row(children: [
      Flexible(
          child: TextFormField(
        controller: searchController,
        onFieldSubmitted: (value) {
          // if (countDownSearch) return;
          String text = searchController.text;
          cubit.fetchListOrder(search: text.isNotEmpty ? text : null);
          setState(() => countDownSearch = true);
        },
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
                    String param = 'ord_code<like>$text';
                    cubit.fetchListOrder(search: text.isNotEmpty ? param : null);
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
          child: Stack(
            children: [
              TextButton(
                  style: TextButton.styleFrom(
                      backgroundColor: Colors.grey[300],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.0),
                      )),
                  onPressed: () => _showDialogFilter().whenComplete(() => cubit.changeStateFilter(_getStateFilterAdvanced())),
                  child: buildIconFilter()),
              if (state.enableFilter)
                const Positioned(
                  top: 13.0,
                  right: 8.0,
                  child: Badge(),
                ),
            ],
          ))
    ]);
  }

  buildIconFilter() => const Stack(children: [
        Icon(Icons.filter_alt_outlined, color: Colors.blue),
        //      Positioned(right: 0, child: Badge(backgroundColor: Colors.red))
      ]);

  _buildText(String title, String input, {bool enableColor = false, bool enableBorder = false, double fontSize = 12.0, bool isLeft = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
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
                        borderRadius: BorderRadius.circular(6), border: Border.all(width: 0.1, color: kGreyText), color: _buildColor(input)),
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

  void _showPopupMenu(int index, Order order) async {
    final RenderBox renderBox = listKey[index].currentContext!.findRenderObject() as RenderBox;
    final position = renderBox.localToGlobal(Offset.zero);
    final RelativeRect popupPosition = RelativeRect.fromLTRB(1, position.dy + 20, 0, 0);
    await showMenu(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      context: context,
      position: popupPosition,
      items: [
        PopupMenuItem<String>(
            value: 'Chi tiết',
            onTap: () {
              _handleOpenDetail(order);
            },
            child: const Text('Chi tiết đơn hàng', style: TextStyle(fontSize: 12))),
        PopupMenuItem<String>(
            value: 'Thông tin',
            child: const Text('Thông tin khách', style: TextStyle(fontSize: 12)),
            onTap: () {
              Navigator.pushNamed(context, RoutePaths.screen_inforContact,
                  arguments: ArgInforContact(
                    id: order.ordCustomerId ?? 0,
                    tContact: TypeContact.fromOrder,
                    type: TypeScreen.fromOrder,
                  ));
            })
      ],
      elevation: 2.0,
    );
  }

  _buildItemOrder(int index, Order order) {
    return GestureDetector(
      key: listKey[index],
      onTap: () => _showPopupMenu(index, order),
      child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 6.0),
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(20.0), border: Border.all(width: 0.2), color: Colors.grey.shade100),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _buildText("Khách:", order.ordCustomerName ?? 'Trống', enableColor: true, isLeft: true),
              Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: _buildText("Mã đơn:", '${order.ordCode}', enableColor: true, isLeft: true)),
              _buildText("Phiếu:", "${order.ticketCode ?? 'Trống'}", isLeft: true),
              Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: _buildText("Kênh:", "${order.ordGroupName ?? 'Trống'}", isLeft: true)),
            ])),
            const SizedBox(width: 10.0),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _buildText("Trạng thái:", '${order.ordStatusValue}', enableBorder: true),
              _buildText("Ngày tạo:", handleTime("${order.createdAt}"), fontSize: 10),
              _buildText("Cập nhật:", handleTime("${order.updatedAt}"), fontSize: 10),
              _buildText("Ghi chú:", order.ordDescription!.isNotEmpty ? order.ordDescription! : 'Trống'),
              _buildText("Tổng tiền:", order.formattedTotal(int.parse(order.ordRestOfTotal ?? ""))),
            ]))
          ])),
    );
  }

  //convert time by require
  String handleTime(String data) {
    var outPut = DateFormat('dd-MM-yyyy HH:mm').format(DateTime.parse(data));
    return outPut;
  }

  final ordTextController = TextEditingController();
  final customerTextController = TextEditingController();
  final ticketTextController = TextEditingController();
  final dateCustomeTextController = TextEditingController();
  final dateTextController = TextEditingController();

  //get current state filter to show/hide notify
  bool _getStateFilterAdvanced() {
    List<dynamic> listState = [
      ordTextController.text.isEmpty ? false : true,
      customerTextController.text.isEmpty ? false : true,
      ticketTextController.text.isEmpty ? false : true,
      dateCustomeTextController.text.isEmpty ? false : true,
      dateTextController.text.isEmpty ? false : true,
      selectChannel == null ? false : true,
      selectCreator == null ? false : true,
      selectStatus == null ? false : true
    ];
    return listState.any((element) => element == true) ? true : false;
  }

  Future<void> _showDialogFilter() async {
    var getKey = PreferenceUtils.getString('keyDomain') ?? "";
    (getKey.contains('uat') || getKey.isEmpty)
        ? listChannel = ['Đại lý', 'Marketting', 'Onlline', "Shop", 'Siêu thị']
        : listChannel = ['Chat', 'Facebook', 'Kênh thoại', "Phone", 'Thị trường'];

    await showDialog(
        context: context,
        builder: (context) => Dialog(
            backgroundColor: Colors.transparent,
            child: Stack(children: [
              Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                  margin: const EdgeInsets.only(top: 14.0, right: 10.0),
                  padding: const EdgeInsets.all(14.0),
                  child: StatefulBuilder(
                      builder: (context, setState) => SingleChildScrollView(
                          child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                                Container(
                                    margin: const EdgeInsets.only(bottom: 16.0, top: 4.0),
                                    alignment: Alignment.center,
                                    child:
                                        Text(translation(context).filter, style: TextStyleCustom.titleMedium(context, fontWeight: FontWeight.w500))),
                                _buildTField(hint: "Mã đơn hàng", controller: ordTextController, setState: setState),
                                _buildTField(hint: "Khách hàng", controller: customerTextController, setState: setState),
                                _buildTField(hint: "Phiếu", controller: ticketTextController, setState: setState),
                                _buildTField(
                                    controller: dateTextController,
                                    hint: "Ngày tạo",
                                    readOnly: true,
                                    onTap: () async {
                                      _selectDate(context).then((value) {
                                        log('selected Date $selectedDate');
                                        // Lúc bắt đầu ngày: 2024-10-31 00:00:00.000
                                        DateTime startOfDay = DateTime(selectedDate.year, selectedDate.month, selectedDate.day, 0, 0, 0);
                                        int startTimestamp = startOfDay.millisecondsSinceEpoch ~/ 1000;
                                        // Lúc kết thúc ngày: 2024-10-31 23:59:59.999
                                        DateTime endOfDay = DateTime(selectedDate.year, selectedDate.month, selectedDate.day, 23, 59, 59, 999);
                                        int endTimestamp = endOfDay.millisecondsSinceEpoch ~/ 1000;
                                        var formatTime = DateFormat('dd/MM/yyyy');
                                        setState(() {
                                          startForOneDate = startTimestamp.toString();
                                          endForOneDate = endTimestamp.toString();
                                        });
                                        log('start $startForOneDate end:: $endForOneDate');
                                        dateTextController.text = formatTime.format(selectedDate);
                                      });
                                    },
                                    setState: setState),
                                _buildTField(
                                    controller: dateCustomeTextController,
                                    hint: "Tuỳ chỉnh ngày",
                                    readOnly: true,
                                    onTap: () async {
                                      print('show Dialog filter date');
                                      await _filterByDate(context, setState).then((value) {
                                        print('end filter:: $value');
                                        var formatTime = DateFormat('dd/MM/yyyy');
                                        if (startDate1 != null) {
                                          setState(() =>
                                              dateCustomeTextController.text = '${formatTime.format(startDate1!)} - ${formatTime.format(endDate1!)}');
                                        }
                                      });
                                    },
                                    setState: setState),
                                Row(children: [
                                  Expanded(
                                      child: _buildDropDown(
                                    selectChannel,
                                    listChannel,
                                    'Channel',
                                    setState,
                                    (p0) {
                                      setState(() => selectChannel = p0);
                                    },
                                  )),
                                  if (selectChannel != null)
                                    _handleClearDrop(selectChannel, (p0) {
                                      setState(() => selectChannel = null);
                                    })
                                ]),
                                Row(children: [
                                  Expanded(
                                      child: _buildDropDown(selectCreator, data2, 'Creator', setState, (p0) {
                                    setState(() => selectCreator = p0);
                                  })),
                                  if (selectCreator != null) _handleClearDrop(selectCreator, (p0) => setState(() => selectCreator = null))
                                ]),
                                Row(children: [
                                  Expanded(
                                      child: _buildDropDown(selectStatus, listCreator, 'Status', setState, (p0) {
                                    setState(() => selectStatus = p0);
                                  })),
                                  if (selectStatus != null)
                                    _handleClearDrop(selectStatus, (p0) {
                                      setState(() => selectStatus = null);
                                    })
                                ]),
                                Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                                  OutlinedButton(
                                    onPressed: () {
                                      _handleFilter();
                                      cubit.changeStateFilter(_getStateFilterAdvanced());
                                      MyNavigator.pop(context);
                                    },
                                    style: OutlinedButton.styleFrom(
                                        backgroundColor: kThemeApp, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                                    child: Text(translation(context).submit, style: const TextStyle(color: kWhiteColor)),
                                  ),
                                  const SizedBox(width: 10),
                                  OutlinedButton(
                                      style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                                      onPressed: () => Navigator.pop(context),
                                      child: Text(translation(context).cancel))
                                ])
                              ]))))),
              Positioned(
                  top: 0,
                  right: 0,
                  child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const CircleAvatar(minRadius: 14, backgroundColor: Colors.redAccent, child: Icon(Icons.close))))
            ])));
  }

  InkWell _handleClearDrop(String? data, Function(String)? onTap) {
    return InkWell(
        child: const Padding(
          padding: EdgeInsets.only(left: 6.0),
          child: Icon(Icons.highlight_remove_sharp, color: Colors.grey),
        ),
        onTap: () {
          onTap!(data!);
        });
  }

  void _handleFilter() {
    String searchParams = '';
    if (ordTextController.text.isNotEmpty) {
      if (searchParams.isNotEmpty) searchParams = '$searchParams,';
      searchParams = '${searchParams}ord_code<like>${ordTextController.text}';
    }
    if (customerTextController.text.isNotEmpty) {
      if (searchParams.isNotEmpty) searchParams = '$searchParams,';
      searchParams = '${searchParams}ord_customer_name<like>${customerTextController.text}';
    }

    if (ticketTextController.text.isNotEmpty) {
      if (searchParams.isNotEmpty) searchParams = '$searchParams,';
      searchParams = '${searchParams}ticket_code<=>${ticketTextController.text}';
    }
    if (dateCustomeTextController.text.isNotEmpty) {
      if (searchParams.isNotEmpty) searchParams = '$searchParams,';
      searchParams = '${searchParams}created_at<between>$timeStart-$timeEnd';
    }
    if (selectChannel != null) {
      if (searchParams.isNotEmpty) searchParams = '$searchParams,';
      searchParams = '${searchParams}ord_group_name<like>$selectChannel';
    }
    if (selectStatus != null) {
      if (searchParams.isNotEmpty) searchParams = '$searchParams,';
      searchParams = '${searchParams}ord_status_value<like>$selectStatus';
    }
    if (startForOneDate != null && endForOneDate != null) {
      if (searchParams.isNotEmpty) searchParams = '$searchParams,';
      searchParams = '${searchParams}created_at<between>$startForOneDate-$endForOneDate';
    }
    // call api get order
    cubit.fetchListOrder(search: searchParams);
  }

  DateTime? startDate;
  DateTime? endDate;
  DateTime? startDate1;
  DateTime? endDate1;

  String? selectedDateTime;
  String? timeStart;
  String? timeEnd;

  Future _filterByDate(BuildContext context, StateSetter setState) async {
    await showCustomDateRangePicker(
      context,
      dismissible: true,
      minimumDate: DateTime.now().subtract(const Duration(days: 1000)),
      maximumDate: DateTime.now().add(const Duration(days: 1130)),
      endDate: endDate,
      startDate: startDate,
      backgroundColor: Colors.white,
      primaryColor: kThemeApp,
      onApplyClick: (start, end) async {
        timeStart = start.millisecondsSinceEpoch.toString();
        DateTime endOfDay = DateTime(end.year, end.month, end.day, 23, 59, 59, 999);

        timeEnd = endOfDay.millisecondsSinceEpoch.toString();

        setState(() {
          startDate1 = start;
          endDate1 = end;
          timeStart = (int.parse(timeStart!) / 1000).round().toString();
          timeEnd = (int.parse(timeEnd!) / 1000).round().toString();
          log('onApplyClick ==> start: $timeStart end:: $endOfDay ');
        });
      },
      onCancelClick: () {},
    );
  }

  _buildTField({String hint = '', bool readOnly = false, Function()? onTap, required TextEditingController controller, dynamic setState}) {
    var borderRadius = BorderRadius.circular(12);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 3),
      height: 40,
      child: Row(
        children: [
          Expanded(
              child: TextFormField(
                  style: const TextStyle(fontSize: 14.0),
                  controller: controller,
                  onTap: onTap != null ? () => onTap() : null,
                  readOnly: readOnly,
                  onChanged: (value) {
                    setState(() {});
                  },
                  decoration: InputDecoration(
                      hintStyle: const TextStyle(fontSize: 14, color: Colors.grey),
                      contentPadding: const EdgeInsets.all(12),
                      isCollapsed: true,
                      isDense: true,
                      hintText: hint,
                      border: OutlineInputBorder(borderRadius: borderRadius)))),
          if (controller.text.isNotEmpty)
            _handleClearDrop(
              '',
              (fn) => setState(() => controller.text = ''),
            )
        ],
      ),
    );
  }

  String? selectChannel;
  String? selectCreator;
  String? selectStatus;
  List<String> listChannel = [];
  List<String> data2 = ['Creator 1', 'Creator 2'];
  List<String> listCreator = [
    'Hoàn thành',
    'Khởi tạo',
    'Huỷ bỏ',
    'Chưa phát được',
    'Đã phát thành công',
  ];

  _buildDropDown(String? selected, List<String> data, String? hint, Function(void Function()) setState, Function(String)? onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: CustomDropDown(
        isExpanded: true,
        data: selected,
        items: data,
        height: 40.0,
        hint: hint,
        onSelected: (p0) {
          onTap!(p0);
        },
      ),
    );
  }

  void _handleOpenDetail(Order order) {
    MyNavigator.pushScreen(
        context,
        BlocProvider(
            create: (BuildContext context) => DetailOrderCubit(),
            child: ScreenDetailOrder(
              id: order.ordCode,
            )));
  }

  Color _buildColor(String title) {
    log('_buildColor:: $title');
    switch (title) {
      case 'Hoàn thành':
        return Colors.blue;
      case 'Khởi tạo':
        return Colors.green;
      case 'Hủy bỏ':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }
}
