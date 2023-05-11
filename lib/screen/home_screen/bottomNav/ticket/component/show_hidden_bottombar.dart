// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/src/widgets/framework.dart';
// ignore: implementation_imports
import 'package:flutter/src/widgets/placeholder.dart';

class ShowHideBottomBar extends StatefulWidget {
  ShowHideBottomBar(
      {super.key,
      required this.child,
      required this.height,
      this.duration = const Duration(milliseconds: 300),
      required this.scrollController});
  final Widget child;
  final Duration duration;
  final double height;
  final ScrollController scrollController;
  @override
  State<ShowHideBottomBar> createState() => _ShowHideBottomBarState();
}

class _ShowHideBottomBarState extends State<ShowHideBottomBar> {
  @override
  void initState() {
    widget.scrollController.addListener(listen);
    super.initState();
  }

  void listen() {
    final direction = widget.scrollController.position.userScrollDirection;
    if (direction == ScrollDirection.forward) {
      show();
    } else if (direction == ScrollDirection.reverse) {
      hide();
    }
  }

  void show() {
    if (!isVisible) setState(() => isVisible = true);
  }

  void hide() {
    if (isVisible) setState(() => isVisible = false);
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(listen);
    // TODO: implement dispose
    super.dispose();
  }

  bool isVisible = true;
  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: widget.duration,
      height: isVisible ? widget.height : 0,
      child: Wrap(children: [widget.child]),
    );
  }
}
