import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class CustomizeAvatar extends StatelessWidget {
  CustomizeAvatar({super.key, required this.image, required this.heigth, required this.width, this.color = Colors.grey});
  String image;
  double heigth, width;
  Color color;
  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      placeholder: (context, url) => Container(
        width: width,
        height: heigth,
        child: CircularProgressIndicator(
          color: color,
        ),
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
      errorWidget: (context, url, error) {
        return ClipOval(child: Image.asset('assets/images/userunknow.png'));
      },
    );
  }
}
