import 'package:flutter/material.dart';
import 'package:midesk/components/text_customize.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';

class ScreenQA extends StatefulWidget {
  const ScreenQA({super.key});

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

  Question({this.title = '', QuestionEntity? question}) : question = question ?? QuestionEntity.empty();
  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(title: json['title'], question: json['question'] != null ? QuestionEntity.fromJson(json['question']) : QuestionEntity.empty());
  }
}

class QuestionEntity {
  String titleQuestion;
  String title;
  List<String> answers;
  String point;

  QuestionEntity.empty({this.point = '', this.title = '', this.titleQuestion = '', this.answers = const []});

  QuestionEntity({this.point = '', this.title = '', this.titleQuestion = '', this.answers = const []});
  factory QuestionEntity.fromJson(Map<String, dynamic> json) {
    return QuestionEntity(
        point: json['point'] ?? json['title'],
        title: json['title'] ?? "",
        answers: (json['answer'] as List).map((e) => e.toString()).toList(),
        titleQuestion: json['title_question']);
  }

  QuestionEntity copyWith({
    String? titleQuestion,
    String? title,
    List<String>? answers,
    String? point,
  }) {
    return QuestionEntity(
      titleQuestion: titleQuestion ?? this.titleQuestion,
      title: title ?? this.title,
      answers: answers ?? this.answers,
      point: point ?? this.point,
    );
  }
}

var dataFake = {
  "data": [
    {
      "title": "Cham soc khach hang12",
      "question": {
        "point": "0",
        "title_question": "khach hang co vui tinh khong?",
        "answer": ["Dat", "Khong dat"]
      }
    },
    {
      "title": "Cham soc khach hang13",
      "question": {
        "point": "1",
        "title_question": "khach hang co vui tinh khong?",
        "answer": ["Dat", "Khong dat"]
      }
    },
    {
      "title": "Cham soc khach hang14",
      "question": {
        "point": "0",
        "title_question": "khach hang co vui tinh khong?",
        "answer": ["Dat", "Khong dat"]
      }
    },
    {
      "title": "Cham soc khach hang25",
      "question": {
        "point": "1",
        "title_question": "khach hang co vui tinh khong2?",
        "answer": ["Dat", "Khong dat", "Phan van"]
      }
    }
  ]
};

class _ScreenQAState extends State<ScreenQA> {
  List<Question> dataMockup = [];
  // String? selectedOption;
  List<String> options = ["Đạt", "Không đạt", "Phân vân"];

  int currentIndex = 0;
  final pageController = PageController(initialPage: 0);

  void handleButtonNext() {
    if (currentIndex >= dataMockup.length) return;
    setState(() {
      currentIndex = currentIndex + 1;
    });
    pageController.animateToPage(currentIndex, duration: Duration(milliseconds: 500), curve: Curves.easeOut);
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    dataMockup = (dataFake['data'] as List).map((e) => Question.fromJson(e)).toList();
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
                  // physics: NeverScrollableScrollPhysics(),
                  controller: pageController,
                  scrollDirection: Axis.horizontal,
                  children: [for (var item in dataMockup) buildQuiz(item.question, item.title)],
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
                ),
              Divider(),
              if (currentIndex == dataMockup.length)
                Column(
                  children: [
                    buildTextField(title: "Nội dung,nhận xét chung"),
                    buildTextField(title: "Đề nghị của giám sát"),
                    buildTextField(title: "Ghi chú"),
                    buildButton("Chấm điểm", kThemeApp),
                    buildTextField(title: "Khiếu nại"),
                    buildButton("Khiếu nại", Colors.orangeAccent)
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  SizedBox buildButton(String title, Color color) {
    return SizedBox(
        width: 150,
        child: TextButton(
            style: TextButton.styleFrom(backgroundColor: color, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
            onPressed: () {},
            child: Text(
              title.toUpperCase(),
              style: TextStyle(color: kWhiteColor),
            )));
  }

  buildQuiz(QuestionEntity item, String title) {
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
              child: RadioListTile(
                  dense: true,
                  activeColor: Colors.green,
                  visualDensity: VisualDensity.comfortable,
                  value: e,
                  title: Text(e),
                  groupValue: select,
                  onChanged: (data) {
                    print("Button value: ${data}");
                    setState(() {
                      select = data!;
                      print("Button value: ${item.point}");
                    });
                  }),
            )
        ],
      ),
    );
  }

  var select = '';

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
}
