import 'dart:developer';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';

import '../../../../../utils/accessories/style/HexColor.dart';
import '../../../../../utils/components/text_customize.dart';

class ScreenFAQ extends StatefulWidget {
  const ScreenFAQ({super.key});

  @override
  State<ScreenFAQ> createState() => _ScreenFAQState();
}

List<String> listFAQData = [
  'Quy Mô Công ty',
  'Tiện ích và tính năng',
  'Các khái niệm cơ bản trong Midesk',
  'Đăng nhập và bảo mật',
];

class _ScreenFAQState extends State<ScreenFAQ> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("FAQ"),
        elevation: 0,
      ),
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            child: TextFormField(
              decoration: InputDecoration(
                  prefixIcon: InkWell(child: const Icon(Icons.search), onTap: () {}),
                  isDense: true,
                  hintText: "Tìm kiếm chủ đề",
                  hintStyle: const TextStyle(fontSize: 13),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
            ),
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: SizedBox(
                      width: double.infinity,
                      child: Text(
                        'Danh sách chủ đề :',
                        style: TextStyleCustom.dynamicBoldTextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                      )),
                ),
                Expanded(
                  child: ListView(
                    children: listFAQData
                        .map((e) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                            child: InkWell(
                                onTap: () {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => ShowDetailFAQ(title: e),
                                      )).then((value) {
                                    //if value true-> data selected-> pop screen
                                    if (value == null) return;
                                    if (value != null && value.isNotEmpty) {
                                      Navigator.pop(context, value);
                                    }
                                  });
                                },
                                child: Card(
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                    child: Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
                                        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                          Expanded(
                                              child: Row(children: [
                                            const SizedBox(width: 8),
                                            const Badge(backgroundColor: Colors.black),
                                            const SizedBox(width: 10),
                                            Expanded(child: Text(e))
                                          ])),
                                          const Icon(Icons.arrow_forward_ios_rounded)
                                        ]))))))
                        .toList(),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}

class ShowDetailFAQ extends StatefulWidget {
  ShowDetailFAQ({super.key, this.title = ''});
  String title = '';
  @override
  State<ShowDetailFAQ> createState() => _ShowDetailFAQState();
}

class ObFAQ {
  String title = '';
  String content = '';

//<editor-fold desc="Data Methods">
  ObFAQ({required this.title, required this.content});

  @override
  String toString() {
    return 'ObFAQ{' + ' title: $title,' + ' content: $content,' + '}';
  }

  factory ObFAQ.fromMap(Map<String, dynamic> map) {
    return ObFAQ(
      title: map['title'] as String,
      content: map['content'] as String,
    );
  }
//</editor-fold>
}

var dataFAQ = {
  "data": [
    {
      "title": "Midesk phù hợp với quy mô công ty như thế nào?",
      "content":
          "MiDesk™ phù hợp với mọi quy mô doanh nghiệp, không giới hạn ngành nghề. Bạn chỉ cần cung cấp số lượng người dùng và nhu cầu cần sử dụng chúng tôi sẽ hỗ trợ"
    },
    {"title": "Công ty Start up thì có sử dụng được không?", "content": "Công ty Start up thì có sử dụng được không?, không giới hạn ngành nghề "},
    {
      "title": "Quy mô công ty như thế nào?",
      "content": "Doanh nghiệp tôi chỉ bán hàng qua Website và Facebook, liệu có cần sử dụng hệ thống chăm sóc khách hàng MiDesk?"
    },
  ]
};

