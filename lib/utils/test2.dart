import 'package:flutter/material.dart';

import '../service/libs/dart_sip/src/utils.dart';

class TitleWidget extends StatefulWidget {
  final String title;

  const TitleWidget({Key? key, required this.title}) : super(key: key);

  @override
  _TitleWidgetState createState() => _TitleWidgetState();
}

class _TitleWidgetState extends State<TitleWidget> {
  late String displayTitle;

  @override
  void initState() {
    super.initState();
    displayTitle = widget.title;
  }

  @override
  void didUpdateWidget(covariant TitleWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.title != widget.title) {
      setState(() {
        displayTitle = widget.title;
      });
      print("didUpdateWidget: Title đã thay đổi thành ${widget.title}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      displayTitle,
      style: const TextStyle(fontSize: 24),
    );
  }
}

class ParentWidget extends StatefulWidget {
  @override
  _ParentWidgetState createState() => _ParentWidgetState();
}

class _ParentWidgetState extends State<ParentWidget> {
  String title = "Hello, Flutter!";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("didUpdateWidget Example")),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TitleWidget(title: title),
          ElevatedButton(
            onPressed: () {
              setState(() {
                title = Math.randomDouble().toString();
              });
            },
            child: const Text("Change Title"),
          ),
          Container(
            child: WWe(title: title),
            height: 150,
            width: double.infinity,
          )
        ],
      ),
    );
  }
}

class WWe extends StatefulWidget {
  WWe({super.key, required this.title});
  late String title;

  @override
  State<WWe> createState() => _WWeState();
}

class _WWeState extends State<WWe> {
  String tt = '';
  @override
  void didUpdateWidget(covariant WWe oldWidget) {
    // TODO: implement didUpdateWidget@override
    //   void didUpdateWidget(covariant TitleWidget oldWidget) {
    //     super.didUpdateWidget(oldWidget);
    //     if (oldWidget.title != widget.title) {
    //       setState(() {
    //         displayTitle = widget.title;
    //       });
    //       print("didUpdateWidget: Title đã thay đổi thành ${widget.title}");
    //     }
    //   }
    super.didUpdateWidget(oldWidget);
    if (oldWidget.title != widget.title) {
      setState(() {
        tt = widget.title;
      });
      print("didUpdateWidget: Title đã thay đổi thành ${widget.title}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Text(tt),
          ElevatedButton(
            onPressed: () {
              setState(() {
                tt = Math.randomDouble().toString();
              });
            },
            child: const Text("Change"),
          ),
        ],
      ),
    );
  }
}
