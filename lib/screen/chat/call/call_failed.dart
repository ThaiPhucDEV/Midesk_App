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
            //fit: BoxFit.cover,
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
          // Positioned(
          //   bottom: MediaQuery.of(context).size.height * 0.14,
          //   left: MediaQuery.of(context).size.width * 0.065,
          //   child: Container(
          //     decoration: BoxDecoration(
          //       boxShadow: [
          //         BoxShadow(
          //           offset: const Offset(0, 5),
          //           blurRadius: 25,
          //           color: Colors.black.withOpacity(0.17),
          //         ),
          //       ],
          //     ),
          //     child: TextButton(
          //       // color: Colors.white,
          //       // shape: RoundedRectangleBorder(
          //       //     borderRadius: BorderRadius.circular(50)),
          //       style: ButtonStyle(
          //           backgroundColor: MaterialStateProperty.all(Colors.red),
          //           shape: MaterialStateProperty.all<RoundedRectangleBorder>(
          //               RoundedRectangleBorder(
          //                   borderRadius: BorderRadius.circular(50.0)))),
          //       onPressed: () {},
          //       child: Text("Back".toUpperCase()),
          //     ),
          //   ),
          // )
          TextButton(
            // color: Colors.white,
            // shape: RoundedRectangleBorder(
            //     borderRadius: BorderRadius.circular(50)),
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
