import 'package:flutter/material.dart';

class TestDialog extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nested Menu Example',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Nested Menu Example'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return Text("data");
              },
            );
          },
          child: Text('Open Menu'),
        ),
      ),
    );
  }
}

// class NestedMenuDialog extends StatefulWidget {
//   @override
//   _NestedMenuDialogState createState() => _NestedMenuDialogState();
// }

// class _NestedMenuDialogState extends State<NestedMenuDialog> {
  // final List<Map<String, dynamic>> jsonData = [
  //   {
  //     "id": 31,
  //     "groupid": 2,
  //     "name": "SERVICE REFERENCE",
  //     "childs": [
  //       {
  //         "id": 130,
  //         "groupid": 2,
  //         "name": "Guarantee",
  //         "childs": [
  //           {
  //             "id": 133,
  //             "groupid": 2,
  //             "name": "Within the warranty period",
  //             "childs": []
  //           },
  //           {
  //             "id": 136,
  //             "groupid": 2,
  //             "name": "Out of warranty period",
  //             "childs": []
  //           }
  //         ]
  //       }
  //     ]
  //   }
  // ];

//   List<Widget> buildMenuItems(List<Map<String, dynamic>> menuItems) {
//     List<Widget> items = [];
//     for (var item in menuItems) {
//       items.add(
//         ListTile(
//           title: Text(item['name']),
//           onTap: () {
//             if (item.containsKey('childs') && item['childs'].isNotEmpty) {
//               showDialog(
//                 context: context,
//                 builder: (BuildContext context) {
//                   return NestedMenuDialog(
//                     jsonData: item['childs'],
//                   );
//                 },
//               );
//             } else {
//               Navigator.pop(context, item['name']);
//             }
//           },
//         ),
//       );
//     }
//     return items;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           ListTile(
//             title: Text('Select an option:'),
//           ),
//           Divider(),
//           Column(
//             children: buildMenuItems(jsonData),
//           ),
//         ],
//       ),
//     );
//   }
// }
