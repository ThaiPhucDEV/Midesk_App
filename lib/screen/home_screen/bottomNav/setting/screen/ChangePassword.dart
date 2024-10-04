import 'package:flutter/material.dart';
import 'package:midesk/utils/lang/l10n/language_constant.dart';

import 'component/body_change.dart';

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          leading: IconButton(
              onPressed: () {
                FocusManager.instance.primaryFocus?.unfocus();
                Future.delayed(const Duration(milliseconds: 500), () {
                  Navigator.pop(context);
                });
              },
              icon: const Icon(Icons.west),
              color: Colors.white),
          title: Text(translation(context).changePassword),
          centerTitle: true,
          elevation: 0,
        ),
        body: const BodyChangePassword());
  }
}
