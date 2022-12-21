import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/foundation/key.dart';
import 'package:flutter/src/widgets/framework.dart';

class ItemLoading extends StatelessWidget {
  ItemLoading({Key? key, required this.title, this.colors}) : super(key: key);
  String title;
  Color? colors;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(
            color: colors ?? Colors.grey,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 15.0),
            child: Text(title),
          )
        ],
      ),
    );
  }
}
