import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class itemPDF extends StatefulWidget {
  itemPDF({Key? key, required this.files}) : super(key: key);
  PlatformFile files;
  @override
  State<itemPDF> createState() => _itemPDFState();
}

class _itemPDFState extends State<itemPDF> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60.0,
      width: 60.0,
      color: Colors.pinkAccent,
      child: Text('${widget.files.extension}'),
    );
  }
}
