import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/foundation/key.dart';
import 'package:flutter/src/widgets/framework.dart';

class ItemLoading extends StatelessWidget {
  ItemLoading({Key? key, required this.title}) : super(key: key);
  String title;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(
            color: Colors.grey,
          ),
          Padding(
            padding: EdgeInsets.only(top: 8.0),
            child: Text(title),
          )
        ],
      ),
    );
  }
}
