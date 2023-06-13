// ignore_for_file: must_be_immutable, library_private_types_in_public_api, non_constant_identifier_names

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/close_chat/close_chat_cubit.dart';
import 'package:midesk/bloc/ticketNew_bloc/ticket_new_cubit.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/libs/debounce.dart';
import 'package:midesk/respository/ticket_repository.dart';
import 'package:midesk/utils/app_string.dart';

import '../../components/text_customize.dart';
import 'advanced_search.dart';

class NestedCategoryItem {
  final int id;
  final String name;
  final List<NestedCategoryItem> children;

  NestedCategoryItem(
      {required this.id, required this.name, required this.children});

  factory NestedCategoryItem.fromJson(Map<dynamic, dynamic> json) {
    return NestedCategoryItem(
        id: json['id'],
        name: json['name'],
        children: (json['childs'] == null)
            ? []
            : (json['childs'] as List<dynamic>)
                .map((e) => NestedCategoryItem.fromJson(e))
                .toList());
  }
}

class NestedCategoryPage extends StatefulWidget {
  NestedCategoryPage({super.key, required this.menuItems, required this.state});
  dynamic state;
  List<NestedCategoryItem> menuItems;

  @override
  _NestedCategoryPageState createState() => _NestedCategoryPageState();
}

class _NestedCategoryPageState extends State<NestedCategoryPage> {
  List<NestedCategoryItem> currentMenuItems = [];
  List<NestedCategoryItem> resultSearch = <NestedCategoryItem>[];
  var getDataEmpty = <NestedCategoryItem>[];
  List<NestedCategoryItem> original = [];
  TextEditingController controller = TextEditingController();
  void updateMenu(List<NestedCategoryItem> menu) {
    setState(() {
      currentMenuItems = menu;
      original = currentMenuItems;
      controller.text = '';
    });
  }

  var time = Debouncer();

  List<String> listCategorySelected = [];
  Widget buildMenu(List<NestedCategoryItem> menuItems) {
    var bloc;
    if (widget.state is TicketNewState) {
      bloc = BlocProvider.of<TicketNewCubit>(context);
    } else if (widget.state is CloseChatState) {
      bloc = BlocProvider.of<CloseChatCubit>(context);
    } else {
      bloc = BlocProvider.of<TicketDetailCubit>(context);
    }
    // (widget.state is TicketNewState || widget.state is CloseChatState)
    //     ? bloc = BlocProvider.of<TicketNewCubit>(context)
    //     : bloc = BlocProvider.of<TicketDetailCubit>(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (check == true)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                SizedBox(),
                Text(
                  'Suggest',
                  style: TextStyleCustom.dynamicLightTextStyle(
                      fontStyle: FontStyle.italic,
                      fontSize: 13,
                      fontWeight: FontWeight.w400),
                ),
              ],
            ),
          Expanded(
            child: ListView.builder(
              itemCount: menuItems.length,
              itemBuilder: (BuildContext context, int index) {
                var item = menuItems[index];
                bool next_arrow =
                    menuItems[index].children.isNotEmpty ? false : true;
                return GestureDetector(
                  onTap: () {
                    var item = menuItems[index];
                    bool next_arrow =
                        menuItems[index].children.isNotEmpty ? false : true;
                    if (item.children.isNotEmpty) {
                      bloc is TicketNewCubit || bloc is CloseChatCubit
                          ? bloc.onTapCategoryCubit(item.name)
                          : bloc.selectCategory(item.name);

                      updateMenu(item.children);
                    } else {
                      if (widget.state is TicketNewState ||
                          widget.state is CloseChatState) {
                        listCategorySelected.add(item.name);
                        bloc.onTapCategoryCubit(item.name);
                        bloc
                            .changeCategory(
                                data: item.name, idcate: item.id.toString())
                            .whenComplete(() => Navigator.of(context).pop());
                        bloc.onTapCategoryCubit(item.name);
                      } else {
                        bloc.isSend(valueNew: true);
                        bloc.changeIdCategory(item.id);
                        bloc.selectCategory(item.name);
                        Navigator.of(context).pop();
                      }
                    }
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4.0),
                    color: Colors.white,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: SizeExtension.maxWidth * 0.7,
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(item.name),
                        ),
                        IconButton(
                            onPressed: () {},
                            icon: next_arrow
                                ? const SizedBox()
                                : const Icon(
                                    Icons.arrow_right,
                                    size: 25,
                                  ))
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    currentMenuItems = widget.menuItems;
    original = currentMenuItems;
    controller.addListener(
      () {
        print('text SEARCH' + controller.text);
        if (controller.text.isEmpty) {
          check = false;
        }
      },
    );
    print('example original ' + original.toString());
  }

  @override
  void dispose() {
    // TODO: implement dispose
    time.dispose();
    super.dispose();
  }

  bool check = false;

  @override
  Widget build(BuildContext context) {
    resultSearch = [];
    // currentMenuItems = widget.menuItems;
    SizeExtension().init(context);
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pop();
      },
      child: Scaffold(
        backgroundColor: Colors.black26,
        body: Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 18.0),
            width: SizeExtension.sizeBox(400.0),
            height: SizeExtension.sizeBox(340.0),
            decoration: BoxDecoration(
              color: kF4F4F4,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(10.0),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(0, 10, 0, 0),
                    child: Text(
                      AppString.textCategory,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.0),
                  child: TextFormField(
                    onSaved: (data) {},
                    onChanged: (value) {
                      String query = controller.text.toLowerCase();
                      if (query.isEmpty || query == "") {
                        widget.menuItems = original;
                        updateMenu(widget.menuItems);
                      }
                      time.run(milisecon: 1000, () {
                        hanldeSearch();
                      });
                    },
                    controller: controller,
                    decoration: InputDecoration(
                        hintText: AppString.textSearch,
                        hintStyle: const TextStyle(color: kCFCFCF),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.search),
                          onPressed: () {
                            hanldeSearch();
                          },
                        )),
                  ),
                ),
                if (check == true)
                  Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.only(top: 10.0),
                    child: Text(
                      AppString.textSearchFailNameContact,
                      style: TextStyleCustom.dynamicLightTextStyle(
                          fontStyle: FontStyle.italic,
                          fontSize: 13,
                          fontWeight: FontWeight.w300),
                    ),
                  ),
                Expanded(
                  child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 15.0, vertical: 8.0),
                      child: buildMenu(currentMenuItems)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void hanldeSearch() {
    String query = controller.text.toLowerCase();
    for (var i = 0; i < AdvancedSearch.vietnamese.length; ++i) {
      query = query.replaceAll(
          AdvancedSearch.vietnameseRegex[i], AdvancedSearch.vietnamese[i]);
    }

    for (var element in currentMenuItems) {
      var data = element.name.toLowerCase();
      for (var i = 0; i < AdvancedSearch.vietnamese.length; ++i) {
        data = data.replaceAll(
            AdvancedSearch.vietnameseRegex[i], AdvancedSearch.vietnamese[i]);
      }

      if (data.contains(query)) {
        resultSearch.add(element);
      }
    }
    currentMenuItems = resultSearch;

    setState(() {});
    if (currentMenuItems.isEmpty) {
      currentMenuItems = original;
    }
    if (currentMenuItems.length == original.length) {
      setState(() {
        check = true;
      });
    }
    if (resultSearch.isNotEmpty || controller.text.isEmpty) {
      check = false;
    }
  }
}
