import 'dart:async';
import 'package:flutter/material.dart';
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
  ProfilePage({Key? key, required this.chatContact}) : super(key: key);
  final ChatContact chatContact;
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
              title: const Text('Contact Info'),
              bottom: const TabBar(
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
            SingleChildScrollView(child: buildContentProfile(context)),
            Text("Note"),
            Text("Activity"),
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
        SizedBox(
          child: buildAbout(user),
        )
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

  // Widget builds the About Me Section
  Widget buildAbout(User user) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tell Us About Yourself',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 1),
          Container(
              width: 350,
              height: 200,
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
                          navigateSecondPage(EditDescriptionFormPage());
                        },
                        child: Padding(
                            padding: const EdgeInsets.fromLTRB(0, 10, 10, 10),
                            child: Align(
                                alignment: Alignment.topLeft,
                                child: Text(
                                  user.aboutMeDescription,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    height: 1.4,
                                  ),
                                ))))),
                const Icon(
                  Icons.keyboard_arrow_right,
                  color: Colors.grey,
                  size: 40.0,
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
}
