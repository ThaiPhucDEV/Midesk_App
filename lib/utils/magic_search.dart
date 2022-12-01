import 'package:flutter/material.dart';

class MagicSearch extends SearchDelegate<String> {
  var cites = [
    "Bình Thạnh",
    "Long An",
    "Tây Ninh",
    "Hưng Phúc",
    "Bình Thạnh 2",
    "Đắc Nông",
    "Thành Phố Hồ Chí Minh",
    "Bình Thạnh 3",
  ];

  final recentCity = ["Tây Ninh", "Hưng Phúc", "Bình Thạnh 2"];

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
    throw UnimplementedError();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    // TODO: implement buildSuggestions
    final suggestionList = query.isEmpty
        ? recentCity
        : cites.where((element) => element.startsWith(query)).toList();
    return ListView.builder(
        itemCount: suggestionList.length,
        itemBuilder: (context, index) => ListTile(
              onTap: (() {
                print(
                    '::::: ::::: ::::: ::::: ::::: ::::: ::::: ::::: ::::: ::::: ::::: ::::: ::::: ::::: ::::: ::::: ::::: :::::');
                //showResults(context);
              }),
              leading: const Icon(Icons.location_city),
              title: RichText(
                text: TextSpan(
                    text: suggestionList[index].substring(0, query.length),
                    style: const TextStyle(color: Colors.black),
                    children: [
                      TextSpan(
                          text: suggestionList[index].substring(query.length),
                          style: TextStyle(color: Colors.grey[600]))
                    ]),
              ),
            ));
  }
}
