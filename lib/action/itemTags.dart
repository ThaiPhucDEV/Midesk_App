import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:midesk/accessories/style/HexColor.dart';

// class itemTagsChange extends StatefulWidget {
//   itemTagsChange({super.key, required this.state});
//   String state;

//   @override
//   State<itemTagsChange> createState() => _itemTagsChangeState();
// }

// class _itemTagsChangeState extends State<itemTagsChange> {
//   @override
//   Widget build(BuildContext context) {
//     final tags = [
//       "Midesk",
//       "MiCXM",
//       "MiPBX",
//       "misscall",
//     ];
//     List<Color> color = [kMideskTag, kMiCXMTag, kMiPBXTag, kMisscallTag];
//     var size = MediaQuery.of(context).size;
//     return SizedBox(
//       height: size.height * 0.25,
//       child: ListView.builder(
//           itemBuilder: (context, index) => GestureDetector(
//                 onTap: () {
//                   widget.state = tags[index].toString();
//                   Navigator.pop(context);
//                 },
//                 child: Container(
//                     color: Colors.white,
//                     margin: const EdgeInsets.symmetric(
//                         horizontal: 20.0, vertical: 5.0),
//                     padding: const EdgeInsets.all(10.0),
//                     child: Row(
//                       children: [
//                         Text(tags[index].toString()),
//                         Container(
//                           color: color[index],
//                           height: 20.0,
//                           width: 20.0,
//                         )
//                       ],
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     )),
//               )),
//     );
//   }
// }
