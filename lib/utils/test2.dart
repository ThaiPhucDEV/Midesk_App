import '../screen/home_screen/bottomNav/ticket/export/export_main.dart';

class MyAnimationWidget extends StatefulWidget {
  @override
  _MyAnimationWidgetState createState() => _MyAnimationWidgetState();
}

class _MyAnimationWidgetState extends State<MyAnimationWidget> {
  @override
  void initState() {
    super.initState();
  }

  bool _isFirstChildVisible = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          children: [
            AnimatedCrossFade(
              firstChild: Text('abc'),
              secondChild: Container(
                width: 200,
                height: 200,
                color: Colors.green,
                child: Text("DEF"),
              ),
              crossFadeState: _isFirstChildVisible ? CrossFadeState.showFirst : CrossFadeState.showSecond,
              duration: Duration(seconds: 1),
            ),
            TextButton(
                onPressed: () {
                  setState(() {
                    _isFirstChildVisible = !_isFirstChildVisible;
                  });
                },
                child: Text('abc')),
          ],
        ),
      ),
    );
  }
}
