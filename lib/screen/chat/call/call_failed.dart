import 'package:flutter/material.dart';
import 'package:midesk/accessories/size/scale_size.dart';

class CallFailed extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    SizeExtension().init(context);
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            "assets/images/modern-call-center.png",
          ),
          const Text(
            'Failed',
            style: TextStyle(fontSize: 24),
          ),
          const SizedBox(height: 15),
          const Text(
            'Call failed, please try again in a few minutes',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 20),
          TextButton(
            style: ButtonStyle(
                minimumSize: MaterialStateProperty.all(Size(
                    SizeExtension.sizeBox(150)!, SizeExtension.sizeBox(40)!)),
                backgroundColor: MaterialStateProperty.all(Colors.red),
                shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50.0)))),
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            child: Text(
              "Back".toUpperCase(),
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
