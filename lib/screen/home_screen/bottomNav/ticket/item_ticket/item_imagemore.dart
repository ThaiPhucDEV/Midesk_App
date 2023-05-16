import 'package:flutter/material.dart';
import 'package:flutter/src/foundation/key.dart';
import 'package:flutter/src/widgets/framework.dart';

class ImageMore extends StatelessWidget {
  ImageMore({Key? key, required this.src}) : super(key: key);
  String src;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Image.network(
          src,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
