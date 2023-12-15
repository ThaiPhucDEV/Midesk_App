import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/contact_bloc/cubit/contact_cubit.dart';
import 'package:midesk/components/text_customize.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/screen/home_screen/bottomNav/customer/item_customer/item_sms.dart';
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
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  @override
  void initState() {
    super.initState();
    cubit = BlocProvider.of<ContactsCubit>(context);

    cubit.initDataTextField(phoneController, nameController);
  }

  double size = 0.0;
  @override
  Widget build(BuildContext context) {
    MediaQuery.of(context).size.width > 380 == true ? size = 0.43 : 0.35;
    print('size ${MediaQuery.of(context).size.width}'
        'devicePixelRatio '
        '${MediaQuery.of(context).devicePixelRatio}');
    return BlocBuilder<ContactsCubit, ContactsState>(builder: (context, state) {
      if (state.status == StateContact.success) {
        return SingleChildScrollView(
            child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                padding: const EdgeInsets.only(left: 8.0),
                decoration: const BoxDecoration(
                    color: kThemeApp,
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20.0),
                        topRight: Radius.circular(20.0))),
                height: 50,
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${translation(context).send} ZNS',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      InkWell(
                          child: const Padding(
                              padding: EdgeInsets.only(right: 8.0),
                              child: Icon(Icons.highlight_remove_rounded,
                                  color: Colors.black45)),
                          onTap: () {
                            cubit.clearFields();

                            Navigator.pop(context);
                          })
                    ])),
            Container(
                padding: const EdgeInsets.all(10.0),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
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
                                  Padding(
                                      padding: EdgeInsets.only(bottom: 8.0),
                                      child: RichText(
                                        text: const TextSpan(children: [
                                          TextSpan(
                                              text: "OA",
                                              style: TextStyle(
                                                  color: kBlackColor,
                                                  fontWeight: FontWeight.bold)),
                                          TextSpan(
                                              text: "*",
                                              style: TextStyle(
                                                  color: kRedColor,
                                                  fontWeight: FontWeight.bold))
                                        ]),
                                      )),
                                  DropdownButtonHideUnderline(
                                      child: DropdownButton2<FieldsOA>(
                                          dropdownDecoration:
                                              const BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.all(
                                                          Radius.circular(
                                                              10.0))),
                                          buttonDecoration: BoxDecoration(
                                              border: Border.all(width: 0.2),
                                              borderRadius:
                                                  const BorderRadius.all(
                                                      Radius.circular(10.0))),
                                          value: state.fieldOA,
                                          itemHeight: 60.0,
                                          icon: const Icon(
                                              Icons.keyboard_arrow_down),
                                          items: state.listFieldOA.map((items) {
                                            return DropdownMenuItem<FieldsOA>(
                                                value: items,
                                                child: Text(
                                                  items.title,
                                                  style:
                                                      TextStyle(fontSize: 12),
                                                ));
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
                                  Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 8.0),
                                      child: RichText(
                                        text: TextSpan(children: [
                                          TextSpan(
                                              text: translation(context)
                                                  .templateMess,
                                              style: const TextStyle(
                                                  color: kBlackColor,
                                                  fontWeight: FontWeight.bold)),
                                          const TextSpan(
                                              text: "*",
                                              style: TextStyle(
                                                  color: kRedColor,
                                                  fontWeight: FontWeight.bold))
                                        ]),
                                      )),
                                  DropdownButtonHideUnderline(
                                      child: DropdownButton2<FieldsZNS>(
                                          scrollbarAlwaysShow: true,
                                          icon: const Icon(
                                              Icons.keyboard_arrow_down),
                                          dropdownDecoration:
                                              const BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.all(
                                                          Radius.circular(
                                                              10.0))),
                                          buttonDecoration: BoxDecoration(
                                              border: Border.all(width: 0.2),
                                              borderRadius:
                                                  const BorderRadius.all(
                                                      Radius.circular(10.0))),
                                          dropdownMaxHeight: 200,
                                          // itemPadding: EdgeInsets.all(18.0),
                                          itemHeight: 60.0,
                                          isExpanded: true,
                                          items: state.fieldOA.key.map((e) {
                                            return DropdownMenuItem<FieldsZNS>(
                                                value: e,
                                                child: Text(
                                                  e.title,
                                                  overflow: TextOverflow.clip,
                                                  style:
                                                      TextStyle(fontSize: 12),
                                                ));
                                          }).toList(),
                                          hint: Text(translation(context)
                                              .templateMess),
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
                      translation(context).params,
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
                                    Text(
                                      translation(context).receiver,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(
                                      height: 5.0,
                                    ),
                                    SizedBox(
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
                                    Text(
                                      translation(context).phone,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(
                                      height: 5.0,
                                    ),
                                    SizedBox(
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
                        Form(
                            key: _formKey,
                            child: Wrap(children: [
                              for (var i in state.fields)
                                SizedBox(
                                    width: MediaQuery.of(context).size.width *
                                        size,
                                    child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: TextFormField(
                                            validator: (value) {
                                              if (value!.isEmpty) {
                                                return 'Hãy nhập dữ liệu,\nhoặc nhập "-" để bỏ qua';
                                              }
                                            },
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
                                                border:
                                                    const OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius.all(
                                                                Radius.circular(
                                                                    15.0))),
                                                label: Text(i.hint)))))
                            ])),
                        const SizedBox(height: 10.0)
                      ])),
                  const SizedBox(height: 20.0),
                  Container(
                    padding: const EdgeInsets.only(left: 6.0),
                    alignment: Alignment.centerLeft,
                    child: Text(
                      translation(context).sampleContentZNS,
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
                      child: Text(
                          state.content == ""
                              ? translation(context).pleaseSelectMessage
                              : state.content,
                          style: TextStyle(
                              fontStyle: state.content == ""
                                  ? FontStyle.italic
                                  : FontStyle.normal))),
                  const SizedBox(height: 8.0),
                  Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                    ElevatedButton(
                        child: Text(translation(context).cancel),
                        onPressed: () {
                          cubit.clearFields();
                          Navigator.pop(context);
                        }),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      style: ButtonStyle(
                          backgroundColor:
                              MaterialStateProperty.all(kThemeApp)),
                      child: Text(translation(context).send),
                      onPressed: () {
                        if (_formKey.currentState!.validate()
                            // &&
                            // state.isSend == true
                            ) {
                          List<String> data = [];
                          for (var i in state.fields) {
                            data.add(i.controllerText.text);
                          }
                          cubit.sendZNS(
                              fields: data,
                              idContact: state.contact.id.toString(),
                              name: nameController.text,
                              oaId: state.fieldOA.oaId,
                              phone: phoneController.text,
                              templateId: state.templateId);
                          Navigator.pop(context);
                        }
                      },
                    ),
                    const SizedBox(width: 10.0)
                  ]),
                  const SizedBox(height: 10.0)
                ])),
          ],
        ));
      }
      return loadingWidget(title: 'Loading...');
    });
  }
}
