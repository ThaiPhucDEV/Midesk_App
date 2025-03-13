import 'dart:developer';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_order/ticket_order_cubit.dart';
import 'package:midesk/utils/components/snackCustom.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/model/home/ticket/ticket/province.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';

import '../../../../../utils/components/text_customize.dart';

class ObjectOrder {
  String name;
  String price;
  String vat;
  int quantity;
  ObjectOrder({this.vat = '100.000', this.name = '', this.price = '', this.quantity = 0});
  // const ObjectOrder.empty({this.vat = '100.000', this.name = '', this.price = '', this.quantity = 0});
  factory ObjectOrder.fromJson(Map<String, dynamic> json) {
    return ObjectOrder(
      vat: json['vat'],
      name: json['name'],
      price: json['price'],
      quantity: json['quantily'],
    );
  }

  @override
  String toString() {
    return 'ObjectOrder{name: $name, price: $price, quantily: $quantity}';
  }

  ObjectOrder copyWith({
    String? name,
    String? price,
    String? vat,
    int? quantity,
  }) {
    return ObjectOrder(
      name: name ?? this.name,
      price: price ?? this.price,
      vat: vat ?? this.vat,
      quantity: quantity ?? this.quantity,
    );
  }
}

class ScreenOrderTicket extends StatefulWidget {
  const ScreenOrderTicket({super.key});

  @override
  State<ScreenOrderTicket> createState() => _ScreenOrderTicketState();
}

class _ScreenOrderTicketState extends State<ScreenOrderTicket> {
  //value dropdown
  String? dataProduct;
  String? dataCompany;
  String? dataChannel;

  final TextEditingController textEditingController = TextEditingController();
  final controllerNote = TextEditingController();
  final controllerAddress = TextEditingController();
  //text-field company

