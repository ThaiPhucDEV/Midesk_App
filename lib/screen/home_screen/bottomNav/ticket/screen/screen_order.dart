import 'dart:developer';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_order/ticket_order_cubit.dart';
import 'package:midesk/components/snackCustom.dart';
import 'package:midesk/components/text_customize.dart';
import 'package:midesk/model/home/ticket/ticket/province.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';

class ObjectOrder {
  String name;
  String price;
  int quantity;
  ObjectOrder({this.name = '', this.price = '', this.quantity = 0});
  factory ObjectOrder.fromJson(Map<String, dynamic> json) {
    return ObjectOrder(
      name: json['name'],
      price: json['price'],
      quantity: json['quantily'],
    );
  }

  @override
  String toString() {
    return 'ObjectOrder{name: $name, price: $price, quantily: $quantity}';
  }
}

class ScreenOrder extends StatefulWidget {
  const ScreenOrder({super.key});

  @override
  State<ScreenOrder> createState() => _ScreenOrderState();
}

class _ScreenOrderState extends State<ScreenOrder> {
  //value dropdown
  String? dataProduct;
  String? dataCompany;
  String? dataChannel;

  final TextEditingController textEditingController = TextEditingController();
  final controllerNote = TextEditingController();
  final controllerAddress = TextEditingController();
  late final TicketOrderCubit cubit;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    cubit = BlocProvider.of<TicketOrderCubit>(context);
    cubit.initScreen();
  }

  double sum = 0.0;
  String formatVND = '0';
  bool isCheckBoxVat = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kThemeApp,
        title: const Text("Order"),
        elevation: 0,
      ),
      body: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 0),
        child: BlocConsumer<TicketOrderCubit, TicketOrderState>(
          listener: (context, state) {
            if (state.message == 'exists data') {
              MySnackBar.showSnackBar(context, title: 'Đã tồn tại dữ liệu này', color: kredAccent);
            }
          },
          builder: (context, state) {
            switch (state.state) {
              case StateOrder.loaded:
                return ListView(children: [
                  Column(mainAxisAlignment: MainAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    DropDownOrder(
                        onTap: (p0) {
                          MySnackBar.showSnackBar(context, title: 'addnew companys');
                        },
                        items: state.listProduct,
                        title: 'Product'),
                    DropDownOrder(
                        onTap: (p0) {
                          if (p0.name.contains('Thêm mới')) {
                            buildDialogCreateCompany(context);
                          }
                          log('data company ${p0.name}');
                        },
                        items: state.listCompany,
                        title: 'Company'),
                    DropDownOrder(
                        onTap: (p0) {
                          if (p0.name.contains('Thêm mới')) {
                            buildDialogCreateChannel(context);
                          }
                        },
                        items: state.listChannel,
                        title: 'Channel'),
                    buildTField(title: 'Note', controller: controllerNote),
                    buildTField(title: 'Address', controller: controllerAddress),
                    const Divider(),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(children: [
                        Text("Order information: ", style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 15, fontWeight: FontWeight.w500))
                      ]),
                    ),
                    SizedBox(
                        height: state.dataOrders.isNotEmpty ? 160 : 0,
                        child: Column(children: [
                          const SizedBox(
                              height: 20,
                              child: DefaultTextStyle(
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                                    children: [
                                      Expanded(
                                          child: Text(
                                        'Name',
                                        textAlign: TextAlign.start,
                                      )),
                                      Expanded(
                                          child: Text(
                                        'Price',
                                        textAlign: TextAlign.start,
                                      )),
                                      Expanded(
                                          child: Text(
                                        'Quantily',
                                        textAlign: TextAlign.center,
                                      ))
                                    ],
                                  ))),
                          Expanded(
                              // width: double.infinity,
                              child: ListView(padding: EdgeInsets.zero, children: [
                            for (var item in state.dataOrders)
                              buildItemOrder(item, addCart: () {
                                sum = sum + double.parse(item.price);
                                formatVND = buildFormat(sum);
                              }, removeCart: () {
                                sum = sum - double.parse(item.price);
                                formatVND = buildFormat(sum);
                              })
                          ]))
                        ])),
                    const Divider(),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [const Text("Total: ", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500)), Text("$formatVND ")]),
                    buildItemPromotion("- Promotion: "),
                    const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [Text("VAT: ", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500)), Text("0")]),
                    buildItemPromotion("- Shipping fee: "),
                    buildItemPromotion("- Deposit: "),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text("Total payment: $formatVND", style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                        const Text(" VND")
                      ],
                    ),
                  ]),
                  Row(children: [
                    Checkbox(
                        value: isCheckBoxVat,
                        onChanged: (value) {
                          setState(() {
                            isCheckBoxVat = value!;
                            log('checkbox $isCheckBoxVat');
                          });
                        }),
                    Text('VAT', style: TextStyleCustom.dynamicBoldTextStyle(fontWeight: FontWeight.w500, fontSize: 14))
                  ]),
                  Container(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: TextButton(
                      onPressed: () {},
                      style: TextButton.styleFrom(backgroundColor: kThemeApp, shape: const StadiumBorder()),
                      child: const Padding(
                        padding: EdgeInsets.all(4.0),
                        child: Text("SUBMIT", style: TextStyle(color: kWhiteColor)),
                      ),
                    ),
                  )
                ]);
              default:
                return const Text('Loading Order');
            }
          },
        ),
      ),
    );
  }

  buildItemPromotion(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 6, 0, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontStyle: FontStyle.italic)),
          SizedBox(
              width: 80,
              child: TextFormField(
                cursorHeight: 18,
                textAlign: TextAlign.right,
                decoration: const InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
                  isDense: true,
                  hintText: "0",
                  contentPadding: EdgeInsets.only(top: 8, right: 4),
                ),
              ))
        ],
      ),
    );
  }

  String buildFormat(double data) => NumberFormat("#,##0").format(data);
  buildDialogCreateChannel(BuildContext context) {
    return showDialog(
        context: context,
        builder: (context) {
          return BlocProvider.value(
              value: cubit,
              child: Center(child: BlocBuilder<TicketOrderCubit, TicketOrderState>(builder: (context, state) {
                if (state.state == StateOrder.loaded) {
                  return Dialog(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            Text("Create Channel", style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                            Container(color: Colors.grey.shade300, height: 1, margin: const EdgeInsets.only(bottom: 10, top: 12)),
                            buildTFieldCompany('Title:', onClear: true, controller: controllerAddress),
                            SizedBox(height: 20),
                            ElevatedButton(
                                onPressed: () {},
                                style: ElevatedButton.styleFrom(
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), backgroundColor: kThemeApp),
                                child: const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: Text("SUBMIT")))
                          ])));
                }
                return Text('dialog');
              })));
        });
  }

  buildDialogCreateCompany(BuildContext context) {
    return showDialog(
        context: context,
        builder: (context) {
          return BlocProvider.value(
              value: cubit,
              child: Center(child: BlocBuilder<TicketOrderCubit, TicketOrderState>(builder: (context, state) {
                if (state.state == StateOrder.loaded) {
                  return Dialog(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            Text("Create Company", style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                            Container(color: Colors.grey.shade300, height: 1, margin: const EdgeInsets.only(bottom: 10, top: 12)),
                            Flexible(
                                child: SingleChildScrollView(
                                    padding: EdgeInsets.zero,
                                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                                      buildTFieldCompany('Name:'),
                                      buildTFieldCompany('Phone:'),
                                      buildTFieldCompany('Email:'),
                                      buildTFieldCompany('Address:'),
                                      buildDropProvinceCompany('Province', state),
                                      buildDropDistrictCompany('District', state),
                                      const SizedBox(height: 10),
                                      ElevatedButton(
                                          onPressed: () {},
                                          style: ElevatedButton.styleFrom(
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), backgroundColor: kThemeApp),
                                          child: const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: Text("SUBMIT")))
                                    ])))
                          ])));
                }
                return Text('dialog');
              })));
        });
  }

  text(String data) {
    log('text $data');
  }

  Widget buildTFieldCompany(String title, {bool onClear = false, TextEditingController? controller}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Expanded(child: Text(title, style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
          Expanded(
            flex: 3,
            child: TextFormField(
                controller: controller,
                onChanged: text,
                minLines: 1,
                keyboardType: TextInputType.text,
                maxLines: 3,
                decoration: InputDecoration(
                    suffixIcon: IconButton(
                      onPressed: () {
                        if (onClear) controller!.text = '';
                      },
                      icon: const Icon(Icons.highlight_remove_sharp),
                      splashRadius: 20,
                    ),
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
          ),
          const SizedBox(width: 6)
        ]),
      );

  Widget buildDropProvinceCompany(String title, TicketOrderState state) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Expanded(child: Text(title, style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
        Expanded(
            flex: 3,
            child: SizedBox(
                height: 40,
                child: DropdownButtonHideUnderline(
                    child: DropdownButton2<Province>(
                        // isDense: true,
                        buttonDecoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(width: 0.5, color: Colors.grey)),
                        isExpanded: true,
                        hint: Text('-Select province-', style: TextStyle(fontSize: 14, color: Theme.of(context).hintColor)),
                        items: state.provinces
                            .map((Province item) =>
                                DropdownMenuItem<Province>(value: item, child: Text(item.name, style: const TextStyle(fontSize: 14))))
                            .toList(),
                        value: state.provinceSelected,
                        onChanged: (Province? value) {
                          cubit.handleSelectProvince(value!);
                          // setState(() {
                          //   state.provinceSelected = value!;
                          // });
                        }))))
      ]));

  Widget buildDropDistrictCompany(String title, TicketOrderState state) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Expanded(child: Text(title, style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
        Expanded(
            flex: 3,
            child: SizedBox(
                height: 40,
                child: DropdownButtonHideUnderline(
                    child: DropdownButton2<District>(
                        buttonDecoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(width: 0.5, color: Colors.grey)),
                        isExpanded: true,
                        hint: Text('-Select district-', style: TextStyle(fontSize: 14, color: Theme.of(context).hintColor)),
                        items: state.districts
                            .map((District item) =>
                                DropdownMenuItem<District>(value: item, child: Text(item.name, style: const TextStyle(fontSize: 14))))
                            .toList(),
                        value: state.districtSelected,
                        onChanged: (District? value) {
                          cubit.handleSelectDistrict(value!);
                        }))))
      ]));

  buildItemOrder(ObjectOrder order, {Function? addCart, Function? removeCart}) {
    int price = int.parse(order.price);
    String formattedPrice = NumberFormat('#,###').format(price);

    return InkWell(
      onTap: () {},
      child: Dismissible(
        direction: DismissDirection.endToStart,
        key: Key(order.hashCode.toString()), // Unique key for each item
        confirmDismiss: (direction) {
          return showDialog(
              context: context,
              builder: (context) {
                return Dialog(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
                      Row(children: [
                        Padding(
                            padding: const EdgeInsets.only(top: 15.0, right: 16, left: 16),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              const Icon(FontAwesomeIcons.trashCan, size: 16),
                              const SizedBox(width: 4),
                              Text("Xoá order", style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 16))
                            ]))
                      ]),
                      Padding(padding: const EdgeInsets.all(12.0), child: Text("Bạn có muốn xoá ${order.name} không?")),
                      Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                        TextButton(
                            onPressed: () {
                              cubit.handleRemoveItemCart(order);
                              Navigator.pop(context);
                            },
                            child: const Text("OK")),
                        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
                        const SizedBox(width: 6)
                      ]),
                      const SizedBox(height: 10)
                    ]));
              });
        },
        background: Container(
          decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(12)),
          // Background color when swiping
          child: const Icon(Icons.delete, color: Colors.white, size: 25),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
        ),
        child: Row(
          // mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text(order.name)),
            Expanded(child: Text(formattedPrice, textAlign: TextAlign.start)),
            Expanded(
                child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                    onPressed: () {
                      if (order.quantity <= 0) {
                        return;
                      } else {
                        setState(() {
                          order.quantity--;
                        });
                        removeCart!();
                      }
                    },
                    icon: const Icon(Icons.remove)),
                Text("${order.quantity}"),
                IconButton(
                    onPressed: () {
                      setState(() {
                        order.quantity++;
                        addCart!();
                      });
                    },
                    icon: const Icon(Icons.add))
              ],
            ))
          ],
        ),
      ),
    );
  }

  buildTField({String title = '', TextEditingController? controller}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(title, style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
          ),
          TextFormField(
            keyboardType: TextInputType.text,
            maxLines: 3,
            minLines: 1,
            decoration: InputDecoration(hintText: 'Enter data', isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
            controller: controller,
          )
        ],
      ),
    );
  }
}

