import 'package:flutter/material.dart';

class Pageviews extends StatefulWidget {
  Pageviews({super.key});

  @override
  State<Pageviews> createState() => _PageviewsState();
}

class _PageviewsState extends State<Pageviews> with TickerProviderStateMixin {
  late TabController _tabbarController;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _tabbarController = TabController(length: 3, vsync: this, initialIndex: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
          child: Container(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TabBar(
              labelColor: Colors.red,
              controller: _tabbarController,
              tabs: [Text('data'), Text('data'), Text('data')],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  Text('a'),
                  Text('ac'),
                  Text('ad'),
                ],
                controller: _tabbarController,
              ),
            )
          ],
        ),
      )),
    );
  }
}
