import 'package:flutter/material.dart';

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
  @override
  Widget build(BuildContext context) {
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
                return "Empty, Please enter value!";
              }
              if (widget.controller.text != widget.controller2.text) {
                return "Password don't match !";
              } else if (data.length < 7) {
                return "Password must be more than 6 characters";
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
