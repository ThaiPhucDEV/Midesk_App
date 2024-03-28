import 'package:flutter/material.dart';
import 'package:flutter/src/foundation/key.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ImageMore extends StatelessWidget {
  ImageMore({Key? key, required this.src, this.name = ''}) : super(key: key);
  String src;
  String name;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          elevation: 0,
          title: Text(name),
          leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context))),
      backgroundColor: Colors.black,
      body: Hero(
        tag: src,
        child: Center(
          child: Image.network(src, fit: BoxFit.contain),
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
            return const Icon(FontAwesomeIcons.fileImage, color: Colors.lightBlueAccent, size: 100.0);
          } else if (direction == HeroFlightDirection.pop) {
            return const Icon(FontAwesomeIcons.fileImage, color: Colors.lightBlueAccent, size: 50.0);
          }
          return const Icon(FontAwesomeIcons.fileImage, size: 100.0);
        },
      ),
    );
  }
}
