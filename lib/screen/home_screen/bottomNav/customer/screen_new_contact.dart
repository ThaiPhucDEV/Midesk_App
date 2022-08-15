import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class ScreenNewContact extends StatefulWidget {
  const ScreenNewContact({Key? key}) : super(key: key);

  @override
  State<ScreenNewContact> createState() => _ScreenNewContactState();
}

class _ScreenNewContactState extends State<ScreenNewContact> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
          child: SingleChildScrollView(
              child: Column(children: [_buildAppBar(context), _buildBody()]))),
    );
  }

  _buildBody() {
    return Column(
      children: [
        _buildAvatar(context),
        _buildItemRow(title: 'Name:', txt: '-'),
        _buildItemRow(title: 'Company:', txt: '-'),
        _buildItemRow(title: 'Position:', txt: '-'),
        _buildItemRow(title: 'Phone:', txt: '-'),
        _buildItemRow(title: 'Email:', txt: '-'),
        _buildItemRow(title: 'Facebook:', txt: '-'),
        _buildItemRow(title: 'Zalo:', txt: '-'),
        _buildItemRow(title: 'Address:', txt: '-'),
        _buildItemRow(title: 'Relationship:', txt: '-'),
        _buildItemRow(title: 'Group:', txt: '-'),
        _buildItemRow(title: 'Tag:', txt: '-'),
        _buildItemRow(title: 'Owner:', txt: '-'),
      ],
    );
  }

  _buildAvatar(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 10.0),
      width: 150.0,
      height: 150.0,
      child: Stack(children: [
        ClipOval(child: Image.asset('assets/images/kh1.png')),
        Positioned(
          top: 100.0,
          left: 100.0,
          child: Container(
            decoration: BoxDecoration(
                color: Color.fromARGB(255, 223, 219, 219),
                borderRadius: BorderRadius.all(Radius.circular(25.0))),
            child: IconButton(
              icon: Icon(Icons.camera_alt_rounded),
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
    );
  }

  _buildAppBar(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    var height = MediaQuery.of(context).size.height;
    return Column(
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height * 0.07,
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
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.0),
          child: Container(
              decoration: BoxDecoration(
            border: Border.all(color: Color.fromARGB(255, 223, 223, 223)),
          )),
        )
      ],
    );
  }

  _buildItemRow({required String title, required dynamic txt}) {
    return Padding(
      padding: const EdgeInsets.only(left: 20.0, top: 20.0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              child: Text(
                title.toString(),
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          Expanded(
            child: Text(txt.toString()),
            flex: 2,
          )
        ],
      ),
    );
  }
}
