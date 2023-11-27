import 'package:flutter/material.dart';

import '../../../../../../lang/l10n/language_constant.dart';

// ignore: must_be_immutable
class BuildTextFieldConfirm extends StatefulWidget {
  BuildTextFieldConfirm(
      {super.key,
      required this.title,
      required this.controller,
      required this.controller2});
  TextEditingController controller;
  TextEditingController controller2;
  String title;
  @override
  State<BuildTextFieldConfirm> createState() => _BuildTextFieldState();
}

class _BuildTextFieldState extends State<BuildTextFieldConfirm> {
  bool isHide = true;
  bool locale = false;
  @override
  Widget build(BuildContext context) {
    getLocale().then((value) {
      locale = value.languageCode == "vi" ? true : false;
    });
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: const TextStyle(
                color: Colors.black,
                fontSize: 14.0,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          TextFormField(
            validator: (data) {
              if (data!.isEmpty) {
                return locale == false
                    ? "Empty, Please enter value!"
                    : "Mật khẩu rỗng,vui lòng nhập dữ liệu";
              }
              if (widget.controller.text != widget.controller2.text) {
                return locale == false
                    ? "Password don't match !"
                    : "Mật khẩu không trùng nhau";
              } else if (data.length < 7) {
                return locale == false
                    ? "Password must be more than 6 characters"
                    : "Mật khẩu phải nhiều hơn 6 ký tự";
              }
            },
            obscureText: isHide,
            controller: widget.controller,
            decoration: InputDecoration(
                prefixIcon: Icon(Icons.lock),
                suffixIcon: GestureDetector(
                  onTap: () {
                    setState(() {
                      isHide = !isHide;
                    });
                  },
                  child: Icon(
                      isHide == true ? Icons.visibility : Icons.visibility_off),
                ),
                isDense: true,
                border: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(20)))),
          ),
        ],
      ),
    );
  }
}
