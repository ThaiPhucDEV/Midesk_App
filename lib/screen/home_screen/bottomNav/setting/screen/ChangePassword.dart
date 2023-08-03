import 'package:flutter/material.dart';
import 'package:midesk/accessories/style/HexColor.dart';

import 'component/body_change.dart';

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Setting"),
        backgroundColor: kThemeApp,
        centerTitle: true,
        elevation: 0,
      ),
      body: BodyChangePassword(),
    );
  }
}
