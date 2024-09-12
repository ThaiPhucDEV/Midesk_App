import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:midesk/components/text_customize.dart';

class ScreenFAQ extends StatefulWidget {
  const ScreenFAQ({super.key});

  @override
  State<ScreenFAQ> createState() => _ScreenFAQState();
}

class _ScreenFAQState extends State<ScreenFAQ> {
  List<String> listFAQ = [
    'Quy Mô Công ty',
    'Tiện ích và tính năng',
    'Các khái niệm cơ bản trong Midesk',
    'Đăng nhập và bảo mật',
    'Quy Mô Công ty',
    'Tiện ích và tính năng',
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("FAQ"),
        elevation: 0,
      ),
      body: Container(
        child: Column(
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
            const SizedBox(height: 20),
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
                      children: listFAQ
                          .map((e) => Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                              child: InkWell(
                                  onTap: () {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => const ShowDetailFAQ(),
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
      ),
    );
  }
}

class ShowDetailFAQ extends StatefulWidget {
  const ShowDetailFAQ({super.key});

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
      appBar: AppBar(
        elevation: 0,
        title: const Text('FAQ Detail'),
      ),
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
        child: SingleChildScrollView(
          child: Column(
            children: [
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
                    title: Text(item.title),
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                        child: Row(
                          children: [
                            InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () {
                                  Navigator.pop(context, item.content);
                                },
                                child: Ink(
                                    decoration: BoxDecoration(color: Colors.grey.withOpacity(0.4), borderRadius: BorderRadius.circular(8)),
                                    // decoration: BoxDecoration(color: Colors.grey.shade400, borderRadius: BorderRadius.circular(8)),
                                    child: const Padding(padding: EdgeInsets.all(4), child: Text("+ Use")))),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                item.content,
                                style: const TextStyle(color: Colors.black87),
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                )
            ],
          ),
        ),
      ),
    );
  }
}
