import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/style/HexColor.dart';

import 'package:flutter/cupertino.dart';
import 'package:midesk/libs/sip_ua.dart';
import '../bloc/contact_bloc/cubit/contact_cubit.dart';
import '../model/home/contacts/contacts.dart';
import '../screen/home_screen/bottomNav/customer/screen_information.dart';
import 'app_string.dart';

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
          //close(context, "");
          Navigator.pop(context);
        },
        icon: AnimatedIcon(
          icon: AnimatedIcons.menu_arrow,
          progress: transitionAnimation,
        ));
  }

  @override
  Widget buildResults(BuildContext context) {
    // TODO: implement buildResults
    final SIPUAHelper _helper = SIPUAHelper();
    _bloc = BlocProvider.of<ContactsCubit>(context);
    _bloc.fetchContacts();
    // TODO: implement buildSuggestions
    List<DataContacts> suggestionList2 = query.isEmpty
        ? recentCity
        : data.where((element) {
            return element.fullname
                .toLowerCase()
                .startsWith(query.toLowerCase());
          }).toList();
    return BlocBuilder<ContactsCubit, ContactsState>(
      builder: (context, state) {
        return Column(
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 10.0),
              child: Text(
                AppString.textSearchResult,
                style: TextStyle(
                    fontStyle: FontStyle.italic, color: kSearchResult),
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
                                  CupertinoPageRoute(builder: (context) {
                                return ScreenInformation(
                                  _helper,
                                  //contact: state.contact,
                                  id: suggestionList2[index].id,
                                );
                              }));
                              showResults(context);
                            }),
                            leading: const Icon(Icons.person),
                            title: RichText(
                              text: TextSpan(
                                  text: suggestionList2[index]
                                      .fullname
                                      .substring(0, query.length),
                                  style: const TextStyle(color: Colors.black),
                                  children: [
                                    TextSpan(
                                        text: suggestionList2[index]
                                            .fullname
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
    final SIPUAHelper _helper = SIPUAHelper();
    // TODO: implement buildSuggestions
    List<DataContacts> suggestionList2 = query.isEmpty
        ? recentCity
        : data.where((element) {
            return element.fullname
                .toLowerCase()
                .startsWith(query.toLowerCase());
          }).toList();

    return BlocBuilder<ContactsCubit, ContactsState>(
      builder: (context, state) {
        return ListView.builder(
            itemCount: suggestionList2.length,
            itemBuilder: (context, index) => Column(
                  children: [
                    ListTile(
                      onTap: (() {
                        Navigator.push(context,
                            CupertinoPageRoute(builder: (context) {
                          return ScreenInformation(
                            _helper,
                            //contact: state.contact,
                            id: suggestionList2[index].id,
                          );
                        }));
                        showResults(context);
                      }),
                      leading: const Icon(Icons.person),
                      title: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RichText(
                            text: TextSpan(
                                text: suggestionList2[index]
                                    .fullname
                                    .substring(0, query.length),
                                style: const TextStyle(color: Colors.black),
                                children: [
                                  TextSpan(
                                      text: suggestionList2[index]
                                          .fullname
                                          .toLowerCase()
                                          .substring(query.length),
                                      style: TextStyle(color: Colors.grey[600]))
                                ]),
                          ),
                          const SizedBox(height: 4.0),
                          Text(
                            "\t${suggestionList2[index].email}",
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(fontSize: 11.0),
                            // style: TextStyle(color: Colors.black),
                          )
                        ],
                      ),
                    ),
                  ],
                ));
      },
    );
  }
}
