import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../libs/src/sip_ua_helper.dart';

class Avatar extends StatelessWidget {
  const Avatar({
    Key? key,
    this.url,
    this.state,
    required this.radius,
    this.onTap,
  }) : super(key: key);

  const Avatar.small({
    Key? key,
    this.url,
    this.state,
    this.onTap,
  })  : radius = 18,
        super(key: key);

  const Avatar.medium({
    Key? key,
    this.url,
    this.state,
    this.onTap,
  })  : radius = 26,
        super(key: key);

  const Avatar.large({
    Key? key,
    this.url,
    this.state,
    this.onTap,
  })  : radius = 34,
        super(key: key);

  final double radius;
  final String? url;
  final String? state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: _avatar(context),
    );
  }

  bool getState(String? state){
    if (state == 'Registered') return true;
    return false;
  }

  Widget _avatar(BuildContext context) {
    bool isState = getState(state);
    if (url != null) {
      return Row(
          children: [
            Stack(
              children: [
                GestureDetector(
                  child: CircleAvatar(
                    radius: radius,
                    backgroundImage: CachedNetworkImageProvider(url!),
                    backgroundColor: Theme.of(context).cardColor,
                  ),
                ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      height: 14,
                      width: 14,
                      decoration: BoxDecoration(
                        color: isState ? Colors.green : Colors.red,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: Theme.of(context).scaffoldBackgroundColor,
                            width: 1),
                      ),
                    ),
                  )
              ],
            )]);
    } else {
      return CircleAvatar(
        radius: radius,
        backgroundColor: Theme.of(context).cardColor,
        child: Center(
          child: Text(
            '?',
            style: TextStyle(fontSize: radius),
          ),
        ),
      );
    }
  }
}