class _ShowDetailFAQState extends State<ShowDetailFAQ> {
  List<ObFAQ> listFAQ = [];
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    listFAQ = (dataFAQ['data'] as List).map((e) => ObFAQ.fromMap(e)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(elevation: 0, title: const Text('FAQ Detail'), actions: [
          IconButton(
              onPressed: () => showDialog(context: context, builder: (context) => Center(child: buildDialogFAQ())),
              icon: const Icon(Icons.add_circle_outline, color: Colors.white))
        ]),
        body: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
            child: SingleChildScrollView(
                child: Column(children: [
              const SizedBox(height: 20),
              for (var item in listFAQ)
                Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ExpansionTile(
                        collapsedBackgroundColor: Colors.grey.shade100,
                        textColor: Colors.blue,
                        trailing: const Icon(Icons.arrow_drop_down_sharp, color: Colors.black),
                        collapsedShape: const RoundedRectangleBorder(
                            side: BorderSide(width: 1 / 2, color: Colors.grey), borderRadius: BorderRadius.all(Radius.circular(20))),
                        shape: const RoundedRectangleBorder(
                            side: BorderSide(width: 1 / 2, color: Colors.grey), borderRadius: BorderRadius.all(Radius.circular(20))),
                        title: Text(item.title, style: const TextStyle(fontSize: 14.0)),
                        children: [
                          Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                              child: Row(children: [
                                Material(
                                  child: InkWell(
                                      borderRadius: BorderRadius.circular(8),
                                      onTap: () => Navigator.pop(context, item.content),
                                      child: Ink(
                                          decoration: BoxDecoration(color: Colors.grey.withOpacity(0.4), borderRadius: BorderRadius.circular(8)),
                                          child: const Padding(padding: EdgeInsets.all(4), child: Text("+ Use")))),
                                ),
                                const SizedBox(width: 10),
                                Expanded(child: Text(item.content, style: const TextStyle(color: Colors.black87, fontSize: 12)))
                              ]))
                        ]))
            ]))));
  }

  List<String> items = ['dang nhap1', 'dang nhap2'];
  String? selectDM;
  bool selectInternal = false;
  InputDecoration decoration(String hint) {
    return InputDecoration(
        // prefixIcon: InkWell(child: const Icon(Icons.search), onTap: () {}),
        isDense: true,
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.grey, width: 0.5)));
  }

  Widget buildDialogFAQ() {
    var size = MediaQuery.of(context).size.width;
    return Container(
      alignment: Alignment.center,
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
        child: StatefulBuilder(
          builder: (context, setState) => Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(widget.title, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16), textAlign: TextAlign.center),
                const Divider(color: Colors.black54),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        buildColumn(
                          'Danh mục:',
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButton2(
                                  underline: SizedBox(),
                                  // itemPadding: EdgeInsets.only(left: 10),
                                  buttonStyleData: ButtonStyleData(
                                    padding: EdgeInsets.only(left: 10),
                                    width: double.infinity,
                                    decoration:
                                        BoxDecoration(border: Border.all(width: 0.5, color: Colors.grey), borderRadius: BorderRadius.circular(12)),
                                  ),
                                  dropdownStyleData: DropdownStyleData(
                                    decoration:
                                        BoxDecoration(border: Border.all(width: 0.5, color: Colors.grey), borderRadius: BorderRadius.circular(12)),
                                  ),
                                  iconStyleData: IconStyleData(icon: const Icon(Icons.keyboard_arrow_down)),
                                  // buttonPadding: EdgeInsets.only(left: 10),
                                  // buttonWidth: double.infinity,
                                  value: selectDM ?? listFAQData.first,
                                  // icon: const Icon(Icons.keyboard_arrow_down),
                                  items: listFAQData.map((String items) {
                                    return DropdownMenuItem(
                                        value: items,
                                        child: Container(
                                          width: size * 0.55,
                                          padding: const EdgeInsets.all(0),
                                          child: Text(items, style: const TextStyle(fontSize: 12), maxLines: 3),
                                        ));
                                  }).toList(),
                                  onChanged: (String? newValue) {
                                    setState(() {
                                      selectDM = newValue!;
                                    });
                                  },
                                  //   buttonDecoration:
                                  //       BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(width: 0.5, color: Colors.grey)),
                                  // ),
                                ),
                              )
                            ],
                          ),
                        ),
                        buildColumn(
                            'Câu hỏi :',
                            TextFormField(
                              style: const TextStyle(fontSize: 12.0, color: Colors.black),
                              decoration: decoration('Nhập câu hỏi'),
                              minLines: 1,
                              maxLines: 3,
                            )),
                        buildColumn(
                            'Câu trả lời :',
                            TextFormField(
                                style: const TextStyle(fontSize: 12.0, color: Colors.black),
                                decoration: decoration('Nhập câu trả lời'),
                                minLines: 1,
                                maxLines: 3)),
                        Row(
                          children: [
                            Checkbox(
                                value: selectInternal,
                                onChanged: (value) {
                                  setState(() {
                                    selectInternal = value!;
                                  });
                                }),
                            Text("Nội bộ")
                          ],
                        ),
                        TextButton(
                          onPressed: () {},
                          style: TextButton.styleFrom(
                              backgroundColor: kThemeApp, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: Text("SUBMIT", style: TextStyle(color: kWhiteColor)),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Column buildColumn(String title, Widget widget) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 15),
          child: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        ),
        widget
      ],
    );
  }
}