  final controllerName = TextEditingController();
  final controllerPhone = TextEditingController();
  final controllerEmail = TextEditingController();
  final controllerAddressCompany = TextEditingController();
  //text-field promotion
  var controllerPromotion = TextEditingController();
  var controllerShipFee = TextEditingController();
  var controllerDeposit = TextEditingController();
  late final TicketOrderCubit cubit;
  String vatAmount = '';

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    cubit = BlocProvider.of<TicketOrderCubit>(context);
    cubit.initScreen();
  }

  double sum = 0.0;
  //sum total final
  String sumTotal = '0';
  String formatVND = '0';
  bool isCheckBoxVat = false;
  String handleTotalAmount() {
    var totalAmount = sumTotal.replaceAll(',', '');
    var data = double.parse(totalAmount);
    return buildFormat(data);
  }

  String? selectStatus;
  bool firstClickStatus = false;
  List<String> listStatus = ['Khởi tạo', 'Huỷ bỏ', 'Hoàn thành', 'Thanh toán'];

  transStates(String title) {
    switch (title) {
      case "Khởi tạo":
        return translation(context).initialization;
      case "Huỷ bỏ":
        return translation(context).cancel;
      case "Hoàn thành":
        return translation(context).complete;
      case "Thanh toán":
        return translation(context).billing;
      default:
        return title;
    }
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
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 20),
                          child: Text(translation(context).status,
                              style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                        ),
                        DropdownButton2<String>(
                          items: listStatus.map((String value) {
                            return DropdownMenuItem<String>(value: value, child: Text(transStates(value)));
                          }).toList(),
                          onChanged: (data) {
                            setState(() {
                              selectStatus = data;
                            });
                          },
                          value: selectStatus,
                          // dropdownDecoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
                          hint: Text(selectStatus ?? translation(context).choose, style: const TextStyle(fontSize: 13, color: Colors.grey)),
                          style: const TextStyle(fontSize: 13, color: kBlackColor),
                          underline: const SizedBox(),
                          // buttonHeight: 30,
                          isDense: true,
                          dropdownStyleData: DropdownStyleData(
                              decoration: BoxDecoration(
                            border: Border.all(width: 1.0 / 2, color: Colors.grey),
                            borderRadius: BorderRadius.circular(12),
                          )),
                          buttonStyleData: ButtonStyleData(
                              decoration: BoxDecoration(
                            border: Border.all(width: 1.0 / 2, color: Colors.grey),
                            borderRadius: BorderRadius.circular(12),
                          )),
                          // buttonDecoration:
                          // BoxDecoration(
                          //   border: Border.all(width: 1.0 / 2, color: Colors.grey),
                          //   borderRadius: BorderRadius.circular(12),
                          // )
                        )
                      ],
                    ),
                    const SizedBox(height: 14),
                    DropDownOrder(
                        onTap: (p0) {
                          if (p0.name.contains('Thêm mới')) {
                            MySnackBar.showSnackBar(context, title: 'addnew companys');
                          } else {
                            if (firstClickStatus) return;
                            setState(() {
                              selectStatus = 'Khởi tạo';
                              firstClickStatus = true;
                            });
                          }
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
                    ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: state.dataOrders.isNotEmpty ? 200 : 0),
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
                              buildItemOrder(item, addCart: (data) {
                                var replace = data.replaceAll(',', '');
                                sum = (sum + double.parse(replace));
                                formatVND = buildFormat(sum);
                                sumTotal = buildFormat(sum);
                                _calculateTotalAmount();
                              }, onField: (data) {
                                var priceItem = item.price.replaceAll(',', '');
                                var onData = data.replaceAll(',', '');

                                if (priceItem == onData) return;
                                setState(() {
                                  sum = 0.0;
                                  sumTotal = "0.0";
                                  formatVND = "0";
                                });
                                for (var element in state.dataOrders) {
                                  setState(() => element.quantity = 0);
                                }
                                log("datadata $data");
                                _calculateTotalAmount();
                              }, removeCart: () {
                                var replace = item.price.replaceAll(',', '');
                                sum = (sum - double.parse(replace));
                                sumTotal = buildFormat(sum);
                                formatVND = buildFormat(sum);
                                _calculateTotalAmount();
                              }, valueText: item.price)
                          ]))
                        ])),
                    const Divider(),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      const Text("Total: ", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500)),
                      Padding(padding: const EdgeInsets.only(right: 4.0), child: Text(handleTotalAmount()))
                    ]),
                    buildItemPromotion("- Promotion: ", onFieldSubmit: (value) {
                      _calculateTotalAmount();
                    }, controller: controllerPromotion),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      const Text("VAT: ", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500)),
                      Padding(padding: const EdgeInsets.only(right: 4.0), child: Text(vatAmount))
                    ]),
                    buildItemPromotion("- Shipping fee: ", controller: controllerShipFee, onFieldSubmit: (value) {
                      _calculateTotalAmount();
                    }),
                    buildItemPromotion("- Deposit: ", controller: controllerDeposit, onFieldSubmit: (p0) {
                      _calculateTotalAmount();
                    }),
                    const SizedBox(height: 10),
                    const Divider(),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text("Total payment: ", style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                      Text("$formatVND VND", style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                    ])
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

  formatTextField(var controller) {
    var vat = controller.text.replaceAll(',', '');
    var dataVat = double.parse(vat);
    print('controller ${controller.text} dataVat $dataVat');
    final String formatted = _formatter.format(dataVat);
    controller.value = controller.value.copyWith(text: formatted, selection: TextSelection.collapsed(offset: formatted.length));
  }

  void _calculateTotalAmount({bool enterPrice = false}) {
    //convert total Amount //convert value to double
    var totalAmount = sumTotal.replaceAll(',', '');
    var valueAmount = double.parse(totalAmount);
    // if (valueAmount <= 0.0) return;
    //if quantily is 0 => clear data promotion ,ship and deposit,VAT
    if (sum == 0.0) {
      controllerPromotion.clear();
      controllerShipFee.clear();
      controllerDeposit.clear();
      vatAmount = buildFormat(0.0);
      return;
    }
    String discountText = controllerPromotion.text;
    String deliveryShipFee = controllerShipFee.text;
    String depositText = controllerDeposit.text;

    // convert to double
    double discount = discountText.isNotEmpty ? double.tryParse(discountText) ?? 0 : 0;
    double deliveryFee = deliveryShipFee.isNotEmpty ? double.tryParse(deliveryShipFee) ?? 0 : 0;
    double deposit = depositText.isNotEmpty ? double.tryParse(depositText) ?? 0 : 0;

    // update total amount , satisfy recipe
    setState(() {
      ///VAT
      if (valueAmount > 0.0) {
        var dataFormatVat = (valueAmount - discount) * 0.1;
        log('dataFormatVat $dataFormatVat');
        vatAmount = buildFormat(dataFormatVat);
      } else {
        vatAmount = buildFormat(0.0);
      }
      var vat = vatAmount.replaceAll(',', '');
      var dataVat = double.parse(vat);
      var finalAmount = valueAmount - discount + dataVat + deliveryFee - deposit;
      if (finalAmount >= 0.0) {
        //vat
        formatVND = buildFormat(finalAmount);
      } else {
        formatVND = buildFormat(0.0);
        controllerPromotion.clear();
        controllerDeposit.clear();
        controllerShipFee.clear();
        vatAmount = buildFormat(0.0);
        log('discount $vatAmount');
      }
      log('total Amount $finalAmount');
    });
    if (enterPrice) {}
  }

  //sum = sum + double.parse(item.price);
  Debouncers debounce = Debouncers();
  buildItemPromotion(String title, {Function(String)? onFieldSubmit, TextEditingController? controller}) {
    return Padding(
        padding: const EdgeInsets.fromLTRB(6, 6, 0, 6),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(title, style: const TextStyle(fontStyle: FontStyle.italic)),
          SizedBox(
              width: 140,
              child: TextFormField(
                  inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.allow(RegExp(r'^[0-9]*$'))],
                  keyboardType: const TextInputType.numberWithOptions(signed: true),
                  controller: controller,
                  onFieldSubmitted: onFieldSubmit,
                  cursorHeight: 16,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
                      isDense: true,
                      hintText: "0",
                      contentPadding: EdgeInsets.symmetric(vertical: 3, horizontal: 4))))
        ]));
  }

  final NumberFormat _formatter = NumberFormat('#,###');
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
                            const SizedBox(height: 20),
                            ElevatedButton(
                                onPressed: () {},
                                style: ElevatedButton.styleFrom(
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), backgroundColor: kThemeApp),
                                child: const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: Text("SUBMIT")))
                          ])));
                }
                return const Text('dialog');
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
                                      buildTFieldCompany('Name:', controller: controllerName, onClear: true),
                                      buildTFieldCompany('Phone:', controller: controllerPhone, onClear: true),
                                      buildTFieldCompany('Email:', controller: controllerEmail, onClear: true),
                                      buildTFieldCompany('Address:', controller: controllerAddressCompany, onClear: true),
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
                return const Text('dialog');
              })));
        });
  }

  text(String data) {
    log('text $data');
  }

  Widget buildTFieldCompany(String title, {bool onClear = false, TextEditingController? controller}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: StatefulBuilder(
          builder: (context, setState) => Row(children: [
            Expanded(child: Text(title, style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
            Expanded(
              flex: 3,
              child: TextFormField(
                  controller: controller,
                  onChanged: (value) {
                    setState(() {});
                  },
                  minLines: 1,
                  keyboardType: TextInputType.text,
                  maxLines: 3,
                  decoration: InputDecoration(
                      hintText: 'Enter $title'.replaceAll(':', ''),
                      hintStyle: const TextStyle(fontSize: 13),
                      suffixIcon: IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: () {
                          if (onClear) {
                            controller.text = '';
                            setState(() {});
                          }
                        },
                        icon: Icon(controller!.text.isNotEmpty ? Icons.highlight_remove_sharp : null),
                        splashRadius: 20,
                      ),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
            ),
            const SizedBox(width: 6)
          ]),
        ),
      );

  Widget buildDropProvinceCompany(String title, TicketOrderState state) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Expanded(child: Text(title, style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
        Expanded(
            flex: 3,
            child: SizedBox(
                height: 45,
                child: DropdownButtonHideUnderline(
                    child: DropdownButton2<Province>(
                        // isDense: true,
                        // buttonDecoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(width: 0.5, color: Colors.grey)),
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
                        })))),
        const SizedBox(width: 6)
      ]));

  Widget buildDropDistrictCompany(String title, TicketOrderState state) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Expanded(child: Text(title, style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
        Expanded(
            flex: 3,
            child: SizedBox(
                height: 45,
                child: DropdownButtonHideUnderline(
                    child: DropdownButton2<District>(
                        // buttonDecoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(width: 0.5, color: Colors.grey)),
                        isExpanded: true,
                        hint: Text('-Select district-', style: TextStyle(fontSize: 14, color: Theme.of(context).hintColor)),
                        items: state.districts
                            .map((District item) =>
                                DropdownMenuItem<District>(value: item, child: Text(item.name, style: const TextStyle(fontSize: 14))))
                            .toList(),
                        value: state.districtSelected,
                        onChanged: (District? value) {
                          cubit.handleSelectDistrict(value!);
                        })))),
        const SizedBox(width: 6)
      ]));

  buildItemOrder(ObjectOrder order, {Function(String)? addCart, Function(String)? onField, Function? removeCart, String? valueText}) {
    double price = double.parse(valueText?.replaceAll(',', '') ?? "");
    String formattedPrice = NumberFormat('#,##0').format(price);
    var controller2 = TextEditingController(text: formattedPrice);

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
            // Expanded(child: Text(formattedPrice, textAlign: TextAlign.start)),
            Expanded(
                child: TextFormField(
                    controller: controller2,
                    keyboardType: TextInputType.numberWithOptions(signed: true),
                    // initialValue: formattedPrice,
                    onFieldSubmitted: (value) {
                      onField!(value);
                      setState(() {
                        order.price = value;
                      });
                    },
                    decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(vertical: 4), isDense: true, border: OutlineInputBorder(borderSide: BorderSide())),
                    textAlign: TextAlign.end)),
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
                          removeCart!();
                        });
                      }
                    },
                    icon: const Icon(Icons.remove)),
                Text("${order.quantity}"),
                IconButton(
                    onPressed: () {
                      setState(() {
                        order.quantity++;
                        addCart!(order.price);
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
            decoration: InputDecoration(
                hintStyle: const TextStyle(fontSize: 14),
                hintText: 'Enter ${title.toLowerCase()}',
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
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
  var controllerProduct = TextEditingController();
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
                            controller: controllerProduct,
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
                                suffixIcon: controllerProduct.text.isNotEmpty
                                    ? IconButton(
                                        splashRadius: 20,
                                        onPressed: () {
                                          // cubit.controlSearchProduct(false);
                                          setState(() {
                                            isSearch = false;
                                          });
                                          controllerProduct.text = '';
                                        },
                                        icon: const Icon(Icons.highlight_remove_sharp),
                                      )
                                    : null),
                            onTap: () {
                              setState(() {
                                isSearch = true;
                              });
                              // cubit.controlSearchProduct(true);
                            },
                          ),
                          if (isSearch)
                            ConstrainedBox(
                                constraints: const BoxConstraints(maxHeight: 250, minHeight: 160),
                                // width: double.infinity,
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
                                            widget.onTap(ObjectOrder(name: 'Thêm mới'));
                                          }
                                        }),
                                    ListView.builder(
                                        padding: EdgeInsets.zero,
                                        shrinkWrap: true,
                                        itemBuilder: (context, index) => InkWell(
                                            onTap: () {
                                              controllerProduct.text = widget.items[index].name;
                                              isSearch = false;
                                              cubit.handleAddItemCart(widget.items[index]);
                                              widget.onTap(ObjectOrder(name: 'setstate'));
                                              // cubit.controlSearchProduct(false);
                                            },
                                            child: Card(
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                                child: Padding(
                                                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                                                  child: Text(widget.items[index].name),
                                                ))),
                                        itemCount: widget.items.length),
                                  ],
                                ))
                        ])
                      : DropdownButtonHideUnderline(
                          child: DropdownButton2<ObjectOrder>(
                              dropdownStyleData: DropdownStyleData(decoration: border),
                              buttonStyleData: ButtonStyleData(
                                decoration: isProduct ? null : border,
                              ),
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
                                } else {
                                  widget.onTap(value);
                                }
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
