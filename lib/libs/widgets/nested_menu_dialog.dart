// ignore_for_file: must_be_immutable, library_private_types_in_public_api, non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';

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
  NestedMenuPage({super.key, required this.menuItems});
  late TicketDetailCubit cubit;
  List<NestedMenuItem> menuItems;

  @override
  _NestedMenuPageState createState() => _NestedMenuPageState();
}

class _NestedMenuPageState extends State<NestedMenuPage> {
  List<NestedMenuItem> currentMenuItems = [];

  void updateMenu(List<NestedMenuItem> menu) {
    setState(() {
      currentMenuItems = menu;
    });
  }

  Widget buildMenu(List<NestedMenuItem> menuItems) {
    widget.cubit = BlocProvider.of<TicketDetailCubit>(context);

    return ListView.builder(
      itemCount: menuItems.length,
      itemBuilder: (BuildContext context, int index) {
        var item = menuItems[index];
        bool next_arrow = menuItems[index].children.isNotEmpty ? false : true;
        return ListTile(
          title: Text(item.name),
          trailing: next_arrow
              ? const SizedBox()
              : const Icon(
                  Icons.arrow_right,
                  size: 25,
                ),
          onTap: () {
            if (item.children.isNotEmpty) {
              updateMenu(item.children);
            } else {
              // print('==============================================');
              // print(menuItems[index].name);
              widget.cubit.updateLabelTicketCubit(
                  idLabel: item.id,
                  id: widget.cubit.getInFoTicket().id,
                  label: widget.cubit.getInFoTicket().getTicketLabel.name,
                  newName: menuItems[index].name);
              widget.cubit.selectLabel(menuItems[index].name);
              Navigator.of(context).pop();
            }
          },
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    currentMenuItems = widget.menuItems;
  }

  @override
  Widget build(BuildContext context) {
    SizeExtension().init(context);
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pop();
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: Container(
            width: SizeExtension.sizeBox(400.0), 
            height: SizeExtension.sizeBox(320.0), 
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(10.0),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(0, 10, 0, 0),
                    child: Text(
                      'Label',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const Divider(
                  height: 10,
                ),
                Expanded(
                  child: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: buildMenu(currentMenuItems)),
                ),
                SizedBox(
                  width: SizeExtension.sizeBox(150.0),
                  child: Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop(); // Đóng dialog
                      },
                      child: const Text(
                        'Close',
                        style: TextStyle(fontSize: 15.0),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
