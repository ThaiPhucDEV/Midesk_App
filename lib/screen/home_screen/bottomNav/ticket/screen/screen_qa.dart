import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:midesk/utils/components/snackCustom.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';

import '../../../../../utils/components/text_customize.dart';

class ScreenQA extends StatefulWidget {
  ScreenQA({super.key, this.scored = false});
  bool scored;
  @override
  State<ScreenQA> createState() => _ScreenQAState();
}

// class Question {
//   List<QuestionEntity> data = const [];
//   Question({this.data = const []});
//   factory Question.fromJson(Map<String, dynamic> json) {
//     return Question(data: (json['data'] as List).map((e) => QuestionEntity.fromJson(json['question'])).toList());
//   }
// }
class Question {
  String title = '';
  QuestionEntity question;

  Question({this.title = '', QuestionEntity? question2}) : question = question2 ?? QuestionEntity.empty();
  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(title: json['title'], question2: json['question'] != null ? QuestionEntity.fromJson(json['question']) : QuestionEntity.empty());
  }
}

class QuestionEntity {
  String titleQuestion;
  String title;
  List<Point> answers;

  @override
  String toString() {
    return 'QuestionEntity{titleQuestion: $titleQuestion, title: $title, answers: $answers,  }';
  }

  QuestionEntity.empty({this.title = '', this.titleQuestion = '', this.answers = const []});

  QuestionEntity({this.title = '', this.titleQuestion = '', this.answers = const []});
  factory QuestionEntity.fromJson(Map<String, dynamic> json) {
    return QuestionEntity(
        title: json['title'] ?? "", answers: (json['answer'] as List).map((e) => Point.fromJson(e)).toList(), titleQuestion: json['title_question']);
  }

  QuestionEntity copyWith({
    String? titleQuestion,
    String? title,
    List<Point>? answers,
    String? point,
  }) {
    return QuestionEntity(
      titleQuestion: titleQuestion ?? this.titleQuestion,
      title: title ?? this.title,
      answers: answers ?? this.answers,
    );
  }
}

class Point {
  String id = '';

  @override
  String toString() {
    return 'Point{id: $id, result: $result}';
  }

  String result = '';
  Point({this.id = '', this.result = ''});
  factory Point.fromJson(Map<String, dynamic> json) {
    return Point(id: json['id'], result: json['result']);
  }
}

var dataFake = {
  "data": [
    {
      "title": "Cham soc khach hang12",
      "question": {
        "title_question": "khach hang co vui tinh khong?",
        "answer": [
          {"id": "1", "result": "Dat"},
          {"id": "2", "result": "Khong dat"},
        ]
      }
    },
    {
      "title": "Cham soc khach hang12",
      "question": {
        "title_question": "khach hang co vui tinh khong?",
        "answer": [
          {"id": "1", "result": "Dat"},
          {"id": "2", "result": "Khong dat"},
          {"id": "3", "result": "Dat"},
        ]
      }
    },
  ]
};
var dataScoredFake = {
  "data": [
    {"id": "1", "title": "khach hang co vui ve khong1", "answer": "khong dat1"},
    {"id": "2", "title": "khach hang co vui ve khong2", "answer": "khong dat2"},
    {"id": "3", "title": "khach hang co vui ve khong3", "answer": "khong dat3"},
    {"id": "4", "title": "khach hang co vui ve khong4", "answer": "khong dat4"},
  ]
};

class _ScreenQAState extends State<ScreenQA> {
  List<Question> dataMockup = [];
  List<QuestionScored> dataScoredMockup = [];
  // String? selectedOption;
  List<String> options = ["Đạt", "Không đạt", "Phân vân"];

  int currentIndex = 0;
  final pageController = PageController(initialPage: 0);

