import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/foundation/key.dart';
import 'package:flutter/src/widgets/framework.dart';

import 'dart:ui';

import 'package:midesk/utils/accessories/style/HexColor.dart';

import '../lang/l10n/language_constant.dart';
import '../service/service_location.dart';

// ignore: must_be_immutable
class ItemLoading extends StatelessWidget {
  ItemLoading({Key? key, this.title, this.colors}) : super(key: key);
  String? title;
  Color? colors;
  @override
  Widget build(BuildContext context) {
    return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
      // Lottie.asset('assets/lottie/lottie_loading.json'),
      // const CupertinoActivityIndicator(radius: 15.0),

      const CircularProgressIndicator(
        color: kThemeApp,
      ),
      Padding(
          padding: EdgeInsets.symmetric(vertical: 10.0),
          child: Text(title ?? translation(context).searching, style: const TextStyle(fontSize: 12.0)))
    ]));
  }
}

// ignore: must_be_immutable
class LoadingWidget extends StatelessWidget {
  LoadingWidget({Key? key, required this.title}) : super(key: key);
  String title;
  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
        child: Center(
            child: Container(
                height: 150,
                width: 150,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: Colors.grey.withOpacity(0.5), borderRadius: BorderRadius.circular(20)),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const CircularProgressIndicator(
                    color: kThemeApp,
                  ),
                  const SizedBox(height: 8.0),
                  DefaultTextStyle(
                      style: const TextStyle(color: Colors.black),
                      child: Text(
                        title,
                        style: const TextStyle(fontSize: 12.0),
                      ))
                ]))));
  }
}
