import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/contact_bloc/cubit/contact_cubit.dart';
import '../model/home/contacts/contacts.dart';
import '../screen/home_screen/bottomNav/customer/item_customer/item_contact.dart';
import '../screen/home_screen/bottomNav/customer/screen_information.dart';

class MagicSearch extends SearchDelegate<String> {
  late ContactsCubit _bloc;
  MagicSearch({required this.data});
  final List<DataContacts> data;
  var cites = [
    "Bình Thạnh",
    "Long An",
    "Tây Ninh",
    "Hưng Phúc",
    "Bình Thạnh 2",
    "Đắc Nông",
    "Thành Phố Hồ Chí Minh",
    'Thanh pho ho chi minh',
    "Bình Thạnh 3",
  ];

  // final recentCity = ["Tây Ninh", "Hưng Phúc", "Bình Thạnh 2"];
  List<DataContacts> recentCity = [];

  @override
  List<Widget>? buildActions(BuildContext context) {
    // TODO: implement buildActions
    return [
      IconButton(
          onPressed: () {
            query = "";
          },
          icon: const Icon(Icons.clear))
    ];
    //throw UnimplementedError();
  }

  @override
  Widget? buildLeading(BuildContext context) {
    // TODO: implement buildLeading
    return IconButton(
        onPressed: () {
          close(context, query);
        },
        icon: AnimatedIcon(
          icon: AnimatedIcons.menu_arrow,
          progress: transitionAnimation,
        ));
  }

  @override
  Widget buildResults(BuildContext context) {
    // TODO: implement buildResults

    _bloc = BlocProvider.of<ContactsCubit>(context);
    _bloc.fetchContacts();
    // TODO: implement buildSuggestions
    List<DataContacts> suggestionList2 = query.isEmpty
        ? recentCity
        : data.where((element) {
            return element.fullname!
                .toLowerCase()
                .startsWith(query.toLowerCase());
          }).toList();
    return BlocBuilder<ContactsCubit, ContactsState>(
      builder: (context, state) {
        return Column(
          children: [
            SizedBox(
              height: 40.0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text(
                    'Kết quả tìm kiếm',
                    style: TextStyle(fontStyle: FontStyle.italic),
                  ),
                  SizedBox(
                    width: 5.0,
                  ),
                  Icon(Icons.search, size: 18.0),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                  itemCount: suggestionList2.length,
                  itemBuilder: (context, index) => Column(
                        children: [
                          ListTile(
                            onTap: (() {
                              Navigator.push(context,
                                  MaterialPageRoute(builder: (context) {
                                return ScreenInformation(
                                  contact: state.contact,
                                  id: suggestionList2[index].id,
                                );
                              }));
                              showResults(context);
                            }),
                            leading: Icon(Icons.person),
                            title: RichText(
                              text: TextSpan(
                                  text: suggestionList2[index]
                                      .fullname!
                                      .substring(0, query.length),
                                  style: TextStyle(color: Colors.black),
                                  children: [
                                    TextSpan(
                                        text: suggestionList2[index]
                                            .fullname!
                                            .toLowerCase()
                                            .substring(query.length),
                                        style:
                                            TextStyle(color: Colors.grey[600])),
                                  ]),
                            ),
                          ),
                        ],
                      )),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    _bloc = BlocProvider.of<ContactsCubit>(context);
    _bloc.fetchContacts();
    // TODO: implement buildSuggestions
    List<DataContacts> suggestionList2 = query.isEmpty
        ? recentCity
        : data.where((element) {
            return element.fullname!
                .toLowerCase()
                .startsWith(query.toLowerCase());
          }).toList();
    return BlocBuilder<ContactsCubit, ContactsState>(
      builder: (context, state) {
        return Expanded(
          child: ListView.builder(
              itemCount: suggestionList2.length,
              itemBuilder: (context, index) => Column(
                    children: [
                      ListTile(
                        onTap: (() {
                          Navigator.push(context,
                              MaterialPageRoute(builder: (context) {
                            return ScreenInformation(
                              contact: state.contact,
                              id: suggestionList2[index].id,
                            );
                          }));
                          showResults(context);
                        }),
                        leading: Icon(Icons.person),
                        title: RichText(
                          text: TextSpan(
                              text: suggestionList2[index]
                                  .fullname!
                                  .substring(0, query.length),
                              style: TextStyle(color: Colors.black),
                              children: [
                                TextSpan(
                                    text: suggestionList2[index]
                                        .fullname!
                                        .toLowerCase()
                                        .substring(query.length),
                                    style: TextStyle(color: Colors.grey[600])),
                              ]),
                        ),
                      ),
                    ],
                  )),
        );
      },
    );
    // _bloc = BlocProvider.of<ContactsCubit>(context);
    // _bloc.fetchContacts();
    // // TODO: implement buildSuggestions
    // List<DataContacts> suggestionList = query.isEmpty
    //     ? recentCity
    //     : data
    //         .where((element) =>
    //             element.fullname!.toLowerCase().startsWith(query.toLowerCase()))
    //         .toList();
    // return BlocBuilder<ContactsCubit, ContactsState>(
    //   builder: (context, state) {
    //     return ListView.builder(
    //         itemCount: suggestionList.length,
    //         itemBuilder: (context, index) => ListTile(
    //               leading: Icon(Icons.person),
    //               title: RichText(
    //                 text: TextSpan(
    //                     text: suggestionList[index]
    //                         .fullname!
    //                         .substring(0, query.length),
    //                     style: TextStyle(color: Colors.black),
    //                     children: [
    //                       TextSpan(
    //                           text: suggestionList[index]
    //                               .fullname!
    //                               .toLowerCase()
    //                               .substring(query.length),
    //                           style: TextStyle(color: Colors.grey[600])),
    //                     ]),
    //               ),
    //             ));
    //   },
    // );
  }
}
