import 'package:flutter/material.dart';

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
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4.0),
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
              } else if (widget.title == "New Password" && data.length < 7) {
                return "Password must be more than 6 characters";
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
