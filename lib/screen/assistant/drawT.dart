import 'dart:math';

import 'package:flutter/material.dart';

class CustomScreen extends StatefulWidget {
  CustomScreen(this.data, {super.key});
  List<DataItem> data;
  @override
  State<CustomScreen> createState() => _CustomScreenState();
}

class DataItem {
  double value;
  String label;
  Color color;
  DataItem(this.value, this.label, this.color);
}

class _CustomScreenState extends State<CustomScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Container(
      alignment: Alignment.center,
      child: CustomPaint(
        painter: MainCustom(widget.data),
        size: Size(300, 400),
      ),
    ));
  }
}

class MainCustom extends CustomPainter {
  MainCustom(this.data);
  List<DataItem> data;

  @override
  void paint(Canvas canvas, Size size) {
    final linePath = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;
    final backG = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final c = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCenter(center: c, width: size.width * 0.9, height: size.width * 0.9);
    var startAngle = 0.0;
    data.forEach((element) {
      final dy = size.width * 0.9 / 2.0 * sin(startAngle);
      final dx = size.width * 0.9 / 2.0 * cos(startAngle);
      final p2 = c + Offset(dx, dy);
      var sweepAngle = element.value * 360.0 * pi / 180.0;
      Paint paint = Paint()
        ..style = PaintingStyle.fill
        ..color = element.color;
      canvas.drawArc(rect, startAngle, sweepAngle, true, paint);
      canvas.drawLine(c, p2, linePath);
      startAngle += sweepAngle;
      canvas.drawCircle(c, size.width / 4, backG);
    });
    // Paint paint = Paint()
    //   ..color = Colors.blue
    //   ..style = PaintingStyle.stroke
    //   ..strokeWidth = 4.0;
    //
    // Path path = Path();
    //
    // // Adds a rectangle
    // path.addRect(Rect.fromLTWH(size.width / 2, size.height / 2, size.width / 4, size.height / 4));
    // canvas.drawPath(path, paint);
    // canvas.clipRect(Rect.fromCenter(center: Offset(size.width, size.height), width: 40, height: 80));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    // TODO: implement shouldRepaint
    return !true;
  }
}
