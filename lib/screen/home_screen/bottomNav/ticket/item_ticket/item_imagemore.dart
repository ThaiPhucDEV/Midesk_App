import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/foundation/key.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:zoom_widget/zoom_widget.dart';

class ImageMore extends StatelessWidget {
  ImageMore({Key? key, required this.src, this.tag = '', this.name = '', this.offline = false}) : super(key: key);
  String src;
  String name;
  String tag;
  bool offline;

  @override
  Widget build(BuildContext context) {
    String tagHero = tag != '' ? tag : src;
    return Scaffold(
      appBar:
          AppBar(elevation: 0, title: Text(name), leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context))),
      backgroundColor: Colors.black,
      body: Hero(
        tag: tagHero,
        child: Zoom(
          canvasColor: Colors.black54,
          backgroundColor: Colors.black54,
          centerOnScale: true,
          initTotalZoomOut: true,
          maxZoomWidth: 1000,
          maxZoomHeight: 1000,
          enableScroll: true,
          doubleTapZoom: true,
          zoomSensibility: 0.05,
          child: Center(
            child: offline ? Image.file(File(src), fit: BoxFit.contain) : Image.network(src, fit: BoxFit.contain),
          ),
        ),
        // placeholderBuilder: (context, heroSize, child) {
        //   return Container(
        //     color: Colors.cyan,
        //     height: 150.0,
        //     width: 150.0,
        //     child: CircularProgressIndicator(),
        //   );
        // },
        flightShuttleBuilder: (flightContext, animation, direction, fromContext, toContext) {
          if (direction == HeroFlightDirection.push) {
            return const Icon(FontAwesomeIcons.image, color: Colors.lightBlueAccent, size: 100.0);
          } else if (direction == HeroFlightDirection.pop) {
            return const Icon(FontAwesomeIcons.image, color: Colors.lightBlueAccent, size: 50.0);
          }
          return const Icon(FontAwesomeIcons.fileImage, size: 100.0);
        },
      ),
    );
  }
}
