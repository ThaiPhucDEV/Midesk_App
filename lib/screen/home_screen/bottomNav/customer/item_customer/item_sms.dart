import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../accessories/style/HexColor.dart';
import '../../../../../bloc/contact_bloc/cubit/contact_cubit.dart';
import '../../../../../lang/l10n/language_constant.dart';
import '../../../../../model/home/contacts/contact.dart';

class ItemSMS extends StatefulWidget {
  ItemSMS({super.key});

  @override
  State<ItemSMS> createState() => _ItemSMSState();
}

class SMS {
  final String title;
  final String content;

  SMS({this.title = '', this.content = ''});
  const SMS.empty({this.title = '', this.content = ''});

  factory SMS.fromJson(Map<String, dynamic> json) {
    return SMS(title: json['title'], content: json['content']);
  }

  @override
  String toString() => 'SMS(title: $title, content: $content)';
}

String ss = 'Gửi thông báo nợ đến hạng';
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

  String itemKind = '';
  void clearTextFiled() {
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
    return WillPopScope(
      onWillPop: () async {
        clearTextFiled();
        return false;
      },
      child: BlocBuilder<ContactsCubit, ContactsState>(
        builder: (context, state) {
          // phoneNumberController.text = state.phoneNumber;
          // personReceiverController.text = state.contact.fullname;
          return Container(
              //  height: MediaQuery.of(context).size.height * 0.68,
              padding: const EdgeInsets.only(bottom: 14.0),
              child: SingleChildScrollView(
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
                              '${translation(context).send} SMS',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            GestureDetector(
                                child: const Padding(
                                    padding: EdgeInsets.only(right: 8.0),
                                    child: Icon(Icons.highlight_remove_rounded,
                                        color: Colors.red)),
                                onTap: () {
                                  contentController.text = '';
                                  Navigator.pop(context);
                                })
                          ])),
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(children: [
                                Row(
                                    // crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 10.0),
                                              child: Text(
                                                translation(context).branchName,
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                            ),
                                            SizedBox(
                                                child:
                                                    DropdownButtonHideUnderline(
                                                        child: SizedBox(
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.45,
                                              child:
                                                  DropdownButtonHideUnderline(
                                                      child: DropdownButton2<
                                                              BranchSMS>(
                                                          dropdownDecoration:
                                                              const BoxDecoration(
                                                                  borderRadius: BorderRadius.all(
                                                                      Radius.circular(
                                                                          10.0))),
                                                          isExpanded: true,
                                                          value: state.branch,
                                                          hint: Text(
                                                              translation(context)
                                                                  .branchName),
                                                          buttonDecoration: BoxDecoration(
                                                              border: Border.all(
                                                                  width: 0.2),
                                                              borderRadius:
                                                                  const BorderRadius.all(
                                                                      Radius.circular(
                                                                          5.0))),
                                                          items: (state.branchSMS)
                                                              .map((e) => DropdownMenuItem<BranchSMS>(
                                                                    value: e,
                                                                    child: Text(
                                                                        e.branchName),
                                                                  ))
                                                              .toList(),
                                                          onChanged: (value) {
                                                            cubit.selectBranch(
                                                                value!);
                                                          })),
                                            )))
                                          ]),
                                      Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 10.0),
                                              child: Text(
                                                translation(context).category,
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                            ),
                                            SizedBox(
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.45,
                                              child:
                                                  DropdownButtonHideUnderline(
                                                      child: DropdownButton2<
                                                              TypeSend>(
                                                          dropdownDecoration:
                                                              const BoxDecoration(
                                                                  borderRadius: BorderRadius.all(
                                                                      Radius.circular(
                                                                          10.0))),
                                                          isExpanded: true,
                                                          value: state.typeSend,
                                                           
                                                          buttonDecoration: BoxDecoration(
                                                              border: Border.all(
                                                                  width: 0.2),
                                                              borderRadius:
                                                                  const BorderRadius.all(
                                                                      Radius.circular(
                                                                          5.0))),
                                                          items: (state.mainSms
                                                                  .typeSends)
                                                              .map((e) =>
                                                                  DropdownMenuItem<TypeSend>(
                                                                    value: e,
                                                                    child: Text(
                                                                        e.name),
                                                                  ))
                                                              .toList(),
                                                          onChanged: (value) {
                                                            cubit.selectTypeSend(value!);
                                                            // setState(() {
                                                            //   // itemKind = value!;
                                                            // });
                                                          })),
                                            )
                                          ]),
                                    ]),
                                Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 10.0),
                                              child: Text(
                                                translation(context).category,
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                            ),
                                            SizedBox(
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.45,
                                              child: TextFormField(
                                                onChanged: (value) {},
                                                controller:
                                                    personReceiverController,
                                                decoration: InputDecoration(
                                                    contentPadding:
                                                        const EdgeInsets.only(
                                                            left: 6.0),
                                                    border: OutlineInputBorder(
                                                      borderSide:
                                                          const BorderSide(
                                                              width: 1.0),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10.0),
                                                    )),
                                              ),
                                            )
                                          ]),
                                      Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 10.0),
                                              child: Text(
                                                translation(context).phone,
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                            ),
                                            SizedBox(
                                                width: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.45,
                                                child: TextFormField(
                                                    controller:
                                                        phoneNumberController,
                                                    keyboardType:
                                                        TextInputType.phone,
                                                    decoration: InputDecoration(
                                                        contentPadding:
                                                            const EdgeInsets
                                                                    .only(
                                                                left: 6.0),
                                                        border: OutlineInputBorder(
                                                            borderSide:
                                                                const BorderSide(
                                                                    width: 1.0),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10.0)))))
                                          ])
                                    ]),
                                Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 10.0),
                                        child: Text(
                                          translation(context).content,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      TextFormField(
                                          controller: contentController,
                                          maxLines: 2,
                                          decoration: InputDecoration(
                                              hintText:
                                                  translation(context).content,
                                              border: OutlineInputBorder(
                                                  borderSide: const BorderSide(
                                                      width: 1.0),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10.0))))
                                    ]),
                                Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      SizedBox(
                                          width: 200.0,
                                          child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Container(
                                                    padding: const EdgeInsets
                                                            .symmetric(
                                                        vertical: 10.0),
                                                    child: Text(
                                                        translation(context)
                                                            .sampleMess,
                                                        style: const TextStyle(
                                                            fontWeight:
                                                                FontWeight
                                                                    .bold))),
                                                DropdownButtonHideUnderline(
                                                    child: DropdownButton2<SMS>(
                                                        dropdownDecoration:
                                                            const BoxDecoration(
                                                                borderRadius: BorderRadius.all(
                                                                    Radius.circular(
                                                                        10.0))),
                                                        offset: const Offset(
                                                            0.0, 150),
                                                        dropdownMaxHeight: 200,
                                                        itemHeight: 60.0,
                                                        scrollbarAlwaysShow:
                                                            true,
                                                        buttonPadding:
                                                            const EdgeInsets.only(
                                                                left: 8.0),
                                                        isExpanded: true,
                                                        dropdownWidth: 200.0,
                                                        hint: Text(
                                                            translation(context)
                                                                .choose),
                                                        value: state.sms,
                                                        buttonDecoration: BoxDecoration(
                                                            border: Border.all(
                                                                width: 0.2),
                                                            borderRadius:
                                                                const BorderRadius.all(
                                                                    Radius.circular(5.0))),
                                                        items: (state.datas).map((e) => DropdownMenuItem<SMS>(value: e, child: Text(e.title))).toList(),
                                                        onChanged: (value) {
                                                          cubit.changeSms(
                                                              value!);
                                                          contentController
                                                                  .text =
                                                              value.content;
                                                        }))
                                              ]))
                                    ]),
                                const SizedBox(height: 10.0),
                                Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      ElevatedButton(
                                        onPressed: () {
                                          clearTextFiled();
                                          Navigator.of(context).pop();
                                        },
                                        child:
                                            Text(translation(context).cancel),
                                      ),
                                      const SizedBox(
                                        width: 10.0,
                                      ),
                                      ElevatedButton(
                                        onPressed:(contentController.text!="")? () { 
                                          cubit.sendSMS(contentController.text); 
                                          Navigator.of(context).pop();
                                        }: () {},
                                        style: ButtonStyle(
                                            backgroundColor:
                                                MaterialStateProperty.all(
                                                    kThemeApp)),
                                        child:
                                            Text(translation(context).submit)
                                      )
                                    ])
                              ]))
                        ])
                  )
                ]
              )));
        }
      )
    );
  }
}
