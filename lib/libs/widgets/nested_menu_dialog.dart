// ignore_for_file: must_be_immutable, library_private_types_in_public_api, non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/ticketNew_bloc/ticket_new_cubit.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/utils/app_string.dart';

import '../../components/text_customize.dart';
import '../debounce.dart';
import 'advanced_search.dart';

class NestedMenuItem {
  int id;
  String name;
  List<NestedMenuItem> children;
  NestedMenuItem.empty({this.id = 0, this.name = '', this.children = const []});
  NestedMenuItem({this.id = 0, this.name = '', this.children = const []});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'childs': children.map((x) => x.toMap()).toList(),
    };
  }

  factory NestedMenuItem.fromJson(Map<dynamic, dynamic> json) {
    return NestedMenuItem(
        id: json['id'],
        name: json['name'],
        children: (json['childs'] == null)
            ? []
            : (json['childs'] as List<dynamic>)
                .map((e) => NestedMenuItem.fromJson(e))
                .toList());
  }
}

class NestedMenuPage extends StatefulWidget {
  NestedMenuPage({super.key, required this.menuItems, required this.cubit});
  dynamic cubit;
  List<NestedMenuItem> menuItems;

  @override
  _NestedMenuPageState createState() => _NestedMenuPageState();
}

class _NestedMenuPageState extends State<NestedMenuPage> {
  List<NestedMenuItem> currentMenuItems = [];
  List<NestedMenuItem> resultSearch = <NestedMenuItem>[];
  var getDataEmpty = <NestedMenuItem>[];
  bool check = false;
  List<NestedMenuItem> original = [];
  TextEditingController controller = TextEditingController();
  void updateMenu(List<NestedMenuItem> menu) {
    setState(() {
      currentMenuItems = menu;
      original = currentMenuItems;
      controller.text = '';
    });
  }

  var time = Debouncer();

  Widget buildMenu(List<NestedMenuItem> menuItems) {
    var bloc;
    (widget.cubit is TicketNewState)
        ? bloc = BlocProvider.of<TicketNewCubit>(context)
        : bloc = BlocProvider.of<TicketDetailCubit>(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (check == true)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SizedBox(),
              Text(
                translation(context).suggest,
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
                  if (item.children.isNotEmpty) {
                    updateMenu(item.children);
                  } else {
                    if (widget.cubit is TicketNewState) {
                      bloc.changeLabel(
                        idLabel: item.id.toString(),
                        data: item.name,
                      );
                      Navigator.of(context).pop();
                    } else {
                      bloc.updateLabelTicketCubit(
                          idLabel: item.id,
                          id: bloc.state.ticket.id,
                          label: bloc.state.ticket.getTicketLabel.name,
                          newName: menuItems[index].name);
                      bloc.selectLabel(menuItems[index].name);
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
                      Padding(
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
    time.dispose();
    super.dispose();
  }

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
                    height: SizeExtension.sizeBox(320.0),
                    decoration: BoxDecoration(
                      color: kF4F4F4,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(children: [
                      Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: Padding(
                              padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
                              child: Text(translation(context).label,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  )))),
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
                            time.run(milisecon: 500, () {
                              hanldeSearch();
                            });
                          },
                          controller: controller,
                          decoration: InputDecoration(
                              hintText: translation(context).search,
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
                            translation(context).textSearchFailNameContact,
                            style: TextStyleCustom.dynamicLightTextStyle(
                                fontStyle: FontStyle.italic,
                                fontSize: 13,
                                fontWeight: FontWeight.w300),
                          ),
                        ),
                      if (currentMenuItems.isEmpty)
                        Expanded(
                          child: Center(
                            child: Text(
                              translation(context).textSearchFailNameContact,
                              style: TextStyleCustom.dynamicLightTextStyle(
                                  fontStyle: FontStyle.italic,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w300),
                            ),
                          ),
                        ),
                      Expanded(
                        child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 15.0, vertical: 8.0),
                            child: buildMenu(currentMenuItems)),
                      )
                    ])))));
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
