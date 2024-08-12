import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:midesk/screen/home_screen/bottomNav/setting/screen/component/build_textfield.dart';

import '../../utils/accessories/style/HexColor.dart';

class ScreenResetPassWord extends StatefulWidget {
  const ScreenResetPassWord({super.key});

  @override
  State<ScreenResetPassWord> createState() => _ScreenResetPassWordState();
}

class _ScreenResetPassWordState extends State<ScreenResetPassWord> {
  var codeController = TextEditingController();
  var newPassController = TextEditingController();
  var confirmController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  bool isSending = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.all(20),
        margin: const EdgeInsets.only(top: 20),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              TextFormField(decoration: const InputDecoration(label: Text("Confirmation code")), controller: codeController),
              Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: TextFormField(decoration: const InputDecoration(label: Text("New password")), controller: newPassController)),
              TextFormField(decoration: const InputDecoration(label: Text("Confirm password")), controller: confirmController),
              Container(
                margin: const EdgeInsets.only(top: 20),
                width: 180,
                child: OutlinedButton(
                  onPressed: () async {
                    setState(() => isSending = true);
                    await Future.delayed(const Duration(seconds: 2), () {
                      setState(() => isSending = false);
                    });
                    if (mounted) {
                      showDialog(
                        context: context,
                        builder: (context) {
                          return Dialog(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              child: Container(
                                  margin: const EdgeInsets.all(12),
                                  height: 170,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Lottie.asset('assets/lottie/checked.json', height: 50, width: 50),
                                      const Text("Your account has been successfully verified", textAlign: TextAlign.center),
                                      Container(
                                        margin: const EdgeInsets.only(top: 20),
                                        width: 150,
                                        child: OutlinedButton(
                                          onPressed: () {
                                            Navigator.of(context).popUntil((route) => route.isFirst);
                                          },
                                          child: const Text(
                                            "DONE",
                                            style: TextStyle(color: Colors.white),
                                          ),
                                          style: OutlinedButton.styleFrom(
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), backgroundColor: kThemeApp),
                                        ),
                                      )
                                    ],
                                  )));
                        },
                      );
                    }
                    // if (formkey.currentState!.validate()) {}
                  },
                  style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all(kThemeApp.withOpacity(0.8)),
                      shape: MaterialStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)))),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text("Continue", style: TextStyle(color: Colors.white)),
                      if (isSending) const Padding(padding: EdgeInsets.only(left: 4.0), child: CupertinoActivityIndicator())
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      appBar: AppBar(title: const Text("Reset password"), elevation: 0),
    );
  }
}