  Point? select;
  void handleButtonNext() {
    log('select $select');
    if (currentIndex >= dataMockup.length) return;
    if (select == null) {
      MySnackBar.showSnackBar(context, title: 'Vui lòng chọn câu trả lời!', color: kredAccent);
      return;
    }
    setState(() {
      currentIndex = currentIndex + 1;
      select = null;
    });
    pageController.nextPage(duration: Duration(milliseconds: 500), curve: Curves.easeOut);
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    dataMockup = (dataFake['data'] as List).map((e) => Question.fromJson(e)).toList();
    dataScoredMockup = (dataScoredFake['data'] as List).map((e) => QuestionScored.fromMap(e)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: const Text("Chấm điểm QA"),
      ),
      body: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              widget.scored == true
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Câu trả lời trước đó:',
                            style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                          ),
                          Container(
                            margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            padding: EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(width: 0.5, color: Colors.grey)),
                            child: SizedBox(
                              width: double.infinity,
                              height: 250,
                              child: Scrollbar(
                                child: ListView(
                                  children: [
                                    for (int item = 0; item < dataScoredMockup.length; item++)
                                      buildItemQuestionScored(dataScoredMockup[item], item + 1)
                                  ],
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                            Text(
                              "Question $currentIndex of ${dataMockup.length}",
                              style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                            )
                          ]),
                        ),
                        Container(
                          constraints: BoxConstraints(maxHeight: 320, minHeight: 200, minWidth: double.infinity, maxWidth: double.infinity),
                          child: PageView(
                            physics: NeverScrollableScrollPhysics(),
                            controller: pageController,
                            scrollDirection: Axis.horizontal,
                            children: [
                              for (var item = 0; item < dataMockup.length; item++) buildQuiz(dataMockup[item].question, dataMockup[item].title, item)
                            ],
                          ),
                        ),
                        if (currentIndex != dataMockup.length)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 20.0),
                                child: TextButton(
                                    onPressed: () {
                                      handleButtonNext();
                                    },
                                    style: TextButton.styleFrom(
                                        shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12), side: const BorderSide(width: 0.5, color: Colors.grey))),
                                    child: const Padding(padding: EdgeInsets.symmetric(horizontal: 18.0), child: Text("Next"))),
                              ),
                            ],
                          )
                      ],
                    ),
              Divider(),
              if (currentIndex == dataMockup.length || widget.scored)
                Column(
                  children: [
                    buildTextField(title: "Nội dung,nhận xét chung"),
                    buildTextField(title: "Đề nghị của giám sát"),
                    buildTextField(title: "Ghi chú"),
                    if (currentIndex != dataMockup.length)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Row(
                          children: [
                            Padding(
                              padding: EdgeInsets.only(left: 20.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Kết quả QA:", style: TextStyleCustom.dynamicBoldTextStyle(fontWeight: FontWeight.w500, fontSize: 15)),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    child: Row(children: [Container(width: 100, child: Text("- Xếp loại:")), Text("Tốt")]),
                                  ),
                                  Row(children: [Container(width: 100, child: Text("- Tổng điểm:")), Text("10")]),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    widget.scored
                        ? buildButton("Chấm điểm lại", kThemeApp, onTap: () {})
                        : buildButton("Chấm điểm", kThemeApp, onTap: () {
                            Future.delayed(const Duration(seconds: 1), () {
                              Navigator.pop(context);
                            });
                          }),
                    buildTextField(title: "Khiếu nại"),
                    buildButton("Khiếu nại", Colors.orangeAccent, onTap: () {})
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  SizedBox buildButton(String title, Color color, {Function? onTap}) {
    return SizedBox(
        width: 150,
        child: TextButton(
            style: TextButton.styleFrom(backgroundColor: color, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
            onPressed: () {
              onTap!();
            },
            child: Text(
              title.toUpperCase(),
              style: TextStyle(color: kWhiteColor),
            )));
  }

  buildQuiz(QuestionEntity item, String title, int index) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          const SizedBox(height: 10),
          Container(
              constraints: const BoxConstraints(maxHeight: 150, minHeight: 80, maxWidth: double.infinity, minWidth: double.infinity),
              padding: const EdgeInsets.all(5),
              decoration:
                  BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(width: 0.5, color: Colors.grey), color: Colors.white),
              child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 10),
                  child: Text(
                    item.titleQuestion,
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ))),
          Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                "Trả lời:",
                style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              )),
          for (var e in item.answers)
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              // margin: const EdgeInsets.only(bottom: 10),
              child: RadioListTile<Point>(
                  dense: true,
                  activeColor: Colors.green,
                  visualDensity: VisualDensity.comfortable,
                  value: e,
                  title: Text(e.result),
                  groupValue: select,
                  onChanged: (data) {
                    setState(() {
                      select = data!;
                      // Cập nhật đáp án
                    });
                  }),
            )
        ],
      ),
    );
  }

  buildTextField({String title = ''}) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 10),
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox.square(dimension: 10),
          TextFormField(
            maxLines: 3,
            minLines: 1,
            decoration: InputDecoration(
                isDense: true,
                hintText: "Nhập ${title.toLowerCase()}",
                hintStyle: TextStyle(fontSize: 13),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
          )
        ],
      ),
    );
  }

  buildItemQuestionScored(QuestionScored data, int index) {
    return Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Câu $index:', style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            const SizedBox.square(dimension: 10),
            Flexible(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(data.title),
              const SizedBox(height: 4),
              Row(children: [
                SizedBox.square(dimension: 30, child: Radio(value: true, groupValue: true, activeColor: Colors.green, onChanged: (da) {})),
                Flexible(child: Text(data.answer))
              ])
            ]))
          ])
        ]));
  }
}

class QuestionScored {
  String title = '';
  String answer = '';
  String id = '';

//<editor-fold desc="Data Methods">

  QuestionScored({
    required this.title,
    required this.answer,
    required this.id,
  });

//</e@override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuestionScored && runtimeType == other.runtimeType && title == other.title && answer == other.answer && id == other.id);

  @override
  int get hashCode => title.hashCode ^ answer.hashCode ^ id.hashCode;

  @override
  String toString() {
    return 'QuestionScored{' + ' title: $title,' + ' answer: $answer,' + ' id: $id,' + '}';
  }

  factory QuestionScored.fromMap(Map<String, dynamic> map) {
    return QuestionScored(
      title: map['title'] as String,
      answer: map['answer'] as String,
      id: map['id'] as String,
    );
  }

  //</editor-fold>
}
