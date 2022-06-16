import 'package:flutter/material.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';

class Item extends StatefulWidget {
  const Item({Key? key}) : super(key: key);

  @override
  State<Item> createState() => _ItemState();
}

var listData = [
  ItemTicket(
      id: 'id',
      sdt: 'sdt',
      dateTime: 'dateTime',
      description: 'description',
      title: 'title',
      status: 'status'),
  ItemTicket(
      id: 'id',
      sdt: 'sdt',
      dateTime: 'dateTime',
      description: 'description',
      title: 'title',
      status: 'status'),
  ItemTicket(
      id: 'id',
      sdt: 'sdt',
      dateTime: 'dateTime',
      description: 'description',
      title: 'title',
      status: 'status'),
  ItemTicket(
      id: 'id',
      sdt: 'sdt',
      dateTime: 'dateTime',
      description: 'description',
      title: 'title',
      status: 'status'),
  ItemTicket(
      id: 'id',
      sdt: 'sdt',
      dateTime: 'dateTime',
      description: 'description',
      title: 'title',
      status: 'status'),
];

class _ItemState extends State<Item> {
  @override
  Widget build(BuildContext context) {
    return SliverStickyHeader.builder(
      builder: (context, state) => Container(
        height: 60.0,
        color: (state.isPinned ? Colors.lightBlue : Colors.red)
            .withOpacity(1.0 - state.scrollPercentage),
        alignment: Alignment.centerLeft,
        child: Row(
          children: const [
            Padding(
              padding: EdgeInsets.all(5.0),
              child: Text(
                'Nhân viên phụ trách: ',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Text('Phạm văn A'),
          ],
        ),
      ),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
            (context, index) => Dismissible(
                  onDismissed: (direction) {
                    setState(() {
                      listData.removeAt(index);
                    });
                  },
                  key: ValueKey(''),
                  background: Container(color: Colors.redAccent),
                  secondaryBackground: Container(
                    alignment: Alignment.center,
                    color: Colors.blue,
                    child: Icon(Icons.delete_forever),
                  ),
                  child: GestureDetector(
                    onLongPress: () {},
                    child: ItemTicket(
                      title: 'id  $index',
                      description: 'title  ',
                      dateTime: 'dateTime   ',
                      id: '123  ',
                      status: 'mở  ',
                      sdt: '01234567  ',
                    ),
                  ),
                ),
            childCount: listData.length),
      ),

      // ListView.separated(
      //   separatorBuilder: (context, index) => const Divider(
      //     thickness: 1,
      //   ),
      //   shrinkWrap: true,
      //   itemBuilder: (context, index) {
      //     return ItemTicket(
      //       title: '${datas[index].id}',
      //       description: '${datas[index].title}',
      //       dateTime: 'dateTime',
      //       id: '123',
      //       status: 'new',
      //       sdt: '01234567',
      //     );
      //   },
      //   itemCount: datas.length,
    );
  }
}
