import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/contact_bloc/cubit/contact_cubit.dart';
import 'package:midesk/components/text_customize.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/libs/item_loading.dart';
import '../../../../../model/home/contacts/contact.dart';

class ItemZNS extends StatefulWidget {
  const ItemZNS({super.key});

  @override
  State<ItemZNS> createState() => _ItemZNSState();
}

class _ItemZNSState extends State<ItemZNS> {
  late ContactsCubit cubit;
  List<TextEditingController> texts = [];
  String dropdownValueOA = '-OA-';
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  @override
  void initState() {
    super.initState();
    cubit = BlocProvider.of(context);

    cubit.initDataTextField(phoneController, nameController);
  }

  List<String> dropsOA = ["-OA-", "MITEK", "Midesk"];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ContactsCubit, ContactsState>(builder: (context, state) {
      if (state.status == StateContact.success) {
        return SingleChildScrollView(
            child: Container(
                padding: const EdgeInsets.all(0.0),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                      decoration: const BoxDecoration(
                          color: kThemeApp,
                          borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(20.0),
                              topRight: Radius.circular(20.0))),
                      height: 50,
                      child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              '\t\t\tGửi ZNS',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            GestureDetector(
                                child: const Padding(
                                    padding: EdgeInsets.only(right: 8.0),
                                    child: Icon(Icons.highlight_remove_rounded,
                                        color: Colors.red)),
                                onTap: () {
                                  cubit.clearFields();
                                  Navigator.pop(context);
                                })
                          ])),
                  Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                                child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  const Padding(
                                      padding: EdgeInsets.only(bottom: 8.0),
                                      child: Text("OA",
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold))),
                                  DropdownButtonHideUnderline(
                                      child: DropdownButton2<FieldsOA>(
                                          buttonDecoration: BoxDecoration(
                                              border: Border.all(width: 0.2),
                                              borderRadius:
                                                  const BorderRadius.all(
                                                      Radius.circular(10.0))),
                                          value: state.fieldOA,
                                          icon: const Icon(
                                              Icons.keyboard_arrow_down),
                                          items: state.listFieldOA.map((items) {
                                            return DropdownMenuItem<FieldsOA>(
                                                value: items,
                                                child: Text(items.title));
                                          }).toList(),
                                          onChanged: (newValue) {
                                            cubit.selectFieldOA(newValue!);
                                            cubit.clearFields();
                                          }))
                                ])),
                            Flexible(
                                child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  const Padding(
                                      padding: EdgeInsets.only(bottom: 8.0),
                                      child: Text("Mẫu tin nhắn",
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold))),
                                  DropdownButtonHideUnderline(
                                      child: DropdownButton2<FieldsZNS>(
                                          icon: const Icon(
                                              Icons.keyboard_arrow_down),
                                          buttonDecoration: BoxDecoration(
                                              border: Border.all(width: 0.2),
                                              borderRadius:
                                                  const BorderRadius.all(
                                                      Radius.circular(10.0))),
                                          dropdownMaxHeight: 200,
                                          isExpanded: true,
                                          items: state.fieldOA.key.map((e) {
                                            return DropdownMenuItem<FieldsZNS>(
                                                value: e, child: Text(e.title));
                                          }).toList(),
                                          hint: const Text('Mẫu tin nhắn'),
                                          value: state.fieldsZNS,
                                          onChanged: (value) {
                                            if (value != null) {
                                              cubit.selectFields(value);
                                            }
                                          }))
                                ]))
                          ])),
                  Container(
                    padding: const EdgeInsets.only(left: 6.0),
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Danh sách params',
                      style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 14),
                    ),
                  ),
                  Container(
                      margin: const EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
                        border: Border.all(width: 0.2),
                        borderRadius:
                            const BorderRadius.all(Radius.circular(10.0)),
                        color: '#F3F3F3'.HexToColor(),
                      ),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14.0, vertical: 8.0),
                            child: Row(children: [
                              Flexible(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                    const Text(
                                      'Người nhận',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(
                                      height: 5.0,
                                    ),
                                    SizedBox(
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.46,
                                        child: TextFormField(
                                            decoration: const InputDecoration(
                                                filled: true,
                                                fillColor: Colors.white,
                                                contentPadding:
                                                    EdgeInsets.only(left: 5.0),
                                                border: OutlineInputBorder(
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                15.0)))),
                                            controller: nameController))
                                  ])),
                              const SizedBox(width: 20.0),
                              Flexible(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                    const Text(
                                      "Số điện thoại",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(
                                      height: 5.0,
                                    ),
                                    SizedBox(
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.46,
                                        child: TextField(
                                            decoration: const InputDecoration(
                                                filled: true,
                                                fillColor: Colors.white,
                                                contentPadding:
                                                    EdgeInsets.only(left: 5.0),
                                                border: OutlineInputBorder(
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                15.0)))),
                                            controller: phoneController))
                                  ]))
                            ])),
                        Wrap(children: [
                          for (var i in state.fields)
                            SizedBox(
                                width: MediaQuery.of(context).size.width * 0.46,
                                child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: TextField(
                                        onChanged: (data) {
                                          // print(
                                          //     'controller ${state.textf.key[i].controllerText.text}');
                                        },
                                        controller: i.controllerText,
                                        decoration: InputDecoration(
                                            filled: true,
                                            fillColor: Colors.white,
                                            contentPadding:
                                                const EdgeInsets.only(
                                                    left: 5.0),
                                            border: const OutlineInputBorder(
                                                borderRadius: BorderRadius.all(
                                                    Radius.circular(15.0))),
                                            label: Text(i.hint)))))
                        ]),
                        const SizedBox(height: 10.0),
                      ])),
                  const SizedBox(height: 20.0),
                  Container(
                    padding: const EdgeInsets.only(left: 6.0),
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Nội dung mẫu',
                      style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 14),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.all(8.0),
                    padding: const EdgeInsets.all(8.0),
                    alignment: Alignment.centerLeft,
                    decoration: BoxDecoration(
                        color: "#F3F3F3".HexToColor(),
                        borderRadius: const BorderRadius.all(
                          Radius.circular(10.0),
                        ),
                        border: Border.all(width: 0.2)),
                    child: const Text("Chọn mẫu tin nhắn"),
                  ),
                  Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                    ElevatedButton(
                        child: Text(translation(context).cancel.toUpperCase()),
                        onPressed: () {
                          cubit.clearFields();
                          Navigator.pop(context);
                        }),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      style: ButtonStyle(
                          backgroundColor:
                              MaterialStateProperty.all(kThemeApp)),
                      child: Text(translation(context).submit.toUpperCase()),
                      onPressed: () {
                        for (var i in state.fields) {
                          print('controller $i');
                        }
                      },
                    ),
                    const SizedBox(width: 10.0)
                  ]),
                  const SizedBox(height: 10.0)
                ])));
      }
      return loadingWidget(title: 'Loading...');
    });
  }
}
