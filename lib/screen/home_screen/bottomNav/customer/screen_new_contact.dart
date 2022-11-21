import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/constants.dart';

class ScreenNewContact extends StatefulWidget {
  const ScreenNewContact({Key? key}) : super(key: key);

  @override
  State<ScreenNewContact> createState() => _ScreenNewContactState();
}

class _ScreenNewContactState extends State<ScreenNewContact> {
  var list = [
    'Name',
    'Company',
    'Position',
    'Phone',
    'Email',
    'Facebook',
    'Zalo',
    'Address',
    'Relationship',
    'Group',
    'Tag',
    'Owner',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
          child: Column(children: [
        _buildAppBar(context),
        Expanded(
          child: SingleChildScrollView(
            child: _buildBody(),
          ),
        )
      ])),
    );
  }

  _buildBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [_buildAvatar(context), _buildItemRows()],
    );
  }

  _buildAvatar(BuildContext context) {
    return Align(
      child: Container(
        width: 100.0,
        height: 100.0,
        margin: EdgeInsets.only(top: 10.0),
        child: Stack(children: [
          ClipOval(
            child: Image.asset('assets/images/kh1.png'),
            // maxRadius: 70.0,
          ),
          Positioned(
            top: 65.0,
            left: 60.0,
            child: Container(
              width: 35.0,
              height: 35.0,
              decoration: BoxDecoration(
                  color: Color.fromARGB(255, 223, 219, 219),
                  borderRadius: BorderRadius.all(Radius.circular(15.0))),
              child: IconButton(
                icon: Icon(Icons.camera_alt_rounded, size: 20),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text('Upload image!'),
                    behavior: SnackBarBehavior.floating,
                  ));
                },
              ),
            ),
          )
        ]),
      ),
    );
  }

  _buildAppBar(BuildContext context) {
    var size = MediaQuery.of(context).size;
    return Column(
      children: [
        Container(
          color: ColorHex.kAppBar.ConvertHextoColor(),
          width: size.width,
          height: size.height * 0.07,
          child: Row(
            children: [
              Expanded(
                flex: 1,
                child: IconButton(
                  alignment: Alignment.centerLeft,
                  onPressed: () {
                    Navigator.maybePop(context);
                  },
                  icon: Icon(Icons.keyboard_backspace_rounded),
                ),
              ),
              const Expanded(
                flex: 7,
                child: Align(
                  alignment: Alignment.center,
                  child: Text(
                    'New Contact',
                    style:
                        TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              Expanded(
                  flex: 1,
                  child: IconButton(
                    icon: SvgPicture.asset(
                      'assets/icon/send_icon.svg',
                      height: 25.0,
                      width: 25.0,
                    ),
                    onPressed: () {},
                  ))
            ],
          ),
        ),
        // Padding(
        //   padding: EdgeInsets.symmetric(horizontal: 10.0),
        //   child: Container(
        //       decoration: BoxDecoration(
        //     border: Border.all(color: Color.fromARGB(255, 223, 223, 223)),
        //   )),
        // )
      ],
    );
  }

  _buildItemRow({required String title, required dynamic txt}) {
    return Padding(
      padding:
          const EdgeInsets.only(left: 0.0, top: 0.0, right: 0.0, bottom: 0.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            child: Text(
              title.toString(),
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: SizedBox(
              width: MediaQuery.of(context).size.width - 40,
              child: txt,
            ),
          )
        ],
      ),
    );
  }

  _buildItemRows() {
    return Padding(
      padding: const EdgeInsets.only(top: 15.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: list
            .map((e) => Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 15.0),
                        child: Text(e,
                            style: TextStyle(fontWeight: FontWeight.w500)),
                      ),
                      Divider()
                    ],
                  ),
                ))
            .toList(),
      ),
    );
  }
}
