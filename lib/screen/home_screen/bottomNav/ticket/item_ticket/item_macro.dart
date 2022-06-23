import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ItemMacro extends StatefulWidget {
  ItemMacro({Key? key, required this.urlImage, required this.title})
      : super(key: key);
  final String urlImage;
  final String title;

  @override
  State<ItemMacro> createState() => _ItemMacroState();
}

class _ItemMacroState extends State<ItemMacro> {
  @override
  Widget build(BuildContext context) {
    return Card(
        child: ListTile(
      leading: SvgPicture.asset(
        widget.urlImage,
        height: 20.0,
        width: 20.0,
      ),
      title: Text(widget.title),
    ));
  }
}