//ignore: must_be_immutable
class DropDownOrder extends StatefulWidget {
  DropDownOrder({super.key, this.items = const [], this.title, this.selected, required this.onTap});
  List<ObjectOrder> items;
  ObjectOrder? selected;
  String? title;
  Function(ObjectOrder) onTap;
  @override
  State<DropDownOrder> createState() => _DropDownOrderState();
}

class _DropDownOrderState extends State<DropDownOrder> {
  String hintDrop = '';
  late TicketOrderCubit cubit;
  initialDropdown() {
    switch (widget.title) {
      case "Product":
        hintDrop = 'Search';
      case "Channel":
        hintDrop = '- Select Channel -';
      case "Company":
        hintDrop = '- Select Company -';
    }
    if (widget.title!.contains('Product')) {
      if (!widget.items.contains('Add New')) {
        // widget.items.add(ObjectOrder(name: 'Add New'));
      }
    }
  }

  var controller = TextEditingController();
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    initialDropdown();
    cubit = context.read<TicketOrderCubit>();
  }

  bool isSearch = false;
  @override
  Widget build(BuildContext context) {
    //set border for dropdown
    var border = BoxDecoration(borderRadius: const BorderRadius.all(Radius.circular(12)), border: Border.all(width: 1, color: Colors.grey));
    //init dropdown hint
    var isProduct = widget.title == 'Product';
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: BlocBuilder<TicketOrderCubit, TicketOrderState>(
        builder: (context, state) {
          switch (state.state) {
            case StateOrder.loaded:
              {
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(widget.title!, style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                  ),
                  isProduct
                      ? Column(children: [
                          TextFormField(
                            controller: controller,
                            onChanged: (String value) {
                              setState(() {
                                isSearch = true;
                              });
                              // cubit.controlSearchProduct(true);
                            },
                            decoration: InputDecoration(
                                hintText: hintDrop,
                                prefixIcon: IconButton(
                                  splashRadius: 20,
                                  onPressed: () {},
                                  icon: const Icon(Icons.search),
                                ),
                                suffixIcon: IconButton(
                                  splashRadius: 20,
                                  onPressed: () {
                                    // cubit.controlSearchProduct(false);

                                    setState(() {
                                      isSearch = false;
                                    });
                                    controller.text = '';
                                  },
                                  icon: const Icon(Icons.highlight_remove_sharp),
                                )),
                            onTap: () {
                              setState(() {
                                isSearch = true;
                              });
                              // cubit.controlSearchProduct(true);
                            },
                          ),
                          if (isSearch)
                            SizedBox(
                                height: 200,
                                width: double.infinity,
                                child: Scrollbar(
                                    child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    TextButton(
                                        child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [Icon(Icons.add_circle_outline, size: 16), SizedBox(width: 4), Text("Thêm mới")]),
                                        onPressed: () {
                                          if (widget.title == 'Product') {
                                            widget.onTap(ObjectOrder());
                                          }
                                        }),
                                    ListView.builder(
                                        shrinkWrap: true,
                                        itemBuilder: (context, index) => InkWell(
                                            onTap: () {
                                              setState(() {
                                                controller.text = widget.items[index].name;
                                                isSearch = false;
                                              });
                                              cubit.handleAddItemCart(widget.items[index]);
                                              // cubit.controlSearchProduct(false);
                                            },
                                            child: Card(
                                                child: Padding(
                                              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                                              child: Text(widget.items[index].name),
                                            ))),
                                        itemCount: widget.items.length),
                                  ],
                                )))
                        ])
                      : DropdownButtonHideUnderline(
                          child: DropdownButton2<ObjectOrder>(
                              buttonDecoration: isProduct ? null : border,
                              dropdownDecoration: border,
                              isExpanded: true,
                              hint: Text(hintDrop, style: TextStyle(fontSize: 14, color: Theme.of(context).hintColor)),
                              items: widget.items
                                  .map((ObjectOrder item) =>
                                      DropdownMenuItem<ObjectOrder>(value: item, child: Text(item.name, style: const TextStyle(fontSize: 14))))
                                  .toList(),
                              value: widget.selected,
                              onChanged: (ObjectOrder? value) {
                                if (value!.name.isEmpty) return;
                                if (!value.name.contains("Thêm mới")) {
                                  setState(() {
                                    widget.selected = value;
                                  });
                                }
                                widget.onTap(value);
                              }))
                ]);
              }
            default:
              return const Text('Loading');
          }
        },
      ),
    );
  }
}
