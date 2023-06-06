// ignore_for_file: must_be_immutable, library_private_types_in_public_api, non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/ticketNew_bloc/ticket_new_cubit.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/respository/ticket_repository.dart';
import 'package:midesk/utils/app_string.dart';

import '../../components/text_customize.dart';

class NestedMenuItem {
  final int id;
  final String name;
  final List<NestedMenuItem> children;

  NestedMenuItem(
      {required this.id, required this.name, required this.children});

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
  List<NestedMenuItem> original = [];
  TextEditingController controller = TextEditingController();
  void updateMenu(List<NestedMenuItem> menu) {
    setState(() {
      currentMenuItems = menu;
      original = currentMenuItems;
    });
  }

  Widget buildMenu(List<NestedMenuItem> menuItems) {
    var bloc;
    (widget.cubit is TicketNewState)
        ? bloc = BlocProvider.of<TicketNewCubit>(context)
        : bloc = BlocProvider.of<TicketDetailCubit>(context);

    return ListView.builder(
      itemCount: menuItems.length,
      itemBuilder: (BuildContext context, int index) {
        var item = menuItems[index];
        bool next_arrow = menuItems[index].children.isNotEmpty ? false : true;
        return GestureDetector(
          onTap: () {
            if (item.children.isNotEmpty) {
              updateMenu(item.children);
            } else {
              // print('==============================================');
              // print(menuItems[index].name);
              if (widget.cubit is TicketNewState) {
                bloc.changeLabel(
                  idLabel: item.id.toString(),
                  data: item.name,
                );
                Navigator.of(context).pop();
              } else {
                bloc.updateLabelTicketCubit(
                    idLabel: item.id,
                    id: bloc.getInFoTicket().id,
                    label: bloc.getInFoTicket().getTicketLabel.name,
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
    );
  }

  @override
  void initState() {
    super.initState();
    currentMenuItems = widget.menuItems;
    original = currentMenuItems;
    print('example original ' + original.toString());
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
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(10.0),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(0, 10, 0, 0),
                    child: Text(
                      AppString.textLabel,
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
                      // Future.delayed(Duration(seconds: 3), () {
                      String query = value.toLowerCase();
                      if (value.isEmpty || value == "") {
                        widget.menuItems = original;
                        print('DATA EMPTY' + widget.menuItems.toString());
                        updateMenu(widget.menuItems);
                        setState(() {});
                      }
                      currentMenuItems.forEach(
                        (element) {
                          var data = element.name.toLowerCase();
                          if (data.contains(query)) {
                            resultSearch.add(element);
                          }
                        },
                      );
                      currentMenuItems = resultSearch;
                      setState(() {});
                    },
                    controller: controller,
                    decoration: InputDecoration(
                        hintText: AppString.textSearch,
                        hintStyle: const TextStyle(color: kCFCFCF),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.search),
                          onPressed: () {},
                        )),
                  ),
                ),
                if (currentMenuItems.isEmpty)
                  Expanded(
                    child: Center(
                      child: Text(
                        AppString.textSearchFailNameContact,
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
