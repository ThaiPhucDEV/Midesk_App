import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';

class itemAvatar extends StatelessWidget {
  itemAvatar(
      {super.key,
      required this.image,
      required this.heigth,
      required this.width,
      this.color = Colors.grey});
  String image;
  double heigth, width;
  Color color;
  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      placeholder: (context, url) => Container(
        child: CircularProgressIndicator(
          color: color,
        ),
        width: width,
        height: heigth,
      ),
      imageUrl: image,
      imageBuilder: (context, imageProvider) {
        return Container(
          width: width,
          height: heigth,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            image: DecorationImage(image: imageProvider, fit: BoxFit.cover),
          ),
        );
      },
    );
  }
}
