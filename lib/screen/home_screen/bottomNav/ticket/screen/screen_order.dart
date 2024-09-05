import 'dart:developer';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_order/ticket_order_cubit.dart';
import 'package:midesk/components/snackCustom.dart';
import 'package:midesk/components/text_customize.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kThemeApp,
        title: const Text("Order"),
        elevation: 0,
      ),
      body: Container(
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        child: BlocConsumer<TicketOrderCubit, TicketOrderState>(
          listener: (context, state) {},
          builder: (context, state) {
            switch (state.state) {
              case StateOrder.loaded:
                return SingleChildScrollView(
                  child: Column(mainAxisAlignment: MainAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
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
                    Divider(),
                    Row(children: [
                      Text("Order information: ", style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 15, fontWeight: FontWeight.w500))
                    ]),
                    Container(
                      width: double.infinity,
                      height: 200,
                      child: Text(''),
                    ),
                  ]),
                );
              default:
                return Text('Loading Order');
            }
          },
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
  List<String> items;
  String? selected;
  String? title;
  Function(String) onTap;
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
        widget.items.add('Add New');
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
                                              if (widget.items[index].contains('Add New') && widget.title == 'Product') {
                                                widget.onTap('a');
                                              } else {
                                                print('aaa');
                                                setState(() {
                                                  controller.text = widget.items[index];
                                                });
                                                // cubit.controlSearchProduct(false);
                                                setState(() {
                                                  isSearch = false;
                                                });
                                              }
                                            },
                                            child: Card(
                                                child: Padding(
                                              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                                              child: Text(widget.items[index]),
                                            ))),
                                        itemCount: widget.items.length)))
                        ])
                      : DropdownButtonHideUnderline(
                          child: DropdownButton2<String>(
                              buttonDecoration: isProduct ? null : border,
                              dropdownDecoration: border,
                              isExpanded: true,
                              hint: Text(hintDrop, style: TextStyle(fontSize: 14, color: Theme.of(context).hintColor)),
                              items: widget.items
                                  .map(
                                      (String item) => DropdownMenuItem<String>(value: item, child: Text(item, style: const TextStyle(fontSize: 14))))
                                  .toList(),
                              value: widget.selected,
                              onChanged: (String? value) {
                                if (value!.isEmpty) return;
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
