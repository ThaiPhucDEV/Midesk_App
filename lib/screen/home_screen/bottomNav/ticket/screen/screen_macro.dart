import 'package:flutter/material.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_macro.dart';

class MacroScreen extends StatefulWidget {
  const MacroScreen({Key? key}) : super(key: key);

  @override
  State<MacroScreen> createState() => _MacroScreenState();
}

class _MacroScreenState extends State<MacroScreen> {
  var listDataFake = [
    ItemMacro(
        urlImage: 'assets/icon/thunder-icon.svg', title: 'Hạ cấp và thông báo'),
    ItemMacro(urlImage: 'assets/icon/thunder-icon.svg', title: 'Html'),
    ItemMacro(
        urlImage: 'assets/icon/thunder-icon.svg',
        title: 'Khách hàng không trả lời'),
    ItemMacro(
        urlImage: 'assets/icon/thunder-icon.svg',
        title: 'Macro-tạo mẫu thiết lập ticket'),
    ItemMacro(
        urlImage: 'assets/icon/thunder-icon.svg', title: 'Nhận giải quyết'),
    ItemMacro(urlImage: 'assets/icon/thunder-icon.svg', title: 'set objc abc'),
    ItemMacro(
        urlImage: 'assets/icon/thunder-icon.svg',
        title: 'Đóng và chuyển hướng chủ đề'),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Expanded(
                  flex: 1,
                  child: IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.keyboard_backspace_rounded)),
                ),
                const Expanded(
                  flex: 5,
                  child: Padding(
                    padding:
                        EdgeInsets.only(left: 10.0, top: 10.0, bottom: 10.0),
                    child: Text(
                      'Macro',
                      style: TextStyle(
                          fontSize: 24.0, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                Expanded(
                    flex: 1,
                    child: IconButton(
                        onPressed: () {}, icon: const Icon(Icons.search_outlined)))
              ],
            ),
            const Divider(
              thickness: 1,
            ),
            ListView.builder(
              itemBuilder: (context, index) {
                return ItemMacro(
                    title: listDataFake[index].title,
                    urlImage: listDataFake[index].urlImage);
              },
              itemCount: 5,
              shrinkWrap: true,
            )
          ],
        ),
      ),
    );
  }
}
