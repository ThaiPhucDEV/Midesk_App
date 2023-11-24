import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../accessories/style/HexColor.dart';
import '../../../../../bloc/contact_bloc/cubit/contact_cubit.dart';

class ItemSMS extends StatefulWidget {
  ItemSMS({super.key});

  @override
  State<ItemSMS> createState() => _ItemSMSState();
}

var ds = ['Gửi thông báo nợ đến hạng', 'Tin nhắn chúc mừng sinh nhật '];
final personReceiverController = TextEditingController();
final phoneNumberController = TextEditingController();
final contentController = TextEditingController();
late ContactsCubit cubit;

class _ItemSMSState extends State<ItemSMS> {
  @override
  void initState() {
    cubit = BlocProvider.of<ContactsCubit>(context);
    cubit.initDataTextField(phoneNumberController, personReceiverController);
    // TODO: implement initState
    super.initState();
  }

  clearTextFiled() {
    phoneNumberController.text = '';
    personReceiverController.text = '';
    contentController.clear();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ContactsCubit, ContactsState>(
      builder: (context, state) {
        // phoneNumberController.text = state.phoneNumber;
        // personReceiverController.text = state.contact.fullname;
        return SizedBox(
            height: MediaQuery.of(context).size.height * 0.68,
            child: SingleChildScrollView(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                              '\t\t\tGửi SMS',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            GestureDetector(
                                child: const Padding(
                                    padding: EdgeInsets.only(right: 8.0),
                                    child: Icon(Icons.highlight_remove_rounded,
                                        color: Colors.red)),
                                onTap: () {
                                  Navigator.pop(context);
                                })
                          ])),
                  Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(children: [
                        Row(
                            // crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 10.0),
                                      child: Text(
                                        'Branch Name',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    SizedBox(
                                        child: DropdownButtonHideUnderline(
                                            child: SizedBox(
                                      width: MediaQuery.of(context).size.width *
                                          0.45,
                                      child: DropdownButtonHideUnderline(
                                          child: DropdownButton2(
                                              isExpanded: true,
                                              hint: const Text("branch name"),
                                              buttonDecoration: BoxDecoration(
                                                  border:
                                                      Border.all(width: 0.2),
                                                  borderRadius:
                                                      BorderRadius.all(
                                                          Radius.circular(
                                                              5.0))),
                                              items: ds
                                                  .map((e) => DropdownMenuItem(
                                                        child: Text(e),
                                                        value: e,
                                                      ))
                                                  .toList(),
                                              onChanged: (value) {})),
                                    )))
                                  ]),
                              Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 10.0),
                                      child: Text(
                                        'Phân loại',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    SizedBox(
                                      width: MediaQuery.of(context).size.width *
                                          0.45,
                                      child: DropdownButtonHideUnderline(
                                          child: DropdownButton2(
                                              isExpanded: true,
                                              hint: const Text("CSKH"),
                                              buttonDecoration: BoxDecoration(
                                                  border:
                                                      Border.all(width: 0.2),
                                                  borderRadius:
                                                      BorderRadius.all(
                                                          Radius.circular(
                                                              5.0))),
                                              items: ds
                                                  .map((e) => DropdownMenuItem(
                                                        child: Text(e),
                                                        value: e,
                                                      ))
                                                  .toList(),
                                              onChanged: (value) {})),
                                    )
                                  ]),
                            ]),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Padding(
                                    padding:
                                        EdgeInsets.symmetric(vertical: 10.0),
                                    child: Text(
                                      'Người nhận',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  SizedBox(
                                    width: MediaQuery.of(context).size.width *
                                        0.45,
                                    child: TextFormField(
                                      onChanged: (value) {},
                                      controller: personReceiverController,
                                      decoration: InputDecoration(
                                          contentPadding:
                                              EdgeInsets.only(left: 6.0),
                                          border: OutlineInputBorder(
                                            borderSide: BorderSide(width: 1.0),
                                            borderRadius:
                                                BorderRadius.circular(10.0),
                                          )),
                                    ),
                                  )
                                ]),
                            Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Padding(
                                    padding:
                                        EdgeInsets.symmetric(vertical: 10.0),
                                    child: Text(
                                      'Số điện thoại',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  SizedBox(
                                    width: MediaQuery.of(context).size.width *
                                        0.45,
                                    child: TextFormField(
                                      controller: phoneNumberController,
                                      keyboardType: TextInputType.phone,
                                      decoration: InputDecoration(
                                          contentPadding:
                                              EdgeInsets.only(left: 6.0),
                                          border: OutlineInputBorder(
                                            borderSide: BorderSide(width: 1.0),
                                            borderRadius:
                                                BorderRadius.circular(10.0),
                                          )),
                                    ),
                                  )
                                ]),
                          ],
                        ),
                        Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 10.0),
                                child: Text(
                                  "Nội dung",
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              TextFormField(
                                controller: contentController,
                                maxLines: 2,
                                decoration: InputDecoration(
                                  hintText: "Nhập nội dung",
                                  border: OutlineInputBorder(
                                    borderSide: BorderSide(width: 1.0),
                                    borderRadius: BorderRadius.circular(10.0),
                                  ),
                                ),
                              )
                            ]),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Padding(
                                    padding:
                                        EdgeInsets.symmetric(vertical: 10.0),
                                    child: Text(
                                      'Tin nhắn mẫu',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  DropdownButtonHideUnderline(
                                      child: DropdownButton2(
                                          hint: const Text("-Chọn-"),
                                          buttonDecoration: BoxDecoration(
                                              border: Border.all(width: 0.2),
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(5.0))),
                                          items: ds
                                              .map((e) => DropdownMenuItem(
                                                    child: Text(e),
                                                    value: e,
                                                  ))
                                              .toList(),
                                          onChanged: (value) {}))
                                ]),
                          ],
                        ),
                        const SizedBox(height: 10.0),
                        Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              ElevatedButton(
                                onPressed: () {
                                  clearTextFiled();
                                  Navigator.of(context).pop();
                                },
                                child: const Text('Cancel'),
                              ),
                              const SizedBox(
                                width: 10.0,
                              ),
                              ElevatedButton(
                                onPressed: () {},
                                style: ButtonStyle(
                                    backgroundColor:
                                        MaterialStateProperty.all(kThemeApp)),
                                child: const Text('OK'),
                              )
                            ])
                      ]))
                ])));
      },
    );
  }
}
