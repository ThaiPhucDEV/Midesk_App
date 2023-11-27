import 'package:flutter/material.dart';
import 'package:midesk/lang/l10n/language_constant.dart';

// ignore: must_be_immutable
class BuildTextField extends StatefulWidget {
  BuildTextField({super.key, required this.title, required this.controller});
  TextEditingController controller;
  String title;
  @override
  State<BuildTextField> createState() => _BuildTextFieldState();
}

class _BuildTextFieldState extends State<BuildTextField> {
  bool isHide = true;
  bool _validatePassword(String value) {
    // Điều kiện kiểm tra: ít nhất 1 chữ hoa và 1 ký tự đặc biệt, và 1 chữ số
    String pattern = r'^(?=.*[A-Z])(?=.*[0-9])(?=.*[@!#\$&\*]).+$';
    RegExp regExp = RegExp(pattern);
    return regExp.hasMatch(value);
  }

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
              } else if (widget.title == "New Password" && data.length < 7) {
                return locale == false
                    ? "Password must be more than 6 characters"
                    : "Mật khẩu phải nhiều hơn 6 ký tự";
              } else if (widget.title == "New Password" &&
                  _validatePassword(data) == false) {
                return locale == false
                    ? "Password must contain uppercase and\nspecial characters"
                    : "Mật khẩu phải chứa chữ hoa và ký tự đặc biệt";
              }
            },
            obscureText: isHide,
            controller: widget.controller,
            decoration: InputDecoration(
                // hintText: widget.title,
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
