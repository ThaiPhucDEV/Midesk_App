import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/model/chat/Message.dart';
import 'package:midesk/screen/chat/infomation/pages/edit_description.dart';
import 'package:midesk/screen/chat/infomation/pages/edit_email.dart';
import 'package:midesk/screen/chat/infomation/pages/edit_image.dart';
import 'package:midesk/screen/chat/infomation/pages/edit_name.dart';
import 'package:midesk/screen/chat/infomation/pages/edit_phone.dart';
import 'package:midesk/screen/chat/infomation/pages/ticket_page.dart';
import '../user/user.dart';
import '../widgets/display_image_widget.dart';
import '../user/user_data.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key, required this.contact}) : super(key: key);
  final ChatContact contact;
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Widget build(BuildContext context) {
    return DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
              backgroundColor: ColorHex.kAppBar.ConvertHextoColor(),
              title: const Text('Contact Info'),
              bottom: const TabBar(
                labelColor: Colors.white,
                labelStyle:
                    TextStyle(fontSize: 14.0, fontWeight: FontWeight.w500),
                unselectedLabelColor: Colors.white,
                indicatorColor: Colors.white,
                tabs: [
                  Tab(
                    text: "Information",
                  ),
                  Tab(
                    text: "Note",
                  ),
                  Tab(
                    text: "Activity",
                  )
                ],
                //isScrollable: true,
              )),
          body: TabBarView(children: [
            SingleChildScrollView(child: _buildBody(context)),
            const Text("Note"),
            const Text("Activity"),
          ]),
        ));
  }

  Widget buildContentProfile(BuildContext context) {
    final user = UserData.myUser;
    return Column(
      children: [
        AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          toolbarHeight: 10,
        ),
        InkWell(
            onTap: () {
              navigateSecondPage(const EditImagePage());
            },
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: DisplayImage(
                imagePath: user.image,
                onPressed: () {},
              ),
            )),
        Padding(
            padding: const EdgeInsets.all(10.0),
            child: buildUserInfoDisplay(
                user.name, 'Name', const EditNameFormPage())),
        Padding(
            padding: const EdgeInsets.all(10.0),
            child: buildUserInfoDisplay(
                user.phone, 'Phone', const EditPhoneFormPage())),
        Padding(
          padding: const EdgeInsets.all(10.0),
          child: buildUserInfoDisplay(
              user.email, 'Email', const EditEmailFormPage()),
        ),
        Padding(
            padding: const EdgeInsets.all(10.0),
            child: buildUserInfoDisplay(
                user.city, 'Province/City', const EditPhoneFormPage())),
        Padding(
            padding: const EdgeInsets.all(10.0),
            child: buildUserInfoDisplay(
                user.district, 'District', const EditPhoneFormPage())),
      ],
    );
  }

  // Widget builds the display item with the proper formatting to display the user's info
  Widget buildUserInfoDisplay(String getValue, String title, Widget editPage) =>
      Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(
                height: 1,
              ),
              Container(
                  width: 350,
                  height: 40,
                  decoration: const BoxDecoration(
                      border: Border(
                          bottom: BorderSide(
                    color: Colors.grey,
                    width: 1,
                  ))),
                  child: Row(children: [
                    Expanded(
                        child: TextButton(
                            onPressed: () {
                              navigateSecondPage(editPage);
                            },
                            child: Text(
                              getValue,
                              style: const TextStyle(fontSize: 16, height: 1.4),
                            ))),
                    const Icon(
                      Icons.keyboard_arrow_right,
                      color: Colors.grey,
                      size: 20.0,
                    )
                  ]))
            ],
          ));

  // Refrshes the Page after updating user info.
  FutureOr onGoBack(dynamic value) {
    setState(() {});
  }

  // Handles navigation and prompts refresh.
  void navigateSecondPage(Widget editForm) {
    Route route = MaterialPageRoute(builder: (context) => editForm);
    Navigator.push(context, route).then(onGoBack);
  }

  _buildBody(BuildContext context) {
    //map data to widget
    var itemPhone = widget.contact.phone
        .map((e) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 1.0),
            child: _buildItemPhone(number: e)))
        .toList();

    var relation = widget.contact.relation
        .map<Widget>((e) => Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 2.0, horizontal: 3.0),
              child: itemRelation(
                  e.relation_title, e.relation_color.ConvertHextoColor()),
            ))
        .toList();

    var itemTags = widget.contact.tag_list
        .map<Widget>((e) => Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 2.0, horizontal: 3.0),
              child: itemRelation(e.name, e.color.ConvertHextoColor()),
            ))
        .toList();

    var company = widget.contact.company
        .map<Widget>((e) => Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 2.0, horizontal: 3.0),
              child: itemCompany(e.fullname),
            ))
        .toList();

    var itemOwner = widget.contact.owner
        .map<Widget>((e) => Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 2.0, horizontal: 3.0),
              child: itemOwners(e.agent_name),
            ))
        .toList();

    ///
    return Container(
      padding: const EdgeInsets.all(8.0),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.only(top: 20.0, bottom: 20.0),

          child: InkWell(
              onTap: () {
                navigateSecondPage(const EditImagePage());
              },
              child: Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: _checkAvatarUser(
                      widget.contact.avatar, widget.contact.zalo_avatar))),
          // child: DisplayImage(
          //   imagePath: 'https://tinypng.com/images/social/website.jpg',
          //   onPressed: () {},
          // ),
        ),
        _buildItem(
            'Name:',
            Text(
              widget.contact.fullname.toString(),
              style: TextStyle(
                  color: ColorHex.kAppBar.ConvertHextoColor(),
                  fontWeight: FontWeight.w700,
                  fontSize: 16.0),
            )),
        _buildItem(
            'Company:',
            widget.contact.company.isEmpty
                ? const Text(
                    'Unknown',
                    style:
                        TextStyle(fontSize: 16.0, fontStyle: FontStyle.italic),
                  )
                : Column(
                    children: [...company],
                  )),
        _buildItem(
            'Position:',
            widget.contact.position == ''
                ? const Text(
                    'Unknown',
                    style:
                        TextStyle(fontSize: 16.0, fontStyle: FontStyle.italic),
                  )
                : Text(
                    widget.contact.position.toString(),
                    style: const TextStyle(fontSize: 16.0),
                  )),
        _buildItem(
            'Phone:',
            widget.contact.phone.isEmpty
                ? const Text(
                    'Unknown',
                    style:
                        TextStyle(fontSize: 16.0, fontStyle: FontStyle.italic),
                  )
                : Column(
                    children: [...itemPhone],
                  )),
        Row(children: const [
          Expanded(
            child: Text(' '),
          ),
        ]),
        _buildItem(
            'Email:',
            widget.contact.email == ''
                ? const Text(
                    'Unknown',
                    style:
                        TextStyle(fontSize: 16.0, fontStyle: FontStyle.italic),
                  )
                : Text(
                    widget.contact.email.toString(),
                    style: TextStyle(fontSize: 16.0),
                  )),
        _buildItem(
            'Facebook:',
            widget.contact.facebook_name == ''
                ? const Text(
                    'Unknown',
                    style:
                        TextStyle(fontSize: 16.0, fontStyle: FontStyle.italic),
                  )
                : Text(
                    widget.contact.facebook_name.toString(),
                    style: TextStyle(fontSize: 16.0),
                  )),
        _buildItem(
            'Zalo:',
            widget.contact.zalo_name == ''
                ? const Text(
                    'Unknown',
                    style:
                        TextStyle(fontSize: 16.0, fontStyle: FontStyle.italic),
                  )
                : Text(
                    widget.contact.zalo_name.toString(),
                    style: const TextStyle(fontSize: 16.0),
                  )),
        _buildItem(
            'Address:',
            widget.contact.address == ''
                ? const Text(
                    'Unknown',
                    style:
                        TextStyle(fontSize: 16.0, fontStyle: FontStyle.italic),
                  )
                : Text(
                    widget.contact.address.toString(),
                    style: const TextStyle(fontSize: 16.0),
                  )),
        _buildItem(
            'Relationship:',
            widget.contact.relation.isEmpty
                ? const Text(
                    'Unknown',
                    style:
                        TextStyle(fontSize: 16.0, fontStyle: FontStyle.italic),
                  )
                : Column(
                    children: [...relation],
                  )),
        _buildItem(
            'Group:',
            widget.contact.group.group_name == ''
                ? const Text(
                    'Unknown',
                    style:
                        TextStyle(fontSize: 16.0, fontStyle: FontStyle.italic),
                  )
                : Text(
                    widget.contact.group.group_name.toString(),
                    style: const TextStyle(fontSize: 16.0),
                  )),
        _buildItem(
            'Tag:',
            widget.contact.tag_list.isEmpty
                ? const Text(
                    'Unknown',
                    style:
                        TextStyle(fontSize: 16.0, fontStyle: FontStyle.italic),
                  )
                : Column(
                    children: [...itemTags],
                  )),
        _buildItem(
            'Owner:',
            widget.contact.owner.isEmpty
                ? const Text(
                    'Unknown',
                    style:
                        TextStyle(fontSize: 16.0, fontStyle: FontStyle.italic),
                  )
                : Column(
                    children: [...itemOwner],
                  )),
      ]),
    );
  }

  _checkAvatarUser(String url, String urlZalo) {
    // if (url == '' && urlZalo == "") {
    //   return DisplayImage(
    //     imagePath: 'https://tinypng.com/images/social/website.jpg',
    //     onPressed: () {},
    //   );
    // } else if (url == "" && urlZalo != "") {
    //   return DisplayImage(
    //     imagePath: urlZalo,
    //     onPressed: () {},
    //   );
    // } else {
    //   return DisplayImage(
    //     imagePath: url,
    //     onPressed: () {},
    //   );
    // }
    return DisplayImage(
      imagePath: 'https://tinypng.com/images/social/website.jpg',
      onPressed: () {},
    );
  }

  _buildItemAction(dynamic title, var color) {
    return Container(
        child: Text(
          title.toString(),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.black),
        ),
        padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 10.0),
        color: color);
  }

  _buildItemPhone({required String number}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            '${number}',
            style: const TextStyle(fontSize: 16.0),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Expanded(
          child: Row(
            children: [
              InkWell(
                child: Image.asset(
                  'assets/images/phonecall.png',
                  width: 20.0,
                  height: 20.0,
                ),
                onTap: () {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text('$number')));
                },
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8.0, right: 8.0),
                child: InkWell(
                  child: Image.asset(
                    'assets/images/zalo-icon-call.png',
                    width: 20.0,
                    height: 20.0,
                  ),
                  onTap: () {},
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  child: Image.asset(
                    'assets/images/speech-bubble.png',
                    width: 20.0,
                    height: 20.0,
                  ),
                  onTap: () {},
                ),
              ),
              InkWell(
                child: const Text(
                  "ZNS",
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.blue),
                ),
                onTap: () {},
              ),
            ],
          ),
        )
      ],
    );
  }

  _buildItem(String title, Widget widget) {
    return Container(
      padding: const EdgeInsets.all(10.0),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
            flex: 1,
            child: Text(title.toString(),
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 15.0))),
        Expanded(
            flex: 2,
            child: Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                    padding: const EdgeInsets.only(left: 15.0), child: widget)))
      ]),
    );
  }

  itemTags(String title, var color) {
    return Container(
        child: Text(
          title.toString(),
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.black),
        ),
        padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 10.0),
        color: color);
  }

  itemRelation(String title, var color) {
    return Container(
        width: SizeExtension.safeBlockVertical! * 20.0,
        child: Text(
          title.toString(),
          //textAlign: TextAlign.center,
          //overflow: TextOverflow.ellipsis,
          style:
              const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
        ),
        padding: const EdgeInsets.all(5.0),
        color: color);
  }

  itemCompany(String title) {
    return Container(
      child: Text(
        title.toString(),
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.black, fontSize: 16.0),
      ),
    );
  }

  itemOwners(String title) {
    return Container(
        width: SizeExtension.safeBlockVertical! * 20.0,
        child: Text(
          title.toString(),
          //textAlign: TextAlign.center,
          //overflow: TextOverflow.ellipsis,
          style:
              const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
        ),
        padding: const EdgeInsets.all(5.0),
        color: Colors.blue);
  }
}
