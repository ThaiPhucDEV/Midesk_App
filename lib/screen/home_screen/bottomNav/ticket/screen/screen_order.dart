import 'dart:developer';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_order/ticket_order_cubit.dart';
import 'package:midesk/components/snackCustom.dart';
import 'package:midesk/components/text_customize.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';

class ObjectOrder {
  String name;
  String price;
  int quantily;
  ObjectOrder({this.name = '', this.price = '', this.quantily = 0});
  factory ObjectOrder.fromJson(Map<String, dynamic> json) {
    return ObjectOrder(
      name: json['name'],
      price: json['price'],
      quantily: json['quantily'],
    );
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
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kThemeApp,
        title: const Text("Order"),
        elevation: 0,
      ),
      body: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        child: BlocConsumer<TicketOrderCubit, TicketOrderState>(
          listener: (context, state) {},
          builder: (context, state) {
            switch (state.state) {
              case StateOrder.loaded:
                return ListView(
                  children: [
                    Column(mainAxisAlignment: MainAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                      DropDownOrder(
                          onTap: (p0) {
                            MySnackBar.showSnackBar(context, title: 'addnew companys');
                          },
                          items: state.listProduct,
                          title: 'Product'),
                      DropDownOrder(
                          onTap: (p0) {
                            log('data company ${p0}');
                          },
                          items: state.listCompany,
                          title: 'Company'),
                      DropDownOrder(
                          onTap: (p0) {
                            log('data listChannel ${p0}');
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
                          width: double.infinity,
                          height: 180,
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
                                buildItemOrder(item, addCard: () {
                                  sum = sum + double.parse(item.price);
                                  formatVND = NumberFormat("#,##0").format(sum);
                                }, removeCard: () {
                                  sum = sum - double.parse(item.price);
                                  formatVND = NumberFormat("#,##0").format(sum);
                                })
                            ]))
                          ])),
                      const Divider(),
                      Row(
                        children: [
                          Text("Total payment: $formatVND", style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                          Text(" VND")
                        ],
                      ),
                    ])
                  ],
                );
              default:
                return Text('Loading Order');
            }
          },
        ),
      ),
    );
  }

  buildItemOrder(ObjectOrder order, {Function? addCard, Function? removeCard}) {
    int price = int.parse(order.price);
    String formattedPrice = NumberFormat('#,###').format(price);

    return Dismissible(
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
                            Icon(FontAwesomeIcons.trashCan, size: 16),
                            SizedBox(width: 4),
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
                          child: Text("OK")),
                      TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
                      SizedBox(width: 6)
                    ]),
                    SizedBox(height: 10)
                  ]));
            });
      },
      background: Container(
        decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(12)),
        // Background color when swiping
        child: Icon(Icons.delete, color: Colors.white, size: 25),
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20),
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
                    if (order.quantily <= 0) {
                      return;
                    } else {
                      setState(() {
                        order.quantily--;
                      });
                      removeCard!();
                    }
                  },
                  icon: const Icon(Icons.remove)),
              Text("${order.quantily}"),
              IconButton(
                  onPressed: () {
                    setState(() {
                      order.quantily++;
                      // order.quantily++;
                      addCard!();
                    });
                  },
                  icon: Icon(Icons.add))
            ],
          ))
        ],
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
        widget.items.add(ObjectOrder(name: 'Add New'));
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
                                  icon: Icon(Icons.search),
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
                                  icon: Icon(Icons.highlight_remove_sharp),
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
                                    child: ListView.builder(
                                        shrinkWrap: true,
                                        itemBuilder: (context, index) => InkWell(
                                            onTap: () {
                                              if (widget.items[index].name.contains('Add New') && widget.title == 'Product') {
                                                widget.onTap(ObjectOrder());
                                              } else {
                                                setState(() {
                                                  controller.text = widget.items[index].name;
                                                  isSearch = false;
                                                });
                                                cubit.handleAddItemCart(widget.items[index]);
                                                // cubit.controlSearchProduct(false);
                                              }
                                            },
                                            child: Card(
                                                child: Padding(
                                              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                                              child: Text(widget.items[index].name),
                                            ))),
                                        itemCount: widget.items.length)))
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
                                widget.onTap(value);
                                setState(() {
                                  widget.selected = value;
                                });
                              }))
                ]);
              }
            default:
              return Text('Loading');
          }
        },
      ),
    );
  }
}
